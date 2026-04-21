package mas05.model;

import jakarta.persistence.*;
import java.time.LocalDate;

@Entity
@Table(name = "enrollments")
public class Enrollment {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(optional = false)
    @JoinColumn(name = "student_id")
    private Student student;

    @ManyToOne(optional = false)
    @JoinColumn(name = "course_id")
    private Course course;

    @Column(nullable = false)
    private LocalDate enrollmentDate;

    private Double grade;

    public Enrollment() {}

    public Enrollment(Student student, Course course, LocalDate enrollmentDate) {
        this.student = student;
        this.course = course;
        this.enrollmentDate = enrollmentDate;
    }

    public Long getId() { return id; }
    public Student getStudent() { return student; }
    public Course getCourse() { return course; }
    public LocalDate getEnrollmentDate() { return enrollmentDate; }
    public Double getGrade() { return grade; }

    public void setGrade(Double grade) { this.grade = grade; }

    @Override
    public String toString() {
        return "Enrollment{id=" + id +
                ", student=" + student.getFirstName() + " " + student.getLastName() +
                ", course=" + course.getName() +
                ", date=" + enrollmentDate +
                ", grade=" + (grade != null ? grade : "N/A") + "}";
    }
}
