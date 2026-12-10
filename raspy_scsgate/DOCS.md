\# Raspy SCSGate



Gateway C++ per collegare il bus \*\*BTicino MyHome SCS\*\* a \*\*Home Assistant\*\* tramite broker \*\*MQTT\*\*.



\## Funzionalità

\- Supporto porte seriali GPIO (`/dev/ttyAMA0`, `/dev/ttyS0`) e adattatori USB-Seriale.

\- Console Web interattiva integrata con comandi rapidi (`scs-log`, `scs-stop`, `scs-start`).

\- Lettura automatica del file di configurazione `/config/scsconfig`.



\## Configurazione iniziale

1\. Installa e avvia l'add-on \*\*Mosquitto broker\*\*.

2\. Nella scheda \*\*Configurazione\*\* di questa app, seleziona l'eseguibile, la porta seriale e inserisci le credenziali MQTT.

3\. Avvia l'app e apri l'\*\*Interfaccia Web\*\* per generare o modificare `/config/scsconfig` tramite `scslog` / `scsdiscover`.



