package Task3;

public class Tree {
    public Fruit pickFruit() {
        int r = (int) (Math.random() * 3);
        if (r == 0) return new Apple();
        if (r == 1) return new Orange();
        return new Pear();
    }
}