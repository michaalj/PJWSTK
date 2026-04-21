package zad1;

import javax.swing.*;
import java.awt.*;
import java.awt.event.ActionEvent;
import java.io.IOException;
import java.nio.ByteBuffer;
import java.nio.channels.SocketChannel;
import java.nio.charset.Charset;

public class Admin extends JFrame {
    private JTextField topicField;
    private JTextField messageField;
    private JTextArea outputArea;
    private SocketChannel channel;
    private static Charset charset = Charset.forName("UTF-8");

    public Admin() {
        super("Admin/Publisher Interface");
        setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        setSize(500, 400);
        initComponents();
        setVisible(true);
        connectToServer();
    }

    private void initComponents() {
        JPanel topPanel = new JPanel(new GridLayout(4, 2));

        topicField = new JTextField();
        JButton addButton = new JButton("Add Topic");
        JButton removeButton = new JButton("Remove Topic");

        messageField = new JTextField();
        JButton publishButton = new JButton("Publish Message");

        addButton.addActionListener(e -> updateTopic("add"));
        removeButton.addActionListener(e -> updateTopic("remove"));
        publishButton.addActionListener(this::publishMessage);

        topPanel.add(new JLabel("Topic:"));
        topPanel.add(topicField);
        topPanel.add(addButton);
        topPanel.add(removeButton);
        topPanel.add(new JLabel("Message:"));
        topPanel.add(messageField);

        outputArea = new JTextArea();
        outputArea.setEditable(false);
        JScrollPane scrollPane = new JScrollPane(outputArea);

        setLayout(new BorderLayout());
        add(topPanel, BorderLayout.NORTH);
        add(publishButton, BorderLayout.CENTER);
        add(scrollPane, BorderLayout.SOUTH);
    }

    private void connectToServer() {
        try {
            channel = SocketChannel.open(new java.net.InetSocketAddress("localhost", 12345));
            channel.configureBlocking(false);
            System.out.println("Connected to server as admin");
        } catch (IOException e) {
            e.printStackTrace();
        }
    }

    private void updateTopic(String command) {
        String topic = topicField.getText();
        if (!topic.isEmpty()) {
            try {
                String message = command + " " + topic;
                ByteBuffer buffer = charset.encode(message + "\n");
                channel.write(buffer);
                outputArea.append("Topic " + topic + (command.equals("add") ? " added." : " removed.") + "\n");
                topicField.setText("");
            } catch (IOException e) {
                e.printStackTrace();
            }
        }
    }


    private void publishMessage(ActionEvent event) {
        String topic = topicField.getText();
        String message = messageField.getText();
        if (!topic.isEmpty() && !message.isEmpty()) {
            try {
                String fullMessage = "publish " + topic + " " + message;
                ByteBuffer buffer = charset.encode(fullMessage + "\n");
                channel.write(buffer);
                outputArea.append("Published to " + topic + ": " + message + "\n");
                messageField.setText("");
            } catch (IOException e) {
                e.printStackTrace();
            }
        }
    }

    public static void main(String[] args) {
        SwingUtilities.invokeLater(Admin::new);
    }
}
