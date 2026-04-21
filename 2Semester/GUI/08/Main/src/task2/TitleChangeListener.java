package task2;

import javax.swing.*;
import java.awt.event.ActionEvent;
import java.awt.event.ActionListener;

public class TitleChangeListener implements ActionListener {
    private JFrame targetFrame;
    private JTextField sourceField;

    public TitleChangeListener(JFrame targetFrame, JTextField sourceField) {
        this.targetFrame = targetFrame;
        this.sourceField = sourceField;
    }

    @Override
    public void actionPerformed(ActionEvent e) {
        targetFrame.setTitle(sourceField.getText());
    }
}