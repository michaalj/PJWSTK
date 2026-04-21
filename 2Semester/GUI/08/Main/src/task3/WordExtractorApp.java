package task3;

import javax.swing.*;
import java.awt.*;
import java.util.LinkedHashSet;
import java.util.Set;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

public class WordExtractorApp extends JFrame {
    private JTextArea textArea;
    private String originalText = "";

    public WordExtractorApp() {
        setTitle("WORDS");
        setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        setSize(400, 300);
        setLayout(new BorderLayout());

        textArea = new JTextArea("Hi Agata!!! (_ 3 _ ) Hi Daria!\\nGood evening - Hello!");
        add(new JScrollPane(textArea), BorderLayout.CENTER);

        JPanel buttonPanel = new JPanel();
        JButton btnBack = new JButton("Back");
        JButton btnShowWords = new JButton("Show words");

        btnBack.addActionListener(e -> textArea.setText(originalText));

        btnShowWords.addActionListener(e -> {
            originalText = textArea.getText();
            
            // Extract unique words
            Set<String> uniqueWords = new LinkedHashSet<>();
            Matcher m = Pattern.compile("[\\p{L}0-9]+").matcher(originalText);
            
            while (m.find()) {
                uniqueWords.add(m.group().toLowerCase());
            }

            // Text rebuilt
            StringBuilder sb = new StringBuilder();
            for (String word : uniqueWords) {
                sb.append(word).append("\n");
            }
            
            textArea.setText(sb.toString());
        });

        buttonPanel.add(btnBack);
        buttonPanel.add(btnShowWords);
        add(buttonPanel, BorderLayout.SOUTH);

        setLocationRelativeTo(null);
    }

    public static void main(String[] args) {
        SwingUtilities.invokeLater(() -> new WordExtractorApp().setVisible(true));
    }
}