package devices;

public class Smartphone extends ElectronicDevice implements Callable, Textable, Surfable, Playable {
    private boolean hasSimCard;
    private boolean hasInternetConnection;

    public Smartphone(String producer, double price, boolean hasSimCard, boolean hasInternetConnection) {
        super(producer, price);
        this.hasSimCard = hasSimCard;
        this.hasInternetConnection = hasInternetConnection;
    }

    @Override
    public void call(String number) {
        if (hasSimCard) System.out.println("Smartphone dialing: " + number);
        else System.err.println("Cannot call. No SIM card!");
    }

    @Override
    public void sendMessage(String text) {
        if (hasSimCard) System.out.println("Smartphone sending message: " + text);
        else System.err.println("Cannot send message. No SIM card!");
    }

    @Override
    public void surfInternet() {
        if (hasInternetConnection) System.out.println("Smartphone surfing the net via 5G/WiFi...");
        else System.err.println("Cannot surf. No Internet connection!");
    }

    @Override
    public void playGame(String gameName) {
        System.out.println("Playing mobile game: " + gameName);
    }
}