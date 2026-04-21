public class Ball {

    private double radius;
    private static int ballCounter = 0;

    private Ball() {
        this.radius = Math.random() * (20.0 - 10.0) + 10.0;
        ballCounter++;
    }

    public static Ball makeBall() {
        return new Ball();
    }

    public static void showCounter() {
        System.out.println("Total Ball objects created: " + ballCounter);
    }
    
}