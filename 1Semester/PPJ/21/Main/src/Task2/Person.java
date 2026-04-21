public class Person {
    
    private String name;
    private int birthYear;
    
    public static int referenceYear = 2026;

    public Person(String name, int birthYear) {
        this.name = name;
        this.birthYear = birthYear;
    }

    public Person(String name) {
        this(name, 1995);
    }

    public String getName() {
        return name;
    }

    public int getAge() {
        return referenceYear - birthYear;
    }

    public static Person getOlder(Person p1, Person p2) {
        return (p1.getAge() > p2.getAge()) ? p1 : p2;
    }

    public static Person getOldest(Person[] arr) {
        Person oldest = arr[0];
        for (int i = 1; i < arr.length; i++) {
            oldest = getOlder(oldest, arr[i]);
        }
        return oldest;
    }

    @Override
    public String toString() {
        return name + " (" + getAge() + " years old)";
    }
}