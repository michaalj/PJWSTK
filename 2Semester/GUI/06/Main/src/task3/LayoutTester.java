package task3;

import javax.swing.*;
import java.awt.*;

public class LayoutTester {

    public static void main(String[] args) {
        
        // Options array for the popup dialog
        String[] options = {
            "BorderLayout", 
            "FlowLayout (Left)", 
            "FlowLayout (Right)", 
            "FlowLayout (Center)",
            "GridLayout (1 Row)", 
            "GridLayout (1 Column)", 
            "GridLayout (3 Rows x 2 Cols)"
        };

        // Show a popup prompt at the very beginning
        int choice = JOptionPane.showOptionDialog(
            null, 
            "Choose a Layout Manager to test:", 
            "Layout Selector",
            JOptionPane.DEFAULT_OPTION, 
            JOptionPane.QUESTION_MESSAGE, 
            null, 
            options, 
            options[0]
        );

        if (choice == -1) {
            System.exit(0);
        }

        // Initialize the main frame
        JFrame frame = new JFrame("Task 3: Testing " + options[choice]);
        frame.setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        frame.setSize(450, 300);
        
        JPanel panel = new JPanel();

        // Apply the selected Layout Manager
        switch (choice) {
            case 0: panel.setLayout(new BorderLayout()); break;
            case 1: panel.setLayout(new FlowLayout(FlowLayout.LEFT)); break;
            case 2: panel.setLayout(new FlowLayout(FlowLayout.RIGHT)); break;
            case 3: panel.setLayout(new FlowLayout(FlowLayout.CENTER)); break;
            case 4: panel.setLayout(new GridLayout(1, 0)); break;
            case 5: panel.setLayout(new GridLayout(0, 1)); break;
            case 6: panel.setLayout(new GridLayout(3, 2)); break;
        }

        // Create the required buttons
        JButton b1 = new JButton("Button1");
        JButton b2 = new JButton("Button 2");
        JButton b3 = new JButton("B3");
        JButton b4 = new JButton("B 4");
        JButton b5 = new JButton("Large button numbered 5");

        // Adding buttons to the panel
        if (choice == 0) {
            // BorderLayout
            panel.add(b1, BorderLayout.NORTH);
            panel.add(b2, BorderLayout.SOUTH);
            panel.add(b3, BorderLayout.EAST);
            panel.add(b4, BorderLayout.WEST);
            panel.add(b5, BorderLayout.CENTER);
        } else {
            // FlowLayout and GridLayout
            panel.add(b1);
            panel.add(b2);
            panel.add(b3);
            panel.add(b4);
            panel.add(b5);
        }

        frame.add(panel);
        frame.setLocationRelativeTo(null);
        frame.setVisible(true);
    }
}