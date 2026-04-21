package dynamic;

import java.util.HashSet;
import java.util.Set;

public abstract class Opener {
    protected int productionYear;
    protected String type;

    private static Set<Opener> extent = new HashSet<>();

    public Opener(int productionYear, String type) {
        this.productionYear = productionYear;
        this.type = type;
        extent.add(this);
    }

    public String getType() {
        return type;
    }

    public static Set<Opener> getExtent() {
        return extent;
    }

    public static void removeFromExtent(Opener o) {
        extent.remove(o);
    }

    @Override
    public String toString() {
        return getClass().getSimpleName() + ": Production year = " + productionYear;
    }
}
