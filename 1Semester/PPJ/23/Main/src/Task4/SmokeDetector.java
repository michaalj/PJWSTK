package Task4;

public class SmokeDetector {
    public void check() throws Alarm {
        if (Math.random() < 0.2) {
            throw new Alarm("Smoke detected! Fire alarm activated!");
        } else {
            System.out.println("Detector: The air is clean.");
        }
    }
}