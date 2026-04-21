public abstract class Singer {
    
    private static int counter = 1;
    
    private int id;
    private String name;

    public Singer(String name) {
        this.name = name;
        this.id = counter++;
    }

    public abstract String sing();

    @Override
    public String toString() {
        return "(" + id + ") " + name + ": " + sing();
    }

    public static Singer loudest(Singer[] singers) {
        Singer loudestSinger = null;
        int maxUppercaseCount = -1;

        for (Singer s : singers) {
            String lyrics = s.sing();
            int currentUppercaseCount = 0;

            for (char c : lyrics.toCharArray()) {
                if (Character.isUpperCase(c)) {
                    currentUppercaseCount++;
                }
            }

            if (currentUppercaseCount > maxUppercaseCount) {
                maxUppercaseCount = currentUppercaseCount;
                loudestSinger = s;
            }
        }

        return loudestSinger;
    }
}