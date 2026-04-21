# TPO6 - JMS-Based Group Chat (ActiveMQ)

## Description

A desktop chat application (Swing) using Java Message Service (JMS) with an Apache ActiveMQ broker. Multiple users can communicate through a shared JMS topic (`chatTopic`). Theory material is in `../U_JMSCHAT.pdf`.

## Architecture

```
ChatApplication (GUI)
    |                   \
    | send               \ receive (MessageListener)
    v                     v
ChatProducer          ChatConsumer
    |                     |
    v                     v
  ActiveMQ broker (tcp://localhost:61616)
        Topic: "chatTopic"
```

## Project Structure

```
src/main/java/org/example/
├── ChatApplication.java  # Swing GUI — nick field, message input, chat area
├── ChatProducer.java     # Sends TextMessage to JMS topic (NON_PERSISTENT)
└── ChatConsumer.java     # Receives messages via MessageListener
pom.xml                   # Maven, Java 1.8, javax.jms-api 2.0.1, activemq-all 5.16.3
```

## How It Works

1. Enter a nick and click **Set Nick** — a welcome message is broadcast to all users.
2. Type a message and click **Send** — all connected users receive it instantly.
3. Closing the window sends a goodbye message.

## Running

### 1. Start ActiveMQ

```bash
# Download from: https://activemq.apache.org/components/classic/download/
activemq start
# Broker available at: tcp://localhost:61616
# Admin console: http://localhost:8161  (admin / admin)
```

### 2. Start the application

```bash
mvn clean package
java -jar target/TPO6_JM_S27765-1.0-SNAPSHOT.jar
```

Launch multiple instances (separate windows) to test group chat.

## Requirements

- Java 1.8+
- Apache Maven 3.x
- Apache ActiveMQ 5.16.x running locally on port 61616

## Author

Michał Jarek, s27765
