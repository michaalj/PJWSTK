import java.time.LocalDate;
import java.util.HashSet;
import java.util.Set;

public class Service {
    private static Set<Service> extent = new HashSet<>();

    private String describe;
    private LocalDate from;
    private LocalDate to;

    private TechnicalPersonnel personnel;
    private Plane plane;

    public Service(String describe, LocalDate from, LocalDate to, TechnicalPersonnel personnel, Plane plane) {
        this.describe = describe;
        this.from = from;
        this.to = to;
        this.personnel = personnel;
        this.plane = plane;

        personnel.addService(this);
        plane.addService(this);
        extent.add(this);
    }

    public void delete() {
        if (personnel != null) {
            personnel.removeService(this);
            personnel = null;
        }

        if (plane != null) {
            plane.removeService(this);
            plane = null;
        }
    }

    public Plane getPlane() {
        return plane;
    }

    public TechnicalPersonnel getPersonnel() {
        return personnel;
    }

    @Override
    public String toString() {
        return "Service{" +
                "describe='" + describe + '\'' +
                ", from=" + from +
                ", to=" + to +
                ", personnel ID=" + personnel.getId() +
                ", plane ID=" + plane.getId() +
                '}';
    }

}