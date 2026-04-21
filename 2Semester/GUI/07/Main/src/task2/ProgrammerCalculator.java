package task2;

import javax.swing.*;
import javax.swing.border.TitledBorder;
import java.awt.*;
import java.awt.event.ActionEvent;
import java.util.HashMap;
import java.util.Map;

public class ProgrammerCalculator extends JFrame {

    private JTextField display;
    private Map<String, JButton> numButtons;
    
    // Calculator State Variables
    private int currentBase = 10;
    private long accumulator = 0;
    private String currentOperator = "";
    private boolean isNewInput = true;

    public ProgrammerCalculator() {
        setTitle("Calculator");
        setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        setLayout(new BorderLayout(5, 5));
        setSize(300, 400);

        // --- TOP: Display ---
        display = new JTextField("0");
        display.setFont(new Font("Monospaced", Font.BOLD, 24));
        display.setHorizontalAlignment(JTextField.RIGHT);
        display.setEditable(false);
        display.setBackground(Color.WHITE);
        add(display, BorderLayout.NORTH);

        // --- MIDDLE: Radio Buttons (Base Selection) ---
        JPanel radioPanel = new JPanel(new FlowLayout());
        radioPanel.setBorder(new TitledBorder("system liczbowy"));
        radioPanel.setBackground(new Color(255, 204, 51));

        JRadioButton hexRadio = new JRadioButton("szesnastkowy");
        JRadioButton decRadio = new JRadioButton("dziesiętny", true); // Default selected
        JRadioButton binRadio = new JRadioButton("binarny");

        hexRadio.setOpaque(false);
        decRadio.setOpaque(false);
        binRadio.setOpaque(false);

        ButtonGroup baseGroup = new ButtonGroup();
        baseGroup.add(hexRadio);
        baseGroup.add(decRadio);
        baseGroup.add(binRadio);

        radioPanel.add(hexRadio);
        radioPanel.add(decRadio);
        radioPanel.add(binRadio);
        add(radioPanel, BorderLayout.CENTER);

        // --- BOTTOM: Keypad ---
        JPanel keypadPanel = new JPanel(new GridLayout(6, 4, 2, 2));
        keypadPanel.setBackground(new Color(255, 204, 51));
        
        numButtons = new HashMap<>();
        String[] buttonLabels = {
            "0", "1", "2", "3",
            "4", "5", "6", "7",
            "8", "9", "A", "B",
            "C", "D", "E", "F",
            "CE", "=", "+", "-",
            "*", "/", "", ""
        };

        for (String label : buttonLabels) {
            if (label.isEmpty()) {
                keypadPanel.add(new JLabel());
                continue;
            }

            JButton btn = new JButton(label);
            btn.setFont(new Font("Arial", Font.BOLD, 14));
            
            // Differentiating numbers from operators
            if ("0123456789ABCDEF".contains(label)) {
                numButtons.put(label, btn);
                btn.addActionListener(this::handleNumberInput);
            } else if ("+-*/=".contains(label)) {
                btn.setForeground(Color.RED);
                btn.addActionListener(this::handleOperatorInput);
            } else if (label.equals("CE")) {
                btn.setForeground(Color.RED);
                btn.addActionListener(e -> clear());
            }
            
            keypadPanel.add(btn);
        }

        add(keypadPanel, BorderLayout.SOUTH);

        // --- Adding Listeners for Base Change ---
        hexRadio.addActionListener(e -> changeBase(16));
        decRadio.addActionListener(e -> changeBase(10));
        binRadio.addActionListener(e -> changeBase(2));

        updateButtonStates();
        setLocationRelativeTo(null);
    }

    private void handleNumberInput(ActionEvent e) {
        String digit = ((JButton) e.getSource()).getText();
        if (isNewInput) {
            display.setText(digit);
            isNewInput = false;
        } else {
            display.setText(display.getText() + digit);
        }
    }

    private void handleOperatorInput(ActionEvent e) {
        String operator = ((JButton) e.getSource()).getText();
        if (!isNewInput || operator.equals("=")) {
            calculate();
        }
        currentOperator = operator.equals("=") ? "" : operator;
        isNewInput = true;
    }

    private void calculate() {
        try {
            long currentValue = Long.parseLong(display.getText(), currentBase);
            switch (currentOperator) {
                case "+": accumulator += currentValue; break;
                case "-": accumulator -= currentValue; break;
                case "*": accumulator *= currentValue; break;
                case "/": 
                    if (currentValue == 0) throw new ArithmeticException("Division by 0");
                    accumulator /= currentValue; 
                    break;
                default: accumulator = currentValue; break;
            }
            display.setText(Long.toString(accumulator, currentBase).toUpperCase());
        } catch (Exception ex) {
            display.setText("Error");
            isNewInput = true;
        }
    }

    private void clear() {
        display.setText("0");
        accumulator = 0;
        currentOperator = "";
        isNewInput = true;
    }

    private void changeBase(int newBase) {
        if (currentBase == newBase) return;
        try {
            long val = Long.parseLong(display.getText(), currentBase);
            currentBase = newBase;
            display.setText(Long.toString(val, currentBase).toUpperCase());
            updateButtonStates();
            isNewInput = true;
        } catch (NumberFormatException ex) {
            clear();
            currentBase = newBase;
            updateButtonStates();
        }
    }

    private void updateButtonStates() {
        for (Map.Entry<String, JButton> entry : numButtons.entrySet()) {
            char c = entry.getKey().charAt(0);
            boolean isHex = c >= 'A' && c <= 'F';
            boolean isDec = c >= '2' && c <= '9';
            
            if (currentBase == 2) {
                entry.getValue().setEnabled(c == '0' || c == '1');
            } else if (currentBase == 10) {
                entry.getValue().setEnabled(!isHex);
            } else if (currentBase == 16) {
                entry.getValue().setEnabled(true);
            }
        }
    }

    public static void main(String[] args) {
        SwingUtilities.invokeLater(() -> new ProgrammerCalculator().setVisible(true));
    }
}