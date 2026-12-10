\# Raspy SCSGate - Home Assistant Add-on



Repository ufficiale dell'applicazione (Add-on) per \*\*Home Assistant OS\*\* dedicata al gateway \*\*RASPY\_SCSGATE\*\*, per integrare il bus domotico \*\*BTicino MyHome SCS\*\* tramite \*\*MQTT\*\*.



I binari C++ utilizzati da questa app provengono dal repository \[papergion/raspy\_scsgate\_exe](https://github.com).



\---



\## Caratteristiche principali



\- \*\*Esecuzione nativa in Home Assistant OS\*\* (architettura `aarch64` / Raspberry Pi 3, 4, 5).

\- \*\*Scelta dell'eseguibile\*\* direttamente da interfaccia grafica (`scsgate\_x`, `scsgate\_y`, `scsgate\_z`).

\- \*\*Rilevamento automatico delle porte seriali\*\* (supporta sia la seriale GPIO `/dev/ttyAMA0` sia gli adattatori USB-Seriale).

\- \*\*Console Web integrata (Ingress)\*\* per ispezionare i log dal vivo e lanciare i tool interattivi (`scsmonitor`, `scsdiscover`, `scslog`) senza dover configurare SSH esterni.

\- \*\*Gestione persistente di `scsconfig`\*\* direttamente nella cartella `/config` di Home Assistant.



\---



\## Prerequisiti



1\. \*\*Broker MQTT attivo\*\* (consigliato l'add-on ufficiale \*\*Mosquitto broker\*\* installato dallo store di Home Assistant).

2\. \*\*Interfaccia hardware SCSGate\*\* collegata al Raspberry Pi tramite:

&#x20;  - \*\*Adattatore USB-Seriale\*\* (plug \& play), oppure

&#x20;  - \*\*Pin GPIO UART\*\* (su Home Assistant OS è necessario abilitare la seriale aggiungendo `enable\_uart=1` e `dtoverlay=disable-bt` nel file `config.txt` della partizione di boot).



\---



\## Installazione in Home Assistant



1\. Apri Home Assistant e vai su \*\*Impostazioni\*\* > \*\*Applicazioni\*\* (o \*Add-on\*) > \*\*Negozio\*\*.

2\. Clicca sui \*\*tre puntini in alto a destra\*\* e seleziona \*\*Archivi\*\* (\*Repositories\*).

3\. Incolla l'URL di questo repository:

&#x20;  ```text

&#x20;  https://github.com/papergion/raspy\_scsgate\_addon

&#x20;  ```

4\. Clicca su \*\*Aggiungi\*\* e chiudi la finestra.

5\. Cerca \*\*Raspy SCSGate\*\* nell'elenco dello store, cliccaci sopra e premi \*\*Installa\*\*.



\---



\## Configurazione



Prima di avviare l'applicazione, apri la scheda \*\*Configurazione\*\* e imposta:



| Parametro | Descrizione | Valore predefinito |

| :--- | :--- | :--- |

| \*\*Eseguibile Gateway\*\* | Binario da avviare (`scsgate\_x`, `scsgate\_y` o `scsgate\_z`). | `scsgate\_x` |

| \*\*Porta Seriale SCS\*\* | Seleziona dal menu a tendina la porta GPIO (`/dev/ttyAMA0`) o USB collegata al bus. | `/dev/ttyAMA0` |

| \*\*Broker MQTT\*\* | Indirizzo e porta del server Mosquitto. | `core-mosquitto:1883` |

| \*\*Utente MQTT\*\* | Username di Home Assistant (o utente dedicato) per l'autenticazione MQTT. | \*(vuoto)\* |

| \*\*Password MQTT\*\* | Password dell'utente MQTT. | \*(vuoto)\* |

| \*\*Parametri aggiuntivi\*\* | Eventuali flag extra da riga di comando (es. `-v` per log dettagliati). | \*(vuoto)\* |



Clicca su \*\*Salva\*\* e poi avvia l'app dalla scheda \*\*Informazioni\*\*.



\---



\## Console Web e gestione di `scsconfig`



Una volta avviata l'app, clicca su \*\*Apri interfaccia web\*\* per accedere al terminale integrato (posizionato nella cartella `/config`).



All'interno della console sono disponibili tre comandi rapidi:

\- \*\*`scs-log`\*\*: mostra in tempo reale l'output del gateway.

\- \*\*`scs-stop`\*\*: arresta il gateway liberando la porta seriale (necessario prima di avviare `scsmonitor` o `scsdiscover`).

\- \*\*`scs-start`\*\*: riavvia il gateway in background.



\### Generazione del file `scsconfig`

1\. Apri la Console Web e ferma il gateway con `scs-stop`.

2\. Avvia `scslog -N/dev/ttyAMA0` (o la tua porta USB) per rilevare i dispositivi sul bus e generare il file `discovered`.

3\. Modifica il file con `nano discovered` se necessario e rinominalo in `scsconfig`:

&#x20;  ```bash

&#x20;  mv discovered scsconfig

&#x20;  ```

4\. Riavvia il gateway con `scs-start`: il file `/config/scsconfig` verrà caricato automaticamente ad ogni avvio.



