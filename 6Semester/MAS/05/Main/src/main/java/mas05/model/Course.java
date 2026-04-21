package mas05.model;

import jakarta.persistence.*;
import java.util.HashSet;
import java.util.Set;

@Entity
@Table(name = "courses")
public class Course {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, unique = true)
    private String courseCode;

    @Column(nullable = false)
    private String name;

    @Column(nullable = false)
    private int credits;

    @OneToMany(mappedBy = "course", cascade = CascadeType.ALL, orphanRemoval = true)
    private Set<Enrollment> enrollments = new HashSet<>();

    @ManyToMany
    @JoinTable(
        name = "course_professors",
        joinColumns = @JoinColumn(name = "course_id"),
        inverseJoinColumns = @JoinColumn(name = "professor_id")
    )
    private Set<Professor> professors = new HashSet<>();

    public Course() {}

    public Course(String courseCode, String name, int credits) {
        this.courseCode = courseCode;
        this.name = name;
        this.credits = credits;
    }

    public Long getId() { return id; }
    public String getCourseCode() { return courseCode; }
    public String getName() { return name; }
    public int getCredits() { return credits; }
    public Set<Enrollment> getEnrollments() { return enrollments; }
    public Set<Professor> getProfessors() { return professors; }

    public void addProfessor(Professor professor) {
        professors.add(professor);
        professor.getCourses().add(this);
    }

    @Override
    public String toString() {
        return "Course{id=" + id + ", code='" + courseCode + "', name='" + name + "', credits=" + credits + "}";
    }
}
