package Task1;

public class Triangle {
    private double a;

    public Triangle(double a) {
        this.a = a;
    }

    public double getA() { return a; }

    public void showArea() {
        double area = (a * a * Math.sqrt(3)) / 4;
        System.out.println("Area of the equilateral triangle: " + Math.round(area * 100.0) / 100.0);
    }
}