package Task1;

public class Phone {
    private String communicationInterface;
    private String color;

    public Phone(String communicationInterface, String color) {
        this.communicationInterface = communicationInterface;
        this.color = color;
    }

    public void call(String number) {
        System.out.println("Calling: " + number);
    }

    public void displayCallHistory() {
        System.out.println("No history");
    }

    public String getCommunicationInterface() { return communicationInterface; }
    public String getColor() { return color; }

    @Override
    public String toString() {
        return communicationInterface + " " + color;
    }
}