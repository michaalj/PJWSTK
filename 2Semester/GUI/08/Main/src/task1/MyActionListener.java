package task1;

import javax.swing.*;
import java.awt.event.ActionEvent;
import java.awt.event.ActionListener;

public class MyActionListener implements ActionListener {
    @Override
    public void actionPerformed(ActionEvent e) {
        JButton button = (JButton) e.getSource();
        
        JTextField textField = (JTextField) button.getClientProperty("targetField");

        if (textField != null) {
            try {
                int startValue = Integer.parseInt(textField.getText().trim());
                
                button.setEnabled(false);

                // Start a new background thread for counting down
                new Thread(() -> {
                    try {
                        for (int i = startValue - 1; i >= 0; i--) {
                            Thread.sleep(1000);
                            
                            final int currentValue = i;
                            SwingUtilities.invokeLater(() -> textField.setText(String.valueOf(currentValue)));
                        }
                    } catch (InterruptedException ex) {
                        ex.printStackTrace();
                    } finally {
                        SwingUtilities.invokeLater(() -> button.setEnabled(true));
                    }
                }).start();

            } catch (NumberFormatException ex) {
                JOptionPane.showMessageDialog(null, "Enter a valid integer!");
            }
        }
    }
}