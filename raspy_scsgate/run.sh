#!/bin/bash
cd /config
export HOME=/root

OPTIONS_FILE="/data/options.json"

EXE=$(jq -r '.eseguibile // "dummy"' "$OPTIONS_FILE")
PORT=$(jq -r '.porta_seriale // "/dev/ttyAMA0"' "$OPTIONS_FILE")
[ -e "$PORT" ] && PORT=$(readlink -f "$PORT")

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
cat << EOF > /etc/bash.bashrc
export PATH="/app:\$PATH"
export SCS_PORT="$PORT"
alias scs-stop='pkill -f "start_gateway.sh"; pkill -f "/app/$EXE"; echo "Gateway fermato. Porta $PORT libera."'
alias scs-start='if [ "$EXE" = "dummy" ]; then echo "Modalità dummy attiva: seleziona scsgate_x/y/z in Configurazione."; else pkill -f "start_gateway.sh" 2>/dev/null; pkill -f "/app/$EXE" 2>/dev/null; nohup /usr/local/bin/start_gateway.sh > /tmp/scsgate.log 2>&1 & echo "Gateway avviato in background."; fi'
alias scs-log='tail -n 30 -f /tmp/scsgate.log'
echo "=========================================================="
echo " Console Web Raspy SCSGate (Cartella: /config)"
echo " Porta configurata: $PORT | Modalità: $EXE"
if [ "$EXE" = "dummy" ]; then
  echo " Modalità TEST (dummy): porta $PORT libera."
  echo " Esempi: scsmonitor -N$PORT  |  scslog -N$PORT"
else
  echo " Comandi rapidi: scs-log | scs-stop | scs-start"
fi
echo "=========================================================="
EOF

cat << EOF > /usr/local/bin/start_gateway.sh
#!/bin/bash
cd /config
export HOME=/root
MAX_RETRIES=5
ATTEMPT=1
while [ \$ATTEMPT -le \$MAX_RETRIES ]; do
    echo "--- Tentativo \$ATTEMPT di \$MAX_RETRIES ---"
    if [ -e "$PORT" ]; then
        echo "Avvio: /app/$EXE $ARGS"
        stdbuf -oL -eL /app/$EXE $ARGS
        echo "Programma terminato (codice \$?)."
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

if [ "$EXE" != "dummy" ]; then
    /usr/local/bin/start_gateway.sh > /tmp/scsgate.log 2>&1 &
else
    echo "Modalità dummy selezionata: nessun gateway avviato in background." > /tmp/scsgate.log
fi

exec ttyd -W -p 8099 bash
