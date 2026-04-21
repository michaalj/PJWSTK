package geometry;

public class Square implements Figure, Comparable<Square> {
    private int length;
    private int number;
    private static int counter = 1;

    public Square(int length) throws TooBigSquareException {
        if (length > MAX) {
            throw new TooBigSquareException("Maximum length is " + MAX);
        }
        this.length = length;
        this.number = counter++;
    }

    @Override
    public int getArea() {
        return length * length;
    }

    @Override
    public int getPerimeter() {
        return 4 * length;
    }

    @Override
    public String toString() {
        return "(" + number + "): " + getArea();
    }

    @Override
    public int compareTo(Square other) {
        return Integer.compare(this.getArea(), other.getArea());
    }
}