# Java Networking Project

A set of four Java networking tasks demonstrating TCP socket programming, SSL/TLS encryption, multi-client chat servers, and file transfer over both plain and secure connections.

---

## Project Structure

```
src/
├── task1/  Server.java       — Plain TCP file server (multi-threaded)
├── task2/  ChatServer.java   — Plain TCP multi-client chat server
├── task3/  Server.java       — SSL/TLS file server (multi-threaded)
└── task4/  ChatServer.java   — SSL/TLS multi-client chat server
```

---

## Prerequisites

- Java 11 or newer
- `keytool` (bundled with the JDK) — required for SSL keystores in Tasks 3 & 4

---

## files/ Directory

Tasks 1 and 3 serve files from a `files/` directory located in the working directory from which the server is launched. Create it and populate it before starting the server:

```bash
mkdir files
echo "Hello World" > files/example.txt
```

---

## Tasks

### Task 1 — Plain TCP File Server

A multi-threaded server that accepts TCP clients concurrently and responds to two commands:

| Command          | Response                                       |
|------------------|------------------------------------------------|
| `FILE LIST`      | Lists all `.txt` files in the `files/` folder  |
| `GET <filename>` | Returns the content of the specified file      |
| *(other)*        | Returns `NO SUCH COMMAND`                      |
| `GET <missing>`  | Returns `NO SUCH FILE`                         |

**Compile & run:**
```bash
javac -d bin src/task1/Server.java
java -cp bin task1.Server <port>
```

**Test with netcat:**
```bash
echo "FILE LIST" | nc localhost <port>
echo "GET example.txt" | nc localhost <port>
```

---

### Task 2 — Plain TCP Multi-Client Chat Server

A multi-threaded chat server. Every connected client receives messages sent by any other client. Each client is handled in its own daemon thread. Messages are prefixed with the sender's ID (e.g. `client1: hello`).

**Compile & run:**
```bash
javac -d bin src/task2/ChatServer.java
java -cp bin task2.ChatServer <port>
```

**Test (open multiple terminals):**
```bash
nc localhost <port>
```

---

### Task 3 — SSL/TLS File Server

Functionally identical to Task 1, but all communication is encrypted using SSL/TLS via `SSLServerSocket`. Requires a Java keystore passed via JVM system properties.

**Generate a self-signed keystore (testing only):**
```bash
keytool -genkeypair -alias server -keyalg RSA -keysize 2048 \
  -keystore keystore.jks -validity 365
```

**Compile & run:**
```bash
javac -d bin src/task3/Server.java
java -cp bin \
  -Djavax.net.ssl.keyStore=keystore.jks \
  -Djavax.net.ssl.keyStorePassword=<password> \
  task3.Server <port>
```

---

### Task 4 — SSL/TLS Multi-Client Chat Server

Functionally identical to Task 2, but all connections are encrypted using SSL/TLS. Each client runs in its own daemon thread. Messages are broadcast to all clients except the sender, prefixed with the sender's ID.

**Compile & run:**
```bash
javac -d bin src/task4/ChatServer.java
java -cp bin \
  -Djavax.net.ssl.keyStore=keystore.jks \
  -Djavax.net.ssl.keyStorePassword=<password> \
  task4.ChatServer <port>
```

---

## Security Notes

- **Never commit** keystores, certificates, or private keys to version control (covered by `.gitignore`).
- All servers guard against **path traversal attacks** — `GET ../../etc/passwd` style requests are rejected.
- The self-signed certificate approach is suitable for local testing only. Use a CA-signed certificate in production.
- Tasks 1 and 2 transmit data in **plain text** — use only on trusted/local networks.

---

## Implementation Notes

| Task | Concurrency       | Transport | Thread-safety mechanism                                        |
|------|-------------------|-----------|----------------------------------------------------------------|
| 1    | Per-client thread | Plain TCP | `try-with-resources`, daemon threads                           |
| 2    | Per-client thread | Plain TCP | `CopyOnWriteArrayList`                                         |
| 3    | Per-client thread | SSL/TLS   | `try-with-resources`, daemon threads                           |
| 4    | Per-client thread | SSL/TLS   | `Collections.synchronizedSet` + `synchronized` on iteration   |