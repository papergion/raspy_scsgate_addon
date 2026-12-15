#!/bin/bash
cd /config
export HOME=/root

OPTIONS_FILE="/data/options.json"

EXE=$(jq -r '.eseguibile // "dummy"' "$OPTIONS_FILE")
RAW_PORT=$(jq -r '.porta_seriale // "/dev/ttyAMA0"' "$OPTIONS_FILE")

# Crea un link corto (/tmp/scs_tty, 12 caratteri) verso il dispositivo autorizzato dal Supervisor
# Evita il buffer overflow nel C++ mantenendo i permessi del dispositivo originale
if [ -e "$RAW_PORT" ]; then
    ln -sf "$RAW_PORT" /tmp/scs_tty
    PORT="/tmp/scs_tty"
    # Reinizializza la linea seriale per evitare blocchi del driver USB (es. ch341/ftdi su VMware)
    stty -F "$PORT" sane -hupcl 2>/dev/null || true
    sleep 1
else
    PORT="$RAW_PORT"
fi

BROKER=$(jq -r '.broker // "core-mosquitto:1883"' "$OPTIONS_FILE")
USER=$(jq -r '.utente // empty' "$OPTIONS_FILE")
PASS=$(jq -r '.password // empty' "$OPTIONS_FILE")
EXTRA=$(jq -r '.parametri_extra // empty' "$OPTIONS_FILE")

ARGS="-N${PORT}"
[ -n "$BROKER" ] && ARGS="$ARGS -B${BROKER}"
[ -n "$USER" ]   && ARGS="$ARGS -U${USER}"
[ -n "$PASS" ]   && ARGS="$ARGS -P${PASS}"
[ -n "$EXTRA" ]  && ARGS="$ARGS $EXTRA"

ln -sf /config/scsconfig /app/scsconfig

export PATH="/app:$PATH"

# Scrive le variabili reali in testa a bash.bashrc
cat << EOF > /etc/bash.bashrc
export PATH="/app:\$PATH"
export SCS_EXE="$EXE"
export SCS_PORT="$PORT"
EOF

# Aggiunge gli alias e il messaggio di benvenuto senza espansione prematura
cat << 'EOF' >> /etc/bash.bashrc
alias scs-stop='pkill -TERM -f "start_gateway.sh" 2>/dev/null; pkill -TERM -f "/app/$SCS_EXE" 2>/dev/null; sleep 1; echo "Gateway fermato. Porta $SCS_PORT libera."'
alias scs-start='if [ "$SCS_EXE" = "dummy" ]; then echo "Modalità dummy attiva: seleziona scsgate_x/y/z in Configurazione."; else pkill -TERM -f "start_gateway.sh" 2>/dev/null; pkill -TERM -f "/app/$SCS_EXE" 2>/dev/null; sleep 1; nohup /usr/local/bin/start_gateway.sh > /tmp/scsgate.log 2>&1 & echo "Gateway avviato in background."; fi'
alias scs-log='tail -n 30 -f /tmp/scsgate.log'

echo "=========================================================="
echo " Console Web Raspy SCSGate (Cartella: /config)"
echo " Porta configurata: $SCS_PORT | Modalità: $SCS_EXE"

PORTS_FOUND=$(ls /dev/ttyAMA* /dev/ttyUSB* /dev/ttyACM* /dev/ttyS* 2>/dev/null | tr '\n' ' ')
echo " Porte seriali rilevate: ${PORTS_FOUND:-Nessuna porta trovata}"

if [ "$SCS_EXE" = "dummy" ]; then
  echo " Modalità TEST (dummy): porta $SCS_PORT libera."
  echo " Esempi: scsmonitor -N$SCS_PORT  |  scslog -N$SCS_PORT"
else
  echo " Comandi rapidi: scs-log | scs-stop | scs-start"
fi
echo " (Digita 'exit' per resettare la sessione o cambia pagina HA)"
echo "=========================================================="
EOF

cat << EOF > /usr/local/bin/start_gateway.sh
#!/bin/bash
cd /config
export HOME=/root
MAX_RETRIES=5
ATTEMPT=1

# Propaga l'arresto direttamente al processo figlio C++
trap 'pkill -TERM -P \$$ 2>/dev/null; exit 0' SIGTERM SIGINT

while [ \$ATTEMPT -le \$MAX_RETRIES ]; do
    echo "--- Tentativo \$ATTEMPT di \$MAX_RETRIES ---"
    if [ -e "$PORT" ]; then
        stty -F "$PORT" sane -hupcl 2>/dev/null || true
        echo "Avvio: /app/$EXE $ARGS"
        stdbuf -oL -eL /app/$EXE $ARGS &
        CHILD_PID=\$!
        wait \$CHILD_PID
        EXIT_CODE=\$?
        echo "Programma terminato (codice \$EXIT_CODE)."
    else
        echo "Errore: porta seriale $PORT non trovata."
    fi
    if [ \$ATTEMPT -lt \$MAX_RETRIES ]; then
        sleep 5
    fi
    ATTEMPT=\$((ATTEMPT + 1))
done
echo "Raggiunto il limite di \$MAX_RETRIES tentativi."
EOF
chmod +x /usr/local/bin/start_gateway.sh

# Funzione di chiusura pulita invocata quando si clicca "Arresta" su Home Assistant
cleanup() {
    echo "Arresto add-on richiesto: chiusura gateway e rilascio porta seriale..."
    pkill -TERM -f "start_gateway.sh" 2>/dev/null || true
    pkill -TERM -f "/app/$EXE" 2>/dev/null || true
    sleep 2
    pkill -KILL -f "/app/$EXE" 2>/dev/null || true
    [ -n "$TTYD_PID" ] && kill -TERM "$TTYD_PID" 2>/dev/null || true
    exit 0
}

trap cleanup SIGTERM SIGINT

if [ "$EXE" != "dummy" ]; then
    /usr/local/bin/start_gateway.sh > /tmp/scsgate.log 2>&1 &
else
    echo "Modalità dummy selezionata: nessun gateway avviato in background." > /tmp/scsgate.log
fi

# Avvia ttyd in background con 'wait' affinché Bash possa intercettare immediatamente SIGTERM
while true; do
    ttyd -W -p 8099 bash &
    TTYD_PID=$!
    wait $TTYD_PID
    sleep 1
done
