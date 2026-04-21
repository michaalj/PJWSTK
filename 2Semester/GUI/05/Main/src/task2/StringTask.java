package task2;

public class StringTask implements Runnable {
    
    private String textToAppend;
    private int targetCount;
    private volatile String result;
    private volatile TaskState state;
    private Thread taskThread;

    public StringTask(String text, int count) {
        this.textToAppend = text;
        this.targetCount = count;
        this.result = "";
        this.state = TaskState.CREATED;
    }

    public String getResult() {
        return result;
    }

    public TaskState getState() {
        return state;
    }

    public void start() {
        if (state == TaskState.CREATED) {
            state = TaskState.RUNNING;
            taskThread = new Thread(this);
            taskThread.start();
        }
    }

    public void abort() {
        if (state == TaskState.RUNNING) {
            state = TaskState.ABORTED;
            if (taskThread != null) {
                taskThread.interrupt();
            }
        }
    }

    public boolean isDone() {
        return state == TaskState.READY || state == TaskState.ABORTED;
    }

    @Override
    public void run() {
        for (int i = 0; i < targetCount; i++) {
            if (Thread.currentThread().isInterrupted() || state == TaskState.ABORTED) {
                state = TaskState.ABORTED;
                return;
            }
            result += textToAppend;
        }
        
        state = TaskState.READY;
    }
}