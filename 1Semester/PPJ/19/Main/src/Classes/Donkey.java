public class Donkey {
    
    private double mass; // Mass in kilograms
    private Balloon[] balloons;

    public Donkey(double mass) {
        this.mass = mass;
        this.balloons = new Balloon[0];
    }

    // Task 4: Dynamic array resizing
    public void addBalloon(Balloon balloon) {
        Balloon[] tmp = new Balloon[balloons.length + 1];
        for (int i = 0; i < balloons.length; i++) {
            tmp[i] = balloons[i];
        }
        tmp[tmp.length - 1] = balloon;
        balloons = tmp;
    }

    public boolean isFlying() {
        double currentLoadInGrams = 0;
        
        for (Balloon b : balloons) {
            currentLoadInGrams += b.getLoad();
        }
        
        // Convert donkey's mass to grams for correct comparison
        return currentLoadInGrams > (mass * 1000);
    }
}
