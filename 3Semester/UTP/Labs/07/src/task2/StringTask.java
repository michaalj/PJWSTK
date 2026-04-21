package task2;

public class StringTask implements Runnable {
    private final String stringToRepeat;
    private final int repeatCount;
    private volatile TaskState state = TaskState.CREATED;
    private String result = "";

    public StringTask(String stringToRepeat, int repeatCount) {
        this.stringToRepeat = stringToRepeat;
        this.repeatCount = repeatCount;
    }

    public String getResult() {
        return result;
    }

    public TaskState getState() {
        return state;
    }

    public void start() {
        new Thread(this).start();
    }

    public void abort() {
        state = TaskState.ABORTED;
    }

    public boolean isDone() {
        return state == TaskState.READY || state == TaskState.ABORTED;
    }

    @Override
    public void run() {
        state = TaskState.RUNNING;
        for (int i = 0; i < repeatCount && state == TaskState.RUNNING; i++) {
            result = result + stringToRepeat;
        }
        if (state == TaskState.RUNNING) {
            state = TaskState.READY;
        }
    }
}
