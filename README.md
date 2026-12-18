# Raspy SCSGate - Home Assistant Add-on

Repository ufficiale dell'applicazione (Add-on) per **Home Assistant OS** dedicata al gateway **RASPY_SCSGATE**, per integrare il bus domotico **SCS** tramite **MQTT**.

I binari C++ utilizzati da questa app provengono dal repository [papergion/raspy_scsgate_exe](https://github.com/papergion/raspy_scsgate_exe).
---

## 🤖 Assistente AI per Configurazione e Supporto

Hai dubbi sull'installazione dell'add-on, sull'abilitazione della seriale GPIO su Raspberry Pi o sulla creazione del file `knxconfig`? 
Puoi interrogare direttamente tutta la documentazione tecnica e i manuali PDF tramite l'assistente AI dedicato:

👉 **[Apri l'Assistente AI (Gemini Notebook)](https://notebook.google.com/notebook/6e64f579-f1e7-462e-867e-3958dc81ecd4)**

*(Nota: l'assistente risponde basandosi esclusivamente sui manuali e sulle guide ufficiali del progetto. È richiesto un account Google gratuito per l'accesso).*

---

## Caratteristiche principali

- **Esecuzione nativa in Home Assistant OS** (architetture `aarch64` per Raspberry Pi 3/4/5 e `amd64` per PC/Mini-PC x86_64).
- **Scelta dell'eseguibile** direttamente da interfaccia grafica (`scsgate_x`, `scsgate_y`, `scsgate_z`).
- **Rilevamento automatico delle porte seriali** (supporta sia la seriale GPIO `/dev/ttyAMA0` sia gli adattatori USB-Seriale).
- **Console Web integrata (Ingress)** per ispezionare i log dal vivo e lanciare i tool interattivi (`scsmonitor`, `scsdiscover`, `scslog`) senza dover configurare SSH esterni.
- **Gestione persistente di `scsconfig`** direttamente nella cartella `/config` di Home Assistant.

---

## Prerequisiti

1. **Broker MQTT attivo** (consigliato l'add-on ufficiale **Mosquitto broker** installato dallo store di Home Assistant).
2. **Interfaccia hardware SCSGate** collegata tramite:
   - **Adattatore USB-Seriale** (plug & play su Raspberry Pi e PC x86_64), oppure
   - **Pin GPIO UART** su Raspberry Pi (su Home Assistant OS è necessario abilitare la seriale aggiungendo `enable_uart=1` e `dtoverlay=disable-bt` nel file `config.txt` della partizione di boot).

---

## Installazione in Home Assistant

1. Apri Home Assistant e vai su **Impostazioni** > **Applicazioni** (o *Add-on*) > **Negozio**.
2. Clicca sui **tre puntini in alto a destra** e seleziona **Archivi** (*Repositories*).
3. Incolla l'URL di questo repository (`https://github.com/papergion/raspy_scsgate_addon`) e clicca su **Aggiungi**.
4. Chiudi la finestra, cerca **Raspy SCSGate** nell'elenco dello store, cliccaci sopra e premi **Installa**.

---

## Configurazione

Prima di avviare l'applicazione, apri la scheda **Configurazione** e imposta:

| Parametro | Descrizione | Valore predefinito |
| :--- | :--- | :--- |
| **Eseguibile Gateway** | Binario da avviare (`scsgate_x`, `scsgate_y` o `scsgate_z`). | `scsgate_x` |
| **Porta Seriale SCS** | Seleziona dal menu a tendina la porta GPIO (`/dev/ttyAMA0`) o USB collegata al bus. | `/dev/ttyAMA0` |
| **Broker MQTT** | Indirizzo e porta del server Mosquitto. | `core-mosquitto:1883` |
| **Utente MQTT** | Username di Home Assistant (o utente dedicato) per l'autenticazione MQTT. | *(vuoto)* |
| **Password MQTT** | Password dell'utente MQTT. | *(vuoto)* |
| **Parametri aggiuntivi** | Eventuali flag extra da riga di comando (es. `-v` per log dettagliati). | *(vuoto)* |

Clicca su **Salva** e poi avvia l'app dalla scheda **Informazioni**.

---

## Console Web e gestione di `scsconfig`

Una volta avviata l'app, clicca su **Apri interfaccia web** per accedere al terminale integrato (posizionato nella cartella `/config`).

All'interno della console sono disponibili tre comandi rapidi:
- **`scs-log`**: mostra in tempo reale l'output del gateway.
- **`scs-stop`**: arresta il gateway liberando la porta seriale (necessario prima di avviare `scsmonitor` o `scsdiscover`).
- **`scs-start`**: riavvia il gateway in background.

### Generazione del file `scsconfig`
1. Apri la Console Web e ferma il gateway con `scs-stop`.
2. Avvia `scslog -N/dev/ttyAMA0` (o la tua porta USB) per rilevare i dispositivi sul bus e generare il file `discovered`.
3. Modifica il file con `nano discovered` se necessario e rinominalo in `scsconfig`:
   ```bash
   mv discovered scsconfig
   ```
4. Riavvia il gateway con `scs-start`: il file `/config/scsconfig` verrà caricato automaticamente ad ogni avvio.


---

## Utilizzo con Home Assistant Container (Docker puro, senza HAOS)

Se non utilizzi Home Assistant OS (quindi non hai il menu *Applicazioni / Add-on*), puoi comunque compilare ed eseguire lo stesso container su qualsiasi sistema Linux (`aarch64` o `x86_64`) tramite **Docker** o **Docker Compose**.

### 1. Compila l'immagine Docker
Clona questo repository sul tuo server Linux ed esegui la build nella cartella `raspy_scsgate`:

```bash
git clone https://github.com/papergion/raspy_scsgate_addon
cd raspy_scsgate_addon/raspy_scsgate
docker build -t raspy_scsgate:latest .
```

### 2. Crea il file di configurazione `options.json`
Crea una cartella locale (es. `./scsgate_data` e `./scsgate_config`) e inserisci le tue opzioni in `./scsgate_data/options.json`:

```json
{
  "eseguibile": "scsgate_x",
  "porta_seriale": "/dev/ttyUSB0",
  "broker": "127.0.0.1:1883",
  "utente": "tuo_utente_mqtt",
  "password": "tua_password_mqtt",
  "parametri_extra": "-v"
}
```

### 3. Avvia il container
Lancia il container passando la porta seriale e montando le due cartelle:

```bash
docker run -d \
  --name raspy_scsgate \
  --restart unless-stopped \
  --network host \
  --device=/dev/ttyUSB0:/dev/ttyUSB0 \
  -v \$(pwd)/scsgate_data:/data \
  -v \$(pwd)/scsgate_config:/config \
  raspy_scsgate:latest
```

- L'eventuale file `scsconfig` va inserito dentro `./scsgate_config/scsconfig`.
- La **Console Web** sarà raggiungibile direttamente dal browser all'indirizzo `http://<IP_DEL_SERVER>:8099`.






---

## Utilizzo nativo su Linux senza Docker (Raspberry Pi OS / Ubuntu / Debian)

Se installi il gateway direttamente su un sistema Linux tradizionale (senza Home Assistant OS né Docker), puoi eseguire direttamente i binari precompilati dal repository `raspy_scsgate_exe` come servizio di sistema (`systemd`).

### 1. Scarica i binari
Clona il repository degli eseguibili (richiede `glibc >= 2.38`, es. Raspberry Pi OS Bookworm/Trixie recente o Ubuntu 24.04+):

```bash
GH="https://github.com"
git clone "\${GH}/papergion/raspy_scsgate_exe.git" /opt/raspy_scsgate
```

Scegli la cartella in base all'architettura della tua macchina (`bin64` per Raspberry Pi ARM64, oppure `x86_64` per PC):

```bash
# Esempio per Raspberry Pi (ARM64) - sostituisci bin64 con x86_64 su PC:
chmod +x /opt/raspy_scsgate/bin64/*
echo "/opt/raspy_scsgate/bin64" | sudo tee /etc/ld.so.conf.d/scsgate.conf
sudo ldconfig
```

### 2. Crea un servizio `systemd` per l'avvio automatico
Crea il file `/etc/systemd/system/scsgate.service`:

```ini
[Unit]
Description=Gateway SCS-MQTT (Raspy SCSGate)
After=network.target mosquitto.service

[Service]
Type=simple
WorkingDirectory=/opt/raspy_scsgate/bin64
ExecStart=/opt/raspy_scsgate/bin64/scsgate_x -N/dev/ttyAMA0 -B127.0.0.1:1883 -Utuo_utente -Ptua_password
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
```

Abilita e avvia il servizio:

```bash
sudo systemctl daemon-reload
sudo systemctl enable --now scsgate.service
```

Per controllare i log in tempo reale usa `journalctl -u scsgate.service -f`.


