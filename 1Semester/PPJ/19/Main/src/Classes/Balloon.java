public class Balloon {
    
    private double helium;

    public Balloon() {
        // Random helium volume between 0.005 and 0.009 m^3
        helium = Math.random() * (0.009 - 0.005) + 0.005;
    }

    public double getLoad() {
        // If 0.007 m^3 lifts 6 grams, then 'helium' lifts (6 * helium / 0.007) grams
        return 6 * helium / 0.007;
    }
}
