package zad1;

import javax.swing.*;
import java.awt.*;
import java.awt.event.ActionEvent;
import java.awt.event.ActionListener;

public class ClientGUI extends JFrame {

    private JTextField wordInput;
    private JTextField languageInput;
    private JTextField translationOutput;
    private JButton translateButton;
    private Client client;
    private JTextField portField;

    public ClientGUI() {
        super("Dictionary");
        initComponents();
        initClient();
        setUpLayout();
        addListeners();
        setDefaultCloseOperation(EXIT_ON_CLOSE);
        setSize(400, 200);
        setVisible(true);
    }

    private void initComponents() {
        wordInput = new JTextField();
        languageInput = new JTextField();
        portField = new JTextField();
        translateButton = new JButton("Translate");
        translationOutput = new JTextField();
        translationOutput.setEditable(false);
    }

    private void initClient() {
        client = new Client("localhost", 1234);
    }

    private void setUpLayout() {
        setLayout(new GridLayout(4, 2));
        add(new JLabel("Word:"));
        add(wordInput);
        add(new JLabel("Language code:"));
        add(languageInput);
        add(new JLabel("Port:"));
        add(portField);
        add(translateButton);
        add(translationOutput);
    }

    private void addListeners() {
        translateButton.addActionListener(new ActionListener() {
            @Override
            public void actionPerformed(ActionEvent e) {
                String word = wordInput.getText();
                String languageCode = languageInput.getText();
                String portString = portField.getText();
                int port;
                try {
                    port = Integer.parseInt(portString);
                } catch (NumberFormatException ex) {
                    translationOutput.setText("Invalid port number.");
                    return;
                }

                if (port < 1024 || port > 65535) {
                    translationOutput.setText("Port must be between 1024 and 65535.");
                    return;
                }

                String translation = client.sendRequestToMainServer(word + ";" + languageCode + ";" + port);
                translationOutput.setText(translation);
            }
        });
    }

    public static void main(String[] args) {
        SwingUtilities.invokeLater(new Runnable() {
            @Override
            public void run() {
                new ClientGUI();
            }
        });
    }
}
