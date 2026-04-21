package task1;

import javax.swing.*;
import java.awt.*;

public class TemperatureApp {

    public static void main(String[] args) {
        SwingUtilities.invokeLater(() -> {
            JFrame frame = new JFrame("Task 1: Temperature List");
            JList<String> jList = new JList<>();
            ConvListModel model = new ConvListModel(-70, 60);
            jList.setModel(model);

            jList.setCellRenderer(new DefaultListCellRenderer() {
                @Override
                public Component getListCellRendererComponent(JList<?> list, Object value, int index, boolean isSelected, boolean cellHasFocus) {
                    Component c = super.getListCellRendererComponent(list, value, index, isSelected, cellHasFocus);
                    
                    int currentTemp = model.getMin() + index;

                    // Apply colors only if the item is NOT selected
                    if (!isSelected) {
                        if (currentTemp > 25) {
                            c.setForeground(Color.RED);
                        } else if (currentTemp < 6) {
                            c.setForeground(Color.BLUE);
                        } else {
                            c.setForeground(Color.BLACK);
                        }
                    }
                    ((JLabel) c).setHorizontalAlignment(SwingConstants.CENTER);
                    return c;
                }
            });

            frame.add(new JScrollPane(jList));
            frame.setSize(300, 500);
            frame.setLocationRelativeTo(null);
            frame.setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
            frame.setVisible(true);
        });
    }
}