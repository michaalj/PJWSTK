package zad1;

import javax.swing.*;
import java.awt.*;
import java.awt.event.ActionEvent;
import java.io.IOException;
import java.nio.ByteBuffer;
import java.nio.charset.Charset;
import java.nio.channels.SocketChannel;

public class Client extends JFrame {
    private JTextField inputField;
    private JTextArea outputArea;
    private SocketChannel channel;
    private static Charset charset = Charset.forName("UTF-8");

    public Client() {
        super("News Client");
        setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        setSize(400, 300);
        initComponents();
        setVisible(true);
        connectToServer();
        new Thread(this::readMessages).start();
    }

    private void initComponents() {
        inputField = new JTextField();
        JButton subscribeButton = new JButton("Subscribe");
        JButton unsubscribeButton = new JButton("Unsubscribe");
        outputArea = new JTextArea();
        outputArea.setEditable(false);
        JScrollPane scrollPane = new JScrollPane(outputArea);

        subscribeButton.addActionListener(e -> updateSubscription("subscribe", inputField.getText()));
        unsubscribeButton.addActionListener(e -> updateSubscription("unsubscribe", inputField.getText()));

        JPanel buttonPanel = new JPanel();
        buttonPanel.add(subscribeButton);
        buttonPanel.add(unsubscribeButton);

        setLayout(new BorderLayout());
        add(inputField, BorderLayout.NORTH);
        add(buttonPanel, BorderLayout.CENTER);
        add(scrollPane, BorderLayout.SOUTH);
    }

    private void connectToServer() {
        try {
            channel = SocketChannel.open(new java.net.InetSocketAddress("localhost", 12345));
            channel.configureBlocking(false);
            System.out.println("Connected to server");
        } catch (IOException e) {
            e.printStackTrace();
        }
    }

    private void updateSubscription(String type, String topic) {
        if (!topic.isEmpty()) {
            try {
                String command = type + " " + topic;
                ByteBuffer buffer = charset.encode(command + "\n");
                channel.write(buffer);
                inputField.setText("");
                outputArea.append(type + " " + topic + "\n");
            } catch (IOException e) {
                e.printStackTrace();
            }
        }
    }

    private void readMessages() {
        ByteBuffer buffer = ByteBuffer.allocate(1024);
        try {
            while (true) {
                if (channel.read(buffer) > 0) {
                    buffer.flip();
                    String message = charset.decode(buffer).toString();
                    buffer.clear();
                    if (message.startsWith("Topic removed: ")) {
                        String removedTopic = message.substring("Topic removed: ".length()).trim();
                        updateMessages("Unsubscribed from removed topic: " + removedTopic);
                    } else {
                        updateMessages(message.trim());
                    }
                }
            }
        } catch (IOException e) {
            e.printStackTrace();
        }
    }

    private void updateMessages(String message) {
        SwingUtilities.invokeLater(() -> outputArea.append(message + "\n"));
    }

    public static void main(String[] args) {
        SwingUtilities.invokeLater(Client::new);
    }
}
