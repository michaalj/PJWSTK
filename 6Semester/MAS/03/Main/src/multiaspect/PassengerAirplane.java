package multiaspect;

public class PassengerAirplane extends Airplane {
    private int numberOfSeats;

    public PassengerAirplane(String id, String model, int numberOfSeats) {
        super(id, model);
        this.numberOfSeats = numberOfSeats;
    }

    public int getNumberOfSeats() {
        return numberOfSeats;
    }

    @Override
    public String toString() {
        return super.toString() + ", type=PassengerAirplane, seats=" + numberOfSeats + " ]";
    }
}
