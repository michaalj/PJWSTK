import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

public class Plane {
    private static Set<Plane> extent = new HashSet<>();

    private int id;
    private String brand;
    private String model;
    private int capacity;

    private Set<Airport> airports = new HashSet<>();
    private List<Service> services = new ArrayList<>();
    private List<Engine> engines = new ArrayList<>();
    private List<Pilot> pilots = new ArrayList<>();

    public Plane(int id, String brand, String model, int capacity) {
        this.id = id;
        this.brand = brand;
        this.model = model;
        this.capacity = capacity;
        extent.add(this);
    }

    public int getId() {
        return id;
    }

    public void addAirport(Airport airport) {
        if (airports.add(airport)) {
            airport.addPlane(this);
        }
    }

    public void removeAirport(Airport airport) {
        if (airports.remove(airport)) {
            airport.removePlane(this);
        }
    }

    public void addService(Service service) {
        if (!services.contains(service)) {
            services.add(service);
        }
    }

    public void removeService(Service service) {
        services.remove(service);
    }

    public void addEngine(Engine e) {
        if (!engines.contains(e)) {
            engines.add(e);
        }
    }

    public void removeEngine(Engine engine) {
        if (this.engines.remove(engine)) {
            Engine.removeEngine(engine);
        }
    }

    public Engine createEngine(String id, String type) throws Exception{
        return Engine.create(this, id, type);
    }

    public List<Engine> getEngines() {
        return engines;
    }

    public void addPilot(Pilot pilot) {
        if (!pilots.contains(pilot)) {
            pilots.add(pilot);
            pilot.addCertificate(model,this);
        }
    }

    public void removePilot(Pilot pilot) {
        if (pilots.remove(pilot)) {
            pilot.removePlane(this);
        }
    }

    public void delete() {
        for (Airport airport : new HashSet<>(airports)) {
            airport.removePlane(this);
        }

        for (Service service : new ArrayList<>(services)) {
            service.delete();
        }

        for (Engine engine : new ArrayList<>(engines)) {
            this.removeEngine(engine);
        }

        for (Pilot pilot : new ArrayList<>(pilots)) {
            pilot.removePlane(this);
        }
        extent.remove(this);
    }

    public static Set<Plane> getExtent() {
        return extent;
    }

    public Set<Airport> getAirports() {
        return airports;
    }

    public List<Service> getServices() {
        return services;
    }

    public List<Pilot> getPilots() {
        return pilots;
    }

    public String getModel() {
        return model;
    }

    @Override
    public String toString() {
        StringBuilder sb = new StringBuilder("Plane{id=" + id + ", brand='" + brand + "', model='" + model + "', capacity=" + capacity);

        sb.append(", engines=[");
        for (Engine e : engines) {
            sb.append("\n  ").append(e);
        }
        sb.append("]");

        sb.append(", pilots=[");
        if (pilots.isEmpty()) {
            sb.append("none");
        } else {
            for (Pilot p : pilots) {
                sb.append(p.getId()).append(", ");
            }
            sb.setLength(sb.length() - 2);
        }
        sb.append("]");

        sb.append("}");
        return sb.toString();
    }

}
