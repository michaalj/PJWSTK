import java.util.HashSet;
import java.util.Set;

public class Engine {

    private static Set<Engine> allEngines = new HashSet<>();

    private final String id;
    private final String type;
    private Plane plane;

    private Engine(Plane plane, String id, String type) throws Exception {
        if (plane == null) {
            throw new Exception("Plane cannot be null");
        }
        this.id = id;
        this.type = type;
        this.plane = plane;
        plane.addEngine(this);
        allEngines.add(this);
    }

    public static Engine create(Plane plane, String id, String type) throws Exception {
        if (id == null || id.isEmpty()) throw new Exception("Invalid ID. Engine identifier is required.");
        return new Engine(plane, id, type);
    }

    public static Set<Engine> getExtent() {
        return allEngines;
    }

    public static Engine getById(String id) {
        for (Engine e : allEngines) {
            if (e.id.equals(id)) {
                return e;
            }
        }
        return null;
    }

    public static void removeEngine(Engine engine) {
        if (engine.plane != null) {
            engine.plane.getEngines().remove(engine);
            engine.plane = null;
        }
        allEngines.remove(engine);
    }

    public String getId() {
        return id;
    }

    public String toString() {
        return "Engine{id='" + id + "', type='" + type + "', planeId=" + plane.getId() + "}";
    }
}
