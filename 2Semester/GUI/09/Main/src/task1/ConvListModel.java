package task1;

import javax.swing.*;

public class ConvListModel extends AbstractListModel<String> {
    private int min, max;

    public ConvListModel(int min, int max) {
        this.min = min;
        this.max = max;
    }

    @Override
    public int getSize() {
        return max - min + 1;
    }

    @Override
    public String getElementAt(int index) {
        int celsius = min + index;
        int fahrenheit = (celsius * 9) / 5 + 32;
        return celsius + " degrees C = " + fahrenheit + " degrees F";
    }

    public int getMin() {
        return min;
    }
}