# TPO4 - Publish-Subscribe System (NIO Selectors)

## Description

A publish-subscribe application built on Java NIO with a non-blocking Selector. The server manages topic subscriptions and broadcasts messages to all subscribers. Theory material is in `../Klienci i serwery NIO.pdf`.

## Architecture

```
Admin (GUI)            Client (GUI)
    |                      |
    | publish / remove      | subscribe / unsubscribe
    v                      v
        Server (NIO Selector, port 12345)
        Map<SocketChannel, Set<String>>  ← subscriptions per client
```

## Project Structure

```
src/zad1/
├── Server.java   # NIO server — Selector, command handling, broadcast
├── Client.java   # Subscriber GUI — subscribes to topics, displays incoming messages
└── Admin.java    # Publisher GUI — adds/removes topics, publishes messages
```

## Protocol (TCP commands)

| Command | Sender | Description |
|---------|--------|-------------|
| `subscribe <topic>` | Client | Adds topic to client's subscriptions |
| `unsubscribe <topic>` | Client | Removes topic from client's subscriptions |
| `publish <topic> <message>` | Admin | Broadcasts message to all subscribers of the topic |
| `remove <topic>` | Admin | Removes topic and notifies all its subscribers |

## Running

1. Start `Server` — listens on port 12345 (NIO, non-blocking).
2. Start `Client` — enter a topic and click **Subscribe**; messages appear automatically.
3. Start `Admin` — enter a topic and message, click **Publish Message**.

## Requirements

- Java 1.8+
- IDE: IntelliJ IDEA or Eclipse

## Author

Michał Jarek, s27765
