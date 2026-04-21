package Task2;

public class Welder extends Person {
    private int experienceYears;

    public Welder(String name, int experienceYears) {
        super(name);
        this.experienceYears = experienceYears;
    }

    @Override
    public String display() {
        return super.display() + ", Experience: " + experienceYears + " years (Welder)";
    }
}