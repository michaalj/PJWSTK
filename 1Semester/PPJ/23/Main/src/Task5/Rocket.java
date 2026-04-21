package Task5;

public class Rocket {
    private String name;
    private int fuelWeight;

    public Rocket(String name, int fuelWeight) {
        this.name = name;
        this.fuelWeight = fuelWeight;
    }

    public void refuel() {
        int addedFuel = (int) (Math.random() * 500);
        fuelWeight += addedFuel;
        System.out.println("Refueled: " + addedFuel + " units. Current fuel: " + fuelWeight);
    }

    public void launch() throws Exception {
        if (fuelWeight < 1000) {
            throw new Exception("Launch canceled - insufficient fuel.");
        }
        System.out.println("Rocket " + name + " launched successfully! (Fuel: " + fuelWeight + ")");
    }
}