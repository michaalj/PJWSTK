import java.util.*;

public class Pilot {
    private static Set<Pilot> extent = new HashSet<>();

    private int id;
    private Map<String, Plane> planesByCertificate = new HashMap<>();

    public Pilot(int id) {
        this.id = id;
        extent.add(this);
    }

    public void addCertificate(String certificate, Plane plane) {
        if (!planesByCertificate.containsKey(certificate)) {
            planesByCertificate.put(certificate, plane);
            plane.addPilot(this);
        }
    }


    public Plane getPlaneForCertificate(String certificate) {
        return planesByCertificate.get(certificate);
    }

    public void removePlane(Plane plane) {
        planesByCertificate.entrySet().removeIf(entry -> entry.getValue().equals(plane));
        plane.removePilot(this);
    }

    public void delete() {
        List<Plane> toRemove = new ArrayList<>(planesByCertificate.values());
        for (Plane plane : toRemove) {
            plane.removePilot(this);
        }
        planesByCertificate.clear();
        extent.remove(this);
    }


    public int getId() {
        return id;
    }

    public static Set<Pilot> getExtent() {
        return extent;
    }

    @Override
    public String toString() {
        StringBuilder sb = new StringBuilder("Pilot ID: " + id + "\nCertificates:\n");
        for (String cert : planesByCertificate.keySet()) {
            sb.append("  ").append(cert).append("\n");
        }
        return sb.toString();
    }

}
