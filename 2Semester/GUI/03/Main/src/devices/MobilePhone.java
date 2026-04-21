package devices;

public class MobilePhone extends ElectronicDevice implements Callable, Textable {
    private boolean hasSimCard;

    public MobilePhone(String producer, double price, boolean hasSimCard) {
        super(producer, price);
        this.hasSimCard = hasSimCard;
    }

    @Override
    public void call(String number) {
        if (hasSimCard) System.out.println("Mobile dialing: " + number);
        else System.err.println("Cannot call. No SIM card!");
    }

    @Override
    public void sendMessage(String text) {
        if (hasSimCard) System.out.println("Sending SMS: " + text);
        else System.err.println("Cannot send SMS. No SIM card!");
    }
}