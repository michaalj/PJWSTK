package Task1;

public class Pyramid extends Triangle {
    private double h;

    public Pyramid(double a, double h) {
        super(a);
        this.h = h;
    }

    public Pyramid(Triangle t, double h) {
        super(t.getA());
        this.h = h;
    }

    @Override
    public void showArea() {
        double a = getA();
        double baseArea = (a * a * Math.sqrt(3)) / 4;
        double slantHeight = Math.sqrt(h * h + Math.pow((a * Math.sqrt(3)) / 6, 2));
        double wallArea = 3 * (0.5 * a * slantHeight);
        double totalArea = baseArea + wallArea;
        System.out.println("Total area of the pyramid: " + Math.round(totalArea * 100.0) / 100.0);
    }

    public void showVolume() {
        double baseArea = (getA() * getA() * Math.sqrt(3)) / 4;
        double volume = (baseArea * h) / 3;
        System.out.println("Volume of the pyramid: " + Math.round(volume * 100.0) / 100.0);
    }
}