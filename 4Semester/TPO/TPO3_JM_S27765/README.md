# TPO3 - Distributed Dictionary System

## Description

A multi-server translation system built on TCP sockets. The architecture consists of a main server (router), multiple language servers (dictionaries), and clients (console and GUI). The architecture diagram is in `../tpo_note_03_01.png`.

## Architecture

```
ClientGUI / Client
     |
     | TCP :1234
     v
ServerGlowny  (router — ConcurrentHashMap: language code → port)
     |
     | TCP :<language server port>
     v
ServerJezykowy  (HashMap dictionary: word → translation)
     |
     | TCP :<client port>  (response sent directly back to client)
     v
ClientGUI / Client
```

## Project Structure

```
src/zad1/
├── ServerGlowny.java    # Main server on port 1234 — routes translation requests
├── ServerJezykowy.java  # Language server — loads dictionary file, registers with main server
├── Client.java          # Console and programmatic client
└── ClientGUI.java       # Swing GUI client
ENdictionary             # Sample English dictionary (format: word translation)
SPdictionary             # Sample Spanish dictionary
```

## Communication Protocol

- **Language server registration:** `<languageCode>;<port>` (2 parameters)
- **Translation request from client:** `<word>;<languageCode>;<replyPort>` (3 parameters)
- Main server returns an empty string when forwarding, or an error message for unknown language code
- The translation is sent directly from the language server to the client on the specified reply port

## Startup Order

1. `ServerGlowny` — listens on port 1234
2. `ServerJezykowy` — prompts for dictionary path, language code, and port; registers with main server
3. `ClientGUI` or `Client` — sends translation requests

## Requirements

- Java 1.8+
- Dictionary files in format: `word translation` (one pair per line, space-separated)

## Author

Michał Jarek, s27765
