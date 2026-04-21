package zad1;


import javafx.application.Platform;
import javafx.embed.swing.JFXPanel;
import javafx.scene.Scene;
import javafx.scene.web.WebView;

import javax.swing.*;
import java.awt.*;
import java.awt.event.ActionEvent;
import java.awt.event.ActionListener;

public class InterfejsUzytkownika {
    private JFrame frame;
    private JTextField countryField;
    private JTextField cityField;
    private JTextField currencyField;
    private JFXPanel jfxPanel;
    private TextArea dataInfoArea;

    public InterfejsUzytkownika() {

        frame = new JFrame();
        frame.setSize(1500, 800);
        frame.setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);

        showInfoMessage();

        JPanel topPanel = new JPanel();
        frame.getContentPane().add(topPanel, BorderLayout.NORTH);
        topPanel.setBackground(Color.CYAN);

        jfxPanel = new JFXPanel();
        frame.getContentPane().add(jfxPanel, BorderLayout.CENTER);

        dataInfoArea = new TextArea();
        frame.getContentPane().add(dataInfoArea, BorderLayout.PAGE_END);
        dataInfoArea.setBackground(Color.CYAN);
        Font font = new Font("Helvetica", 7, 24);
        dataInfoArea.setFont(font);
        dataInfoArea.setEditable(false);

        JButton changeLocationButton = new JButton("Change location!");
        topPanel.add(changeLocationButton);

        changeLocationButton.addActionListener(new ActionListener() {
            public void actionPerformed(ActionEvent e) {
                fetchUserData();
            }
        });

        frame.setVisible(true);
    }

    private void showInfoMessage() {
        JOptionPane.showMessageDialog(frame,
                "Programme only supports English.",
                "Information",
                JOptionPane.INFORMATION_MESSAGE);
    }

    private void fetchUserData() {
        JDialog dialog = new JDialog(frame, "Your location", true);
        dialog.setLayout(new GridLayout(4, 2));

        dialog.add(new JLabel("Country:"));
        countryField = new JTextField();
        dialog.add(countryField);

        dialog.add(new JLabel("City:"));
        cityField = new JTextField();
        dialog.add(cityField);

        dialog.add(new JLabel("Currency:"));
        currencyField = new JTextField();
        dialog.add(currencyField);

        JButton ok = new JButton("OK");
        JButton cancel = new JButton("CANCEL");

        dialog.add(ok);
        dialog.add(cancel);

        ok.addActionListener(new ActionListener() {
            public void actionPerformed(ActionEvent arg0) {
                Service service = new Service(countryField.getText(), cityField.getText(), currencyField.getText());
                dataInfoArea.setText("Description: \n" + "\nCountry: (In) " + service.getCountryName() +
                        " (you will pay in) " + service.getCurrencyCode() + ".\n" +
                        "\nWeather: (Today's forecast: " + service.parseWeatherFromString(service.getWeather(cityField.getText())) + " )\n" +
                        "\nExchange rate: " + service.getRateFor(currencyField.getText()) + "\n" +
                        "\nNBP rate:  (1 PLN = " + service.getNBPRate() + " " + currencyField.getText() + ")");
                loadWikipedia(cityField.getText());

                dialog.dispose();
            }
        });

        cancel.addActionListener(new ActionListener() {
            public void actionPerformed(ActionEvent e) {
                dialog.dispose();
            }
        });
        dialog.pack();
        dialog.setLocationRelativeTo(frame);
        dialog.setVisible(true);
    }

    private void loadWikipedia(String city) {
        Platform.runLater(() -> {
            WebView webView = new WebView();
            String cityName = city.replace(" ", "_");
            webView.getEngine().load("https://en.wikipedia.org/wiki/" + cityName);
            Scene scene = new Scene(webView);
            jfxPanel.setScene(scene);
        });
    }
}
