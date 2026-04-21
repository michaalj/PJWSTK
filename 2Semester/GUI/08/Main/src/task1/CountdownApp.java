package task1;

import javax.swing.*;
import java.awt.*;

public class CountdownApp extends JFrame {
    public CountdownApp() {
        setTitle("Countdown Thread");
        setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        setLayout(new FlowLayout());

        JTextField textField = new JTextField("10");
        textField.setPreferredSize(new Dimension(100, 30));

        JButton button = new JButton("Countdown");
        
        button.putClientProperty("targetField", textField);
        
        button.addActionListener(new MyActionListener());

        add(textField);
        add(button);

        pack();
        setLocationRelativeTo(null);
    }

    public static void main(String[] args) {
        SwingUtilities.invokeLater(() -> new CountdownApp().setVisible(true));
    }
}