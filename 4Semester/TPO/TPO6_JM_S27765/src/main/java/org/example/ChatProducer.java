package org.example;

import javax.jms.*;
import org.apache.activemq.ActiveMQConnectionFactory;

public class ChatProducer {
    private static final String URL = "tcp://localhost:61616";
    private static final String TOPIC_NAME = "chatTopic";

    public static void sendMessage(String message, String clientId) throws JMSException {
        ConnectionFactory connectionFactory = new ActiveMQConnectionFactory(URL);
        Connection connection = connectionFactory.createConnection();
        connection.start();

        Session session = connection.createSession(false, Session.AUTO_ACKNOWLEDGE);
        Topic topic = session.createTopic(TOPIC_NAME);
        MessageProducer producer = session.createProducer(topic);
        producer.setDeliveryMode(DeliveryMode.NON_PERSISTENT);

        TextMessage textMessage = session.createTextMessage(clientId + ": " + message);
        producer.send(textMessage);

        session.close();
        connection.close();
    }
}