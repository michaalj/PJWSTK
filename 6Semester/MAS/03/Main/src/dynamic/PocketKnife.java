package dynamic;

public class PocketKnife extends Opener {
    private String material;

    public PocketKnife(Opener existingOpener, String material) {
        super(existingOpener.productionYear, "dynamic.PocketKnife");
        this.material = material;
        Opener.removeFromExtent(existingOpener);
    }

    public PocketKnife(int productionYear, String material) {
        super(productionYear, "dynamic.PocketKnife");
        this.material = material;
    }

    public String getMaterial() {
        return this.material;
    }

    @Override
    public String toString() {
        return super.toString() + ", material: " + material;
    }
}
