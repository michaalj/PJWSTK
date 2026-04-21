package UniqueAttribute;

import java.util.*;

public class Gate {

    private static List<Gate> extent = new ArrayList<>();

    private String number;
    private String status;
    private List<String> assignedFlights = new ArrayList<>();
    private Terminal terminal;

    public Gate(String number, String status) throws Exception {
        this.number = number;
        setStatus(status);
        extent.add(this);
    }

    public String getNumber() {
        return number;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) throws Exception {
        if (!"free".equalsIgnoreCase(status) && !"occupied".equalsIgnoreCase(status)) {
            throw new Exception("Invalid gate status: '" + status + "'. Allowed statuses: 'free', 'occupied'.");
        }
        this.status = status;
    }

    public void addLot(String lotId) {
        assignedFlights.add(lotId);
    }

    public List<String> getAssignedFlights() {
        return assignedFlights;
    }

    public Terminal getTerminal() {
        return terminal;
    }

    public void setTerminal(Terminal terminal) {
        if (this.terminal != null && this.terminal != terminal) {
            this.terminal.removeGate(this);
        }
        this.terminal = terminal;
        if (terminal != null) {
            boolean alreadyLinked = false;
            for(Gate existingGate : terminal.getGates()) {
                if(existingGate == this) {
                    alreadyLinked = true;
                    break;
                }
            }
            if (!alreadyLinked) {
                terminal.addGate(this);
            }
        }
    }

    public void removeTerminal() {
        this.terminal = null;
    }

    public static List<Gate> getExtent() {
        return extent;
    }

    public void removeFromExtent() {
        if (this.terminal != null) {
            this.terminal.removeGate(this);
        }
        extent.remove(this);
    }

    @Override
    public String toString() {
        return "UniqueAttribute.Gate{" +
                "number='" + number + '\'' +
                ", status='" + status + '\'' +
                ", assignedFlights=" + assignedFlights +
                ", terminal=" + (terminal != null ? terminal.getNumber() : "none") +
                '}';
    }

}