package inheritance;

public class CargoPlane extends Plane {

    private double cargoWeight;

    public CargoPlane(String id, String model, double cargoWeight) {
        super(id, model);
        this.cargoWeight = cargoWeight;
    }

    public double getCargoWeight() {
        return cargoWeight;
    }

    public void setCargoWeight(double cargoWeight) {
        this.cargoWeight = cargoWeight;
    }

    @Override
    public double getWeight() {
        return getCargoWeight();
    }
}
