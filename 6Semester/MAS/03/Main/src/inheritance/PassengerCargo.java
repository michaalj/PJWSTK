package inheritance;

public class PassengerCargo extends PassengerPlane implements CargoFeature {

    private CargoPlane cargo;

    public PassengerCargo(String id, String model, int passengerCount, double cargoWeight) {
        super(id, model, passengerCount);
        this.cargo = new CargoPlane(id, model, cargoWeight);
    }

    @Override
    public double getCargoWeight() {
        return cargo != null ? cargo.getCargoWeight() : 0.0;
    }

    public void setCargoWeight(double weight) {
        if (cargo != null) {
            cargo.setCargoWeight(weight);
        }
    }

    @Override
    public double getWeight() {
        return getPassengerWeight() + getCargoWeight();
    }

    @Override
    public double getPassengerWeight() {
        return super.getPassengerWeight();
    }

    public void removeCargo() {
        this.cargo = null;
    }
}
