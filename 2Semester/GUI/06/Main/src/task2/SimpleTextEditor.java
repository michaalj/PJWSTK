package task2;

import javax.swing.*;
import java.awt.*;

public class SimpleTextEditor extends JFrame {

    private JTextArea textArea;

    public SimpleTextEditor() {
        setTitle("Task 2: Simple Text Editor");
        setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        setSize(500, 400);

        textArea = new JTextArea("Type your text here...\nTry typing something!");
        
        JScrollPane scrollPane = new JScrollPane(textArea);
        add(scrollPane, BorderLayout.CENTER);
    }

    public void configureTextArea(Color bgColor, Color fontColor, String fontFamily, int fontSize, int fontStyle) {
        textArea.setBackground(bgColor);
        textArea.setForeground(fontColor);
        textArea.setFont(new Font(fontFamily, fontStyle, fontSize));
    }

    public static void main(String[] args) {
        SimpleTextEditor editor = new SimpleTextEditor();
        
        // Applying styles: Dark background, Green text, Dialog font, size 16, Bold + Italic
        editor.configureTextArea(
            new Color(40, 44, 52),
            new Color(152, 195, 121),
            "Dialog",
            16,
            Font.BOLD | Font.ITALIC
        );
        
        editor.setLocationRelativeTo(null);
        editor.setVisible(true);
    }
}