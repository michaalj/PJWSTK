package task1;

public class Letters {
    private final String letters;
    private Thread[] threads;
    private volatile boolean running = false;

    public Letters(String letters) {
        this.letters = letters;
    }

    public Thread[] getThreads() {
        threads = new Thread[letters.length()];
        for (int i = 0; i < letters.length(); i++) {
            final int idx = i;
            threads[i] = new Thread(() -> {
                try {
                    while (running) {
                        System.out.print(letters.charAt(idx));
                        Thread.sleep(1000);
                    }
                } catch (InterruptedException e) {
                    Thread.currentThread().interrupt();
                }
            });
            threads[i].setName("Thread " + letters.charAt(i));
        }
        return threads;
    }

    public void start() {
        running = true;
        for (Thread t : threads) {
            t.start();
        }
    }

    public void stop() {
        running = false;
        for (Thread t : threads) {
            try {
                t.join();
            } catch (InterruptedException e) {
                Thread.currentThread().interrupt();
            }
        }
    }
}
