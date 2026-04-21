package Task1;

public class Prism extends Triangle {
    private double h;

    public Prism(double a, double h) {
        super(a);
        this.h = h;
    }

    public Prism(Triangle t, double h) {
        super(t.getA());
        this.h = h;
    }

    @Override
    public void showArea() {
        double baseArea = (getA() * getA() * Math.sqrt(3)) / 4;
        double wallArea = 3 * (getA() * h);
        double totalArea = 2 * baseArea + wallArea;
        System.out.println("Total area of the prism: " + Math.round(totalArea * 100.0) / 100.0);
    }

    public void showVolume() {
        double baseArea = (getA() * getA() * Math.sqrt(3)) / 4;
        double volume = baseArea * h;
        System.out.println("Volume of the prism: " + Math.round(volume * 100.0) / 100.0);
    }
}