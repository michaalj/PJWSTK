package task2;

import javax.swing.*;
import java.awt.*;

public class CityChangerApp extends JFrame {
    public CityChangerApp() {
        setTitle("Paris");
        setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        setLayout(new FlowLayout(FlowLayout.CENTER, 10, 10));

        JButton btnLeft = new JButton("Warsaw");
        JButton btnRight = new JButton("Change title...");
        JTextField textField = new JTextField("Paris");
        textField.setPreferredSize(new Dimension(150, 25));

        // 1. Left Button
        btnLeft.addActionListener(e -> textField.setText(btnLeft.getText()));

        // 2. Text Field 
        textField.addActionListener(e -> btnLeft.setText(textField.getText()));

        // 3. Right Button
        btnRight.addActionListener(new TitleChangeListener(this, textField));

        add(btnLeft);
        add(btnRight);
        add(textField);

        pack();
        setLocationRelativeTo(null);
    }

    public static void main(String[] args) {
        SwingUtilities.invokeLater(() -> new CityChangerApp().setVisible(true));
    }
}