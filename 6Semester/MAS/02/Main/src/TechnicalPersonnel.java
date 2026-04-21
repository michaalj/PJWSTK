import java.util.ArrayList;
import java.util.List;

public class TechnicalPersonnel {
    private static List<TechnicalPersonnel> extent = new ArrayList<>();

    private int id;
    private List<Service> services = new ArrayList<>();

    public TechnicalPersonnel(int id) {
        this.id = id;
        extent.add(this);
    }

    public int getId() {
        return id;
    }

    public List<Service> getServices() {
        return services;
    }


    public void addService(Service service) {
        if (!services.contains(service)) {
            services.add(service);
        }
    }

    public void removeService(Service service) {
        services.remove(service);
    }

    public void delete() {
        for (Service s : new ArrayList<>(services)) {
            s.delete();
        }
        services.clear();
        TechnicalPersonnel.getExtent().remove(this);
    }

    public static List<TechnicalPersonnel> getExtent() {
        return extent;
    }

    @Override
    public String toString() {
        return "TechnicalPersonnel{" +
                "id=" + id +
                ", number of services=" + services.size() +
                '}';
    }
}
