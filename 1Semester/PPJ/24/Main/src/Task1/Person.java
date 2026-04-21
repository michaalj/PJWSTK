package Task1;

public class Person {
    private String firstName;
    private String lastName;
    private String number;

    public Person(String firstName, String lastName, String number) {
        this.firstName = firstName;
        this.lastName = lastName;
        this.number = number;
    }

    public String getNumber() {
        return number;
    }

    @Override
    public String toString() {
        return firstName + " " + lastName + " " + number;
    }
}