package org.example;

import javax.jms.*;
import org.apache.activemq.ActiveMQConnectionFactory;
import javax.swing.*;

public class ChatConsumer {
    private static final String URL = "tcp://localhost:61616";
    private static final String TOPIC_NAME = "chatTopic";
    private final JTextArea messagesArea;

    public ChatConsumer(JTextArea messagesArea) {
        this.messagesArea = messagesArea;
    }

    public void start() throws JMSException {
        ConnectionFactory connectionFactory = new ActiveMQConnectionFactory(URL);
        Connection connection = connectionFactory.createConnection();
        connection.start();

        Session session = connection.createSession(false, Session.AUTO_ACKNOWLEDGE);
        Topic topic = session.createTopic(TOPIC_NAME);
        MessageConsumer consumer = session.createConsumer(topic);

        consumer.setMessageListener(new MessageListener() {
            @Override
            public void onMessage(Message message) {
                if (message instanceof TextMessage) {
                    try {
                        String text = ((TextMessage) message).getText();
                        SwingUtilities.invokeLater(() -> messagesArea.append(text + "\n"));
                    } catch (JMSException e) {
                        e.printStackTrace();
                    }
                }
            }
        });
    }
}


