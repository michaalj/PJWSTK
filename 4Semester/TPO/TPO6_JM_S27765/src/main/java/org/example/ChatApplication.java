package org.example;

import javax.jms.JMSException;
import javax.swing.*;
import java.awt.*;
import java.awt.event.ActionEvent;
import java.awt.event.ActionListener;
import java.awt.event.WindowAdapter;
import java.awt.event.WindowEvent;

public class ChatApplication {
    private JTextArea messagesArea;
    private JTextField inputField;
    private JTextField nickField;
    private JButton nickButton;
    private String clientId;
    private boolean isNickSet = false;
    private ChatConsumer consumer;

    public ChatApplication() {
        JFrame frame = new JFrame("Chat Application");
        frame.setSize(500, 400);
        frame.setDefaultCloseOperation(JFrame.DO_NOTHING_ON_CLOSE);
        frame.addWindowListener(new WindowAdapter() {
            @Override
            public void windowClosing(WindowEvent e) {
                if (isNickSet) {
                    sendGoodbyeMessage();
                }
                System.exit(0);
            }
        });

        messagesArea = new JTextArea();
        messagesArea.setEditable(false);

        inputField = new JTextField();
        nickField = new JTextField("Enter your nick");
        nickButton = new JButton("Set Nick");

        nickButton.addActionListener(new ActionListener() {
            @Override
            public void actionPerformed(ActionEvent e) {
                setNick();
            }
        });

        JButton sendButton = new JButton("Send");
        sendButton.addActionListener(new ActionListener() {
            @Override
            public void actionPerformed(ActionEvent e) {
                sendMessage();
            }
        });

        JPanel panel = new JPanel();
        panel.setLayout(new BorderLayout());
        panel.add(new JScrollPane(messagesArea), BorderLayout.CENTER);

        JPanel inputPanel = new JPanel();
        inputPanel.setLayout(new BorderLayout());
        inputPanel.add(inputField, BorderLayout.CENTER);
        inputPanel.add(sendButton, BorderLayout.EAST);

        JPanel topPanel = new JPanel();
        topPanel.setLayout(new BorderLayout());
        topPanel.add(nickField, BorderLayout.CENTER);
        topPanel.add(nickButton, BorderLayout.EAST);

        panel.add(inputPanel, BorderLayout.SOUTH);
        panel.add(topPanel, BorderLayout.NORTH);

        frame.add(panel);
        frame.setVisible(true);

        startConsumer();
    }

    private void setNick() {
        if (!isNickSet) {
            clientId = nickField.getText();
            if (!clientId.isEmpty()) {
                isNickSet = true;
                nickField.setEditable(false);
                nickButton.setEnabled(false);
                sendWelcomeMessage();
            }
        }
    }

    private void sendWelcomeMessage() {
        try {
            ChatProducer.sendMessage(clientId + " has joined the chat!", "Buongiorno");
        } catch (JMSException e) {
            e.printStackTrace();
        }
    }

    private void sendGoodbyeMessage() {
        try {
            ChatProducer.sendMessage(clientId + " has left the chat!", "Adios");
        } catch (JMSException e) {
            e.printStackTrace();
        }
    }

    private void sendMessage() {
        String message = inputField.getText();
        if (!message.isEmpty() && isNickSet) {
            try {
                ChatProducer.sendMessage(message, clientId);
                inputField.setText("");
            } catch (JMSException e) {
                e.printStackTrace();
            }
        }
    }

    private void startConsumer() {
        try {
            consumer = new ChatConsumer(messagesArea);
            consumer.start();
        } catch (JMSException e) {
            e.printStackTrace();
        }
    }

    public static void main(String[] args) {
        SwingUtilities.invokeLater(new Runnable() {
            @Override
            public void run() {
                new ChatApplication();
            }
        });
    }
}
