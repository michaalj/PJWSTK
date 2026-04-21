package task1;

import javax.swing.*;
import java.awt.*;
import java.util.concurrent.*;

public class TaskManager extends JFrame {
    private final DefaultListModel<Future<String>> taskListModel = new DefaultListModel<>();
    private final JList<Future<String>> taskList = new JList<>(taskListModel);
    private final JButton startButton = new JButton("Start Task");
    private final JButton cancelButton = new JButton("Cancel Task");
    private final JButton showResultButton = new JButton("Show Result");
    private final ExecutorService executor = Executors.newFixedThreadPool(5);

    public TaskManager() {
        setTitle("Task Manager");
        setSize(650, 500);
        setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        setLocationRelativeTo(null);

        JPanel panel = new JPanel(new BorderLayout());
        panel.add(new JScrollPane(taskList), BorderLayout.CENTER);

        JPanel buttonPanel = new JPanel(new FlowLayout());
        buttonPanel.add(startButton);
        buttonPanel.add(cancelButton);
        buttonPanel.add(showResultButton);
        panel.add(buttonPanel, BorderLayout.SOUTH);
        add(panel);

        startButton.addActionListener(e -> {
            Callable<String> callable = () -> {
                Thread.sleep(3000);
                return "Task completed";
            };
            taskListModel.addElement(executor.submit(callable));
        });

        cancelButton.addActionListener(e -> {
            int idx = taskList.getSelectedIndex();
            if (idx != -1) {
                Future<String> task = taskList.getSelectedValue();
                if (task != null) {
                    task.cancel(true);
                    taskListModel.remove(idx);
                }
            }
        });

        showResultButton.addActionListener(e -> {
            Future<String> task = taskList.getSelectedValue();
            if (task != null && task.isDone()) {
                try {
                    JOptionPane.showMessageDialog(this, "Result: " + task.get());
                } catch (InterruptedException | ExecutionException ex) {
                    ex.printStackTrace();
                }
            }
        });
    }

    public static void main(String[] args) {
        SwingUtilities.invokeLater(() -> new TaskManager().setVisible(true));
    }
}
