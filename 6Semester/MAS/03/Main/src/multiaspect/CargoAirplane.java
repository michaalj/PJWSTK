package multiaspect;

public class CargoAirplane extends Airplane {
    private double maxCargoWeight;

    public CargoAirplane(String id, String model, double maxCargoWeight) {
        super(id, model);
        this.maxCargoWeight = maxCargoWeight;
    }

    public double getMaxCargoWeight() {
        return maxCargoWeight;
    }

    @Override
    public String toString() {
        return super.toString() + ", type=CargoAirplane, maxCargo=" + maxCargoWeight + "kg ]";
    }
}
