package inheritance;

public class PassengerPlane extends Plane {
    private int passengerCount;
    private final double AVG_WEIGHT_PER_PASSENGER = 85.0;

    public PassengerPlane(String id, String model, int passengerCount) {
        super(id, model);
        this.passengerCount = passengerCount;
    }

    public int getPassengerCount() {
        return passengerCount;
    }

    public double getPassengerWeight() {
        return passengerCount * AVG_WEIGHT_PER_PASSENGER;
    }

    @Override
    public double getWeight() {
        return getPassengerWeight();
    }
}
