package task1;

public class Main {
    public static void main(String[] args) throws InterruptedException {
        Letters letters = new Letters("ABCD");
        
        for (Thread t : letters.getThreads()) {
            System.out.println(t.getName());
            
            t.start();
        }

        Thread.sleep(5000);

        for (Thread t : letters.getThreads()) {
            t.interrupt();
        }

        System.out.println("\nThe programme has finished running.");
    }
}