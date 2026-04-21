package dynamic;

public class Knife extends Opener {
    private double length;

    public Knife(Opener existingOpener, double length) {
        super(existingOpener.productionYear, "dynamic.Knife");
        this.length = length;
        Opener.removeFromExtent(existingOpener);
    }

    public Knife(int productionYear, double length) {
        super(productionYear, "dynamic.Knife");
        this.length = length;
    }

    public double getLength() {
        return length;
    }

    @Override
    public String toString() {
        return super.toString() + ", length: " + length + " cm";
    }
}
