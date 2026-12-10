#!/bin/bash
cd /config

OPTIONS_FILE="/data/options.json"

EXE=$(jq -r '.eseguibile // "scsgate_x"' "$OPTIONS_FILE")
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

# Collega automaticamente scsconfig da /config dentro /app (funziona anche se il file viene creato dopo)
ln -sf /config/scsconfig /app/scsconfig

export PATH="/app:$PATH"
cat << EOF > /etc/bash.bashrc
export PATH="/app:\$PATH"
alias scs-stop='pkill -f "start_gateway.sh"; pkill -f "/app/$EXE"; echo "Gateway fermato. Porta $PORT libera."'
alias scs-start='pkill -f "start_gateway.sh" 2>/dev/null; pkill -f "/app/$EXE" 2>/dev/null; nohup /usr/local/bin/start_gateway.sh > /tmp/scsgate.log 2>&1 & echo "Gateway avviato in background."'
alias scs-log='tail -n 30 -f /tmp/scsgate.log'
echo "=========================================================="
echo " Console Web Raspy SCSGate (Cartella: /config)"
echo " Comandi rapidi:"
echo "   scs-log   -> Guarda l'output live di $EXE"
echo "   scs-stop  -> Ferma $EXE per usare scsmonitor/scsdiscover"
echo "   scs-start -> Riavvia $EXE in background"
echo "=========================================================="
EOF

cat << EOF > /usr/local/bin/start_gateway.sh
#!/bin/bash
cd /config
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

/usr/local/bin/start_gateway.sh > /tmp/scsgate.log 2>&1 &

exec ttyd -W -p 8099 bash
