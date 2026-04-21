package overlapping;

import java.time.LocalDate;

public class Employee {

    private String nationalId;
    private LocalDate startDate;
    private LocalDate endDate = null;
    private Person owner;

    public Employee(String nationalId, LocalDate startDate, Person owner) {
        this.nationalId = nationalId;
        this.startDate = startDate;
        this.owner = owner;
    }

    public Employee(String nationalId, LocalDate startDate, LocalDate endDate, Person owner) {
        this.nationalId = nationalId;
        this.startDate = startDate;
        this.endDate = endDate;
        this.owner = owner;
    }

    public String getNationalId() {
        return nationalId;
    }

    void clearOwnerReference() {
        this.owner = null;
    }
}
