package task1;

import java.util.ArrayList;
import java.util.List;

public class Letters {
    private List<Thread> threads;

    public Letters(String text) {
        threads = new ArrayList<>();
        
        for (char c : text.toCharArray()) {
            String letter = String.valueOf(c);
            
            Thread thread = new Thread(() -> {
                try {
                    while (!Thread.currentThread().isInterrupted()) {
                        System.out.print(letter);
                        Thread.sleep(1000);
                    }
                } catch (InterruptedException e) {
                    return;
                }
            }, "Thread " + letter);
            
            threads.add(thread);
        }
    }

    public List<Thread> getThreads() {
        return threads;
    }
}