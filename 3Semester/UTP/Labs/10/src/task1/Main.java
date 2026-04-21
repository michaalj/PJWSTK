package task1;

import java.beans.PropertyVetoException;

public class Main {
    public static void main(String[] args) {
        Purchase purch = new Purchase("computer", "no promotion", 3000.00);
        System.out.println(purch);

        purch.addVetoableChangeListener(evt -> {
            if (evt.getPropertyName().equals("price") && (double) evt.getNewValue() < 1000) {
                throw new PropertyVetoException("Price change to: " + evt.getNewValue() + " not allowed", evt);
            }
        });

        purch.addPropertyChangeListener(evt ->
            System.out.println("Change value of: " + evt.getPropertyName()
                + " from: " + evt.getOldValue() + " to: " + evt.getNewValue())
        );

        try {
            purch.setData("in promotion");
            purch.setPrice(2000.00);
            System.out.println(purch);

            purch.setPrice(500.00);
        } catch (PropertyVetoException exc) {
            System.out.println(exc.getMessage());
        }
        System.out.println(purch);
    }
}
