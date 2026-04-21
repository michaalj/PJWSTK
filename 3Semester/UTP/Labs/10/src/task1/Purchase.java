package task1;

import java.beans.*;
import java.io.Serializable;

public class Purchase implements Serializable {
    private String prod;
    private String data;
    private double price;
    private final VetoableChangeSupport vetoSupport = new VetoableChangeSupport(this);
    private final PropertyChangeSupport changeSupport = new PropertyChangeSupport(this);

    public Purchase(String prod, String data, double price) {
        this.prod = prod;
        this.data = data;
        this.price = price;
    }

    public String getProd() { return prod; }
    public void setProd(String prod) { this.prod = prod; }

    public String getData() { return data; }
    public void setData(String data) throws PropertyVetoException {
        changeSupport.firePropertyChange("data", this.data, data);
        this.data = data;
    }

    public double getPrice() { return price; }
    public void setPrice(double price) throws PropertyVetoException {
        vetoSupport.fireVetoableChange("price", this.price, price);
        changeSupport.firePropertyChange("price", this.price, price);
        this.price = price;
    }

    public void addVetoableChangeListener(VetoableChangeListener l) { vetoSupport.addVetoableChangeListener(l); }
    public void removeVetoableChangeListener(VetoableChangeListener l) { vetoSupport.removeVetoableChangeListener(l); }
    public void addPropertyChangeListener(PropertyChangeListener l) { changeSupport.addPropertyChangeListener(l); }
    public void removePropertyChangeListener(PropertyChangeListener l) { changeSupport.removePropertyChangeListener(l); }

    @Override
    public String toString() {
        return "Purchase [prod=" + prod + ", data=" + data + ", price=" + price + "]";
    }
}
