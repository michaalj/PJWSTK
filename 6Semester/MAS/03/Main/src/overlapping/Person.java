package overlapping;

import java.time.LocalDate;
import java.time.Period;
import java.util.HashSet;
import java.util.Set;

public class Person {
    private String firstName;
    private String lastName;
    private LocalDate birthDate;

    private Passenger passengerRole;
    private Employee employeeRole;

    private static Set<Person> extent = new HashSet<>();

    public static void removeFromExtent(Person person) {
        if (person != null) {
            extent.remove(person);
        }
    }

    public static Set<Person> getExtent() {
        return extent;
    }

    public Person(String firstName, String lastName, LocalDate birthDate) {
        this.firstName = firstName;
        this.lastName = lastName;
        this.birthDate = birthDate;
        extent.add(this);
    }

    public void addPassengerRole(String document) {
        if (!isPassenger()) {
            this.passengerRole = new Passenger(document, this);
        } else {
            System.err.println("This person is already a passenger.");
        }
    }

    public void addEmployeeRole(String nationalId, LocalDate startDate) {
        if (!isEmployee()) {
            this.employeeRole = new Employee(nationalId, startDate, this);
        } else {
            throw new IllegalStateException("Person is already an employee.");
        }
    }

    public void removePassengerRole() {
        if (this.passengerRole != null) {
            Passenger roleToRemove = this.passengerRole;
            this.passengerRole = null;
            roleToRemove.clearOwnerReference();
        }
    }

    public void removeEmployeeRole() {
        if (this.employeeRole != null) {
            Employee roleToRemove = this.employeeRole;
            this.employeeRole = null;
            roleToRemove.clearOwnerReference();
        }
    }

    public boolean isPassenger() {
        return passengerRole != null;
    }

    public boolean isEmployee() {
        return employeeRole != null;
    }

    public String getNationalId() {
        if (this.employeeRole != null) {
            return this.employeeRole.getNationalId();
        } else {
            return null;
        }
    }

    public String getDocument() {
        if (passengerRole != null) {
            return passengerRole.getDocument();
        } else {
            return null;
        }
    }

    public Passenger getPassengerRole() {
        return passengerRole;
    }

    public Employee getEmployeeRole() {
        return employeeRole;
    }

    public int getAge() {
        return Period.between(birthDate, LocalDate.now()).getYears();
    }

    @Override
    public String toString() {
        return "Person{" +
                "firstName='" + firstName + '\'' +
                ", lastName='" + lastName + '\'' +
                ", birthDate=" + birthDate +
                ", isPassenger=" + isPassenger() +
                ", isEmployee=" + isEmployee() +
                '}';
    }
}
