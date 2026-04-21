package Task1;

public class Cuboid extends Rectangle {
    private double h;

    public Cuboid(double a, double b, double h) {
        super(a, b);
        this.h = h;
    }

    public Cuboid(Rectangle p, double h) {
        super(p.getA(), p.getB());
        this.h = h;
    }

    @Override
    public void showArea() {
        double area = 2 * (getA() * getB() + getA() * h + getB() * h);
        System.out.println("Total area of the cuboid: " + Math.round(area * 100.0) / 100.0);
    }

    public void showVolume() {
        double volume = getA() * getB() * h;
        System.out.println("Volume of the cuboid: " + Math.round(volume * 100.0) / 100.0);
    }
}