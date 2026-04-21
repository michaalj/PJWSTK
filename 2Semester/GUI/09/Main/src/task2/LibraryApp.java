package task2;

import javax.swing.*;
import java.awt.*;

public class LibraryApp {

    public static void main(String[] args) {
        
        SwingUtilities.invokeLater(() -> {
            JFrame frame = new JFrame("Task 2: Library Table");
            frame.setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
            frame.setLayout(new BorderLayout());

            int rowHeight = 100;
            BookTableModel model = new BookTableModel("book.csv", rowHeight);
            JTable jTable = new JTable(model);
            jTable.setRowHeight(rowHeight);
            
            jTable.setSelectionMode(ListSelectionModel.SINGLE_SELECTION);
            
            frame.add(new JScrollPane(jTable), BorderLayout.CENTER);

            // --- UI PANEL FOR ADDING AND REMOVING ROWS ---

            JPanel controlPanel = new JPanel();
            JButton btnAdd = new JButton("Add New Book");
            JButton btnRemove = new JButton("Remove Selected");

            btnAdd.addActionListener(e -> model.addDummyRow(rowHeight));
            
            btnRemove.addActionListener(e -> {
                int selectedRow = jTable.getSelectedRow();
                if (selectedRow != -1) {
                    model.removeRow(selectedRow);
                } else {
                    JOptionPane.showMessageDialog(frame, "Please select a row to delete.");
                }
            });

            controlPanel.add(btnAdd);
            controlPanel.add(btnRemove);
            frame.add(controlPanel, BorderLayout.SOUTH);

            frame.setSize(800, 600);
            frame.setLocationRelativeTo(null);
            frame.setVisible(true);
        });
    }
}