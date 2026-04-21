package mas05.model;

import jakarta.persistence.*;
import java.time.LocalDate;
import java.util.HashSet;
import java.util.Set;

@Entity
@Table(name = "students")
public class Student extends Person {

    @Column(nullable = false, unique = true)
    private String studentId;

    @Column(nullable = false)
    private LocalDate enrollmentDate;

    @OneToMany(mappedBy = "student", cascade = CascadeType.ALL, orphanRemoval = true)
    private Set<Enrollment> enrollments = new HashSet<>();

    public Student() {}

    public Student(String firstName, String lastName, String email,
                   String studentId, LocalDate enrollmentDate) {
        super(firstName, lastName, email);
        this.studentId = studentId;
        this.enrollmentDate = enrollmentDate;
    }

    public String getStudentId() { return studentId; }
    public LocalDate getEnrollmentDate() { return enrollmentDate; }
    public Set<Enrollment> getEnrollments() { return enrollments; }

    public void setStudentId(String studentId) { this.studentId = studentId; }
    public void setEnrollmentDate(LocalDate enrollmentDate) { this.enrollmentDate = enrollmentDate; }
}
