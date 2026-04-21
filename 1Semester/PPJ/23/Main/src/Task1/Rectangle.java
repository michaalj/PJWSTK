package Task1;

public class Rectangle {
    private double a;
    private double b;

    public Rectangle(double a, double b) {
        this.a = a;
        this.b = b;
    }

    public double getA() { return a; }
    public double getB() { return b; }

    public void showArea() {
        double area = a * b;
        System.out.println("Rectangle area: " + Math.round(area * 100.0) / 100.0);
    }
}