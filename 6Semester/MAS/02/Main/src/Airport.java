import java.util.*;

public class Airport {
    private static List<Airport> extent = new ArrayList<>();

    private String id;
    private String location;
    private Set<Plane> planes = new HashSet<>();


    public Airport(String id, String location) {
        this.id = id;
        this.location = location;
        extent.add(this);
    }

    public void addPlane(Plane plane) {
        if (!planes.contains(plane)) {
            planes.add(plane);
            plane.addAirport(this);
        }
    }

    public void removePlane(Plane plane) {
        if (planes.contains(plane)) {
            planes.remove(plane);
            plane.removeAirport(this);
        }
    }

    public String getId() {
        return id;
    }

    public void delete() {
        for (Plane p : new HashSet<>(planes)) {
            removePlane(p);
        }
        Airport.getExtent().remove(this);
    }


    public static List<Airport> getExtent() {
        return extent;
    }

    public Set<Plane> getPlanes() {
        return planes;
    }

    @Override
    public String toString() {
        StringBuilder sb = new StringBuilder();
        sb.append("Airport{")
                .append("id='").append(id).append('\'')
                .append(", location='").append(location).append('\'');

        if (!planes.isEmpty()) {
            sb.append(", planes=[");
            for (Plane plane : planes) {
                sb.append(plane.getId()).append(", ");
            }
            sb.setLength(sb.length() - 2);
            sb.append("]");
        } else {
            sb.append(", planes=[]");
        }

        sb.append("}");
        return sb.toString();
    }
}
