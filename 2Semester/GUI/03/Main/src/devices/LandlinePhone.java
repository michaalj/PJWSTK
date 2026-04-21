package devices;

public class LandlinePhone extends ElectronicDevice implements Callable {

    public LandlinePhone(String producer, double price) {
        super(producer, price);
    }

    @Override
    public void call(String number) {
        System.out.println("Landline dialing: " + number);
    }
}