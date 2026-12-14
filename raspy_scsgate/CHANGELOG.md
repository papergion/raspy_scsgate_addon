# Registro modifiche (Changelog)
## 1.5.6
- **Installazione istantanea:** Aggiunto supporto alle immagini Docker precompilate (`aarch64` e `amd64`) su GitHub Container Registry, eliminando la compilazione locale e prevenendo blocchi su Raspberry Pi 3B.
- **Avvio garantito senza seriale:** Rimossi i vincoli hardware bloccanti all'avvio; l'add-on e la Console Web ora si avviano regolarmente anche prima di abilitare la seriale GPIO (`/dev/ttyAMA0`) o collegare un adattatore USB.

## 1.5.3
- **Fix rilascio porta seriale per chiusura applicazione.

## 1.5.2
- **Fix accesso e lunghezza percorso seriale USB**: sostituito `readlink -f` con un collegamento simbolico breve (`/tmp/scs_tty`, 12 caratteri) verso il dispositivo autorizzato dal Supervisor, risolvendo sia i permessi Docker su `/dev/ttyUSBx` sia lo sfondamento del buffer parametri negli eseguibili C++.

## 1.5.1
- **Console Web migliorata**: rimosso `exec` su `ttyd` e aggiunto ciclo continuo; digitando `exit` la sessione terminale viene resettata senza arrestare il servizio gateway in background.
- **Messaggio di benvenuto aggiornato**: visualizzazione corretta dei comandi rapidi (`scs-log`, `scs-stop`, `scs-start`) e della porta seriale configurata all'apertura della Console Web.

## 1.5.0
- **Modalità `dummy` predefinita**: consente di avviare l'app al primo utilizzo lasciando libera la porta seriale per eseguire test interattivi (`scsmonitor`, `scsdiscover`, `scslog`) dalla Console Web.
- **Fix percorsi lunghi USB (`by-id`)**: conversione automatica tramite `readlink -f` nel percorso reale breve (`/dev/ttyUSBx`) per evitare troncamenti del buffer parametri negli eseguibili C++.
- **Traduzioni complete**: aggiunte etichette e descrizioni dettagliate in italiano (`it.yaml`) e inglese (`en.yaml`).

## 1.4.0
- **Supporto multi-architettura**: aggiunta compatibilità nativa per macchine PC / Mini-PC `amd64` (`x86_64`) oltre a Raspberry Pi `aarch64`.

## 1.3.0
- **Rilevamento dinamico porte seriali**: sostituito il campo testo libero con il selettore hardware automatico `device(subsystem=tty)` per GPIO UART e adattatori USB-Seriale.

## 1.2.0
- **Gestione persistente `scsconfig`**: collegamento simbolico automatico tra `/config/scsconfig` e `/app/scsconfig`, con esecuzione nella directory `/config`.
- **Output log istantaneo**: introdotto `stdbuf -oL -eL` per eliminare il ritardo di buffering nei log `scs-log`.

## 1.1.0
- **Console Web integrata (Ingress)**: aggiunto terminale interattivo `ttyd` sulla porta `8099` e editor `nano` preinstallato.
- **Comandi rapidi**: introdotti gli alias `scs-log`, `scs-stop` e `scs-start`.

## 1.0.0
- **Prima release**: integrazione dei binari C++ `raspy_scsgate` su Home Assistant OS con gestione automatica fino a 5 tentativi di avvio e supporto broker Mosquitto MQTT.
