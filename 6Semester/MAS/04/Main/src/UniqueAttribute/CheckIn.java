package UniqueAttribute;

import java.util.ArrayList;
import java.util.List;

public class CheckIn {

    private static List<CheckIn> extent = new ArrayList<>();

    public enum Status { COMPLETED, IN_PROGRESS, PENDING }

    private Status status;
    private Terminal terminal;

    public CheckIn(Status status) {
        this.status = status;
        extent.add(this);
    }

    public Terminal getTerminal() {
        return terminal;
    }

    public void setTerminal(Terminal terminal) {
        if (this.terminal != null && this.terminal != terminal) {
            this.terminal.removeCheckIn(this);
        }
        this.terminal = terminal;
        if (terminal != null) {
            boolean alreadyLinked = false;
            for(CheckIn existingCheckIn : terminal.getCheckIns()) {
                if(existingCheckIn == this) {
                    alreadyLinked = true;
                    break;
                }
            }
            if (!alreadyLinked) {
                terminal.addCheckIn(this);
            }
        }
    }

    public void removeTerminal() {
        this.terminal = null;
    }

    public Status getStatus() {
        return status;
    }

    public static List<CheckIn> getExtent() {
        return extent;
    }

    public void removeFromExtent() {
        if (this.terminal != null) {
            this.terminal.removeCheckIn(this);
        }
        extent.remove(this);
    }

    @Override
    public String toString() {
        return "UniqueAttribute.CheckIn{" +
                "status=" + status +
                ", terminal=" + (terminal != null ? terminal.getNumber() : "none") +
                '}';
    }
}