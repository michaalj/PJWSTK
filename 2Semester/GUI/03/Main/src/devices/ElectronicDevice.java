package devices;

public abstract class ElectronicDevice {
    private String producer;
    private double price;

    public ElectronicDevice(String producer, double price) {
        this.producer = producer;
        this.price = price;
    }

    public String getProducer() { return producer; }
    public double getPrice() { return price; }

    @Override
    public String toString() {
        return this.getClass().getSimpleName() + " [Producer: " + producer + ", Price: $" + price + "]";
    }
}