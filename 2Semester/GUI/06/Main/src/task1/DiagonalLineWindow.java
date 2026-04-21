package task1;

import javax.swing.*;
import java.awt.*;

public class DiagonalLineWindow extends JPanel {

    @Override
    protected void paintComponent(Graphics g) {
        
        super.paintComponent(g);
        
        int width = getWidth();
        int height = getHeight();

        g.drawLine(0, 0, width, height);
        
        g.drawLine(0, height, width, 0);
    }

    public static void main(String[] args) {
        JFrame frame = new JFrame("Task 1: Diagonals");
        frame.setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        frame.setSize(400, 400);
        
        frame.add(new DiagonalLineWindow());
        
        frame.setLocationRelativeTo(null);
        frame.setVisible(true);
    }
}