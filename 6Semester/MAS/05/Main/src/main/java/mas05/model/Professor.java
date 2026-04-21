package mas05.model;

import jakarta.persistence.*;
import java.util.HashSet;
import java.util.Set;

@Entity
@Table(name = "professors")
public class Professor extends Person {

    @Column(nullable = false)
    private String title;

    @Column(nullable = false)
    private String department;

    @ManyToMany(mappedBy = "professors")
    private Set<Course> courses = new HashSet<>();

    public Professor() {}

    public Professor(String firstName, String lastName, String email,
                     String title, String department) {
        super(firstName, lastName, email);
        this.title = title;
        this.department = department;
    }

    public String getTitle() { return title; }
    public String getDepartment() { return department; }
    public Set<Course> getCourses() { return courses; }

    public void setTitle(String title) { this.title = title; }
    public void setDepartment(String department) { this.department = department; }
}
