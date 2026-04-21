package task1;

import javax.swing.*;
import java.awt.*;

public class AdderApp extends JFrame {

    public AdderApp() {
        setTitle("Sumator");
        setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        setLayout(new FlowLayout(FlowLayout.CENTER, 10, 10));

        // Creating UI Components
        JLabel labelA = new JLabel("a:");
        JTextField fieldA = new JTextField("0");
        fieldA.setPreferredSize(new Dimension(100, 20));

        JLabel labelB = new JLabel("b:");
        JTextField fieldB = new JTextField("0");
        fieldB.setPreferredSize(new Dimension(100, 20));

        JButton calcButton = new JButton("a+b");

        // Action Listener for the button
        calcButton.addActionListener(e -> {
            try {
                int a = Integer.parseInt(fieldA.getText().trim());
                int b = Integer.parseInt(fieldB.getText().trim());
                
                int sum = a + b;
                calcButton.setText(String.valueOf(sum));
                
            } catch (NumberFormatException ex) {
                // Error handling for invalid inputs
                calcButton.setText("Error");
                JOptionPane.showMessageDialog(this, 
                    "Incorrect data! Please enter valid integers.", 
                    "Input error", 
                    JOptionPane.ERROR_MESSAGE);
            }
        });

        add(labelA);
        add(fieldA);
        add(labelB);
        add(fieldB);
        add(calcButton);

        pack();
        setLocationRelativeTo(null);
    }

    public static void main(String[] args) {
        SwingUtilities.invokeLater(() -> new AdderApp().setVisible(true));
    }
}