package devices;

public class GameConsole extends ElectronicDevice implements Playable, Surfable {
    private boolean hasInternetConnection;

    public GameConsole(String producer, double price, boolean hasInternetConnection) {
        super(producer, price);
        this.hasInternetConnection = hasInternetConnection;
    }

    @Override
    public void playGame(String gameName) {
        System.out.println("Launching game: " + gameName + " on TV.");
    }

    @Override
    public void surfInternet() {
        if (hasInternetConnection) System.out.println("Opening browser on console...");
        else System.err.println("Cannot browse. No Internet connection!");
    }
}