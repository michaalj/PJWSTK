package inheritance;

public abstract class Plane {
    private String id;
    private String model;

    public Plane(String id, String model) {
        this.id = id;
        this.model = model;
    }

    public String getId() {
        return id;
    }

    public String getModel() {
        return model;
    }

    public abstract double getWeight();

    @Override
    public String toString() {
        return "Plane{" +
                "id='" + id + '\'' +
                ", model='" + model + '\'' +
                ", weight=" + getWeight() +
                '}';
    }
}
