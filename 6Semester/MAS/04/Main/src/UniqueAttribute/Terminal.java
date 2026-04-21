package UniqueAttribute;

import java.util.*;

public class Terminal {

    private static List<Terminal> extent = new ArrayList<>();
    private static Set<Integer> existingNumbers = new HashSet<>();

    private final String number;
    private List<Gate> gates = new ArrayList<>();
    private List<CheckIn> checkIns = new ArrayList<>();
    private Set<String> supportedAirlines = new HashSet<>();

    private final int numericId;

    public Terminal(int numericId) throws Exception {
        if (existingNumbers.contains(numericId)) {
            throw new Exception("UniqueAttribute.Terminal number must be unique. ID: " + numericId + " already exists.");
        }
        this.numericId = numericId;
        this.number = "T" + numericId;
        existingNumbers.add(numericId);
        extent.add(this);
    }

    public String getNumber() {
        return number;
    }

    public List<Gate> getGates() {
        return gates;
    }

    public List<CheckIn> getCheckIns() {
        return checkIns;
    }

    public void addGate(Gate gate) {
        if (gate == null) {
            throw new IllegalArgumentException("UniqueAttribute.Gate cannot be null.");
        }
        if (!gates.contains(gate)) {
            gates.add(gate);
            gate.setTerminal(this);
        }
    }

    public void removeGate(Gate gate) {
        if (gate == null) {
            return;
        }
        if (gates.remove(gate)) {
            gate.removeTerminal();
        }
    }

    public void addCheckIn(CheckIn checkIn) {
        if (checkIn == null) {
            throw new IllegalArgumentException("UniqueAttribute.CheckIn cannot be null.");
        }
        if (!checkIns.contains(checkIn)) {
            checkIns.add(checkIn);
            checkIn.setTerminal(this);
        }
    }

    public void removeCheckIn(CheckIn checkIn) {
        if (checkIn == null) {
            return;
        }
        if (checkIns.remove(checkIn)) {
            checkIn.removeTerminal();
        }
    }

    public void addSupportedAirline(String airline) {
        if (airline == null || airline.trim().isEmpty()) {
            throw new IllegalArgumentException("Airline name cannot be empty.");
        }
        supportedAirlines.add(airline.trim());
    }

    public Set<String> getSupportedAirlines() {
        return supportedAirlines;
    }

    public static List<Terminal> getExtent() {
        return extent;
    }

    public void removeFromExtent() {
        List<Gate> gatesToRemove = new ArrayList<>(this.gates);
        for (Gate g : gatesToRemove) {
            removeGate(g);
        }

        List<CheckIn> checkInsToRemove = new ArrayList<>(this.checkIns);
        for (CheckIn c : checkInsToRemove) {
            removeCheckIn(c);
        }

        existingNumbers.remove(this.numericId);
        extent.remove(this);
    }

    @Override
    public String toString() {
        return "UniqueAttribute.Terminal{" +
                "number='" + number + '\'' +
                ", numberOfGates=" + gates.size() +
                ", numberOfCheckIns=" + checkIns.size() +
                ", supportedAirlines=" + supportedAirlines +
                '}';
    }
}