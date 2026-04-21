package mas05;

import mas05.model.*;
import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.hibernate.cfg.Configuration;

import java.time.LocalDate;
import java.util.List;

public class Main {

    public static void main(String[] args) {
        SessionFactory sessionFactory = new Configuration()
                .configure("hibernate.cfg.xml")
                .buildSessionFactory();

        try (Session session = sessionFactory.openSession()) {

            session.beginTransaction();
            seedData(session);
            session.getTransaction().commit();

            System.out.println("\n========== QUERY RESULTS ==========\n");

            session.beginTransaction();

            List<Student> students = session.createQuery("FROM Student", Student.class).list();
            System.out.println("--- All Students ---");
            for (Student s : students) {
                System.out.println(s);
                for (Enrollment e : s.getEnrollments()) {
                    System.out.println("  Enrolled in: " + e.getCourse().getName() + " | Grade: " + (e.getGrade() != null ? e.getGrade() : "N/A"));
                }
            }

            List<Professor> professors = session.createQuery("FROM Professor", Professor.class).list();
            System.out.println("\n--- All Professors ---");
            for (Professor p : professors) {
                System.out.println(p.getTitle() + " " + p);
                p.getCourses().forEach(c -> System.out.println("  Teaches: " + c.getName()));
            }

            List<Course> courses = session.createQuery("FROM Course", Course.class).list();
            System.out.println("\n--- All Courses ---");
            courses.forEach(System.out::println);

            List<Enrollment> enrollments = session.createQuery("FROM Enrollment", Enrollment.class).list();
            System.out.println("\n--- All Enrollments ---");
            enrollments.forEach(System.out::println);

            session.getTransaction().commit();

        } finally {
            sessionFactory.close();
        }
    }

    private static void seedData(Session session) {
        // Professors
        Professor drSmith = new Professor("John", "Smith", "j.smith@university.edu", "Dr.", "Computer Science");
        Professor profJones = new Professor("Emily", "Jones", "e.jones@university.edu", "Prof.", "Mathematics");
        session.persist(drSmith);
        session.persist(profJones);

        // Courses
        Course oop = new Course("CS101", "Object-Oriented Programming", 5);
        Course db = new Course("CS202", "Database Systems", 4);
        Course calculus = new Course("MATH101", "Calculus I", 5);

        oop.addProfessor(drSmith);
        db.addProfessor(drSmith);
        calculus.addProfessor(profJones);

        session.persist(oop);
        session.persist(db);
        session.persist(calculus);

        // Students
        Student alice = new Student("Alice", "Brown", "alice@student.edu", "S001", LocalDate.of(2022, 10, 1));
        Student bob = new Student("Bob", "Davis", "bob@student.edu", "S002", LocalDate.of(2023, 2, 15));
        Student carol = new Student("Carol", "Wilson", "carol@student.edu", "S003", LocalDate.of(2021, 10, 1));
        session.persist(alice);
        session.persist(bob);
        session.persist(carol);

        // Enrollments
        Enrollment e1 = new Enrollment(alice, oop, LocalDate.of(2022, 10, 5));
        e1.setGrade(5.0);
        Enrollment e2 = new Enrollment(alice, calculus, LocalDate.of(2022, 10, 5));
        e2.setGrade(4.5);
        Enrollment e3 = new Enrollment(bob, oop, LocalDate.of(2023, 2, 20));
        Enrollment e4 = new Enrollment(bob, db, LocalDate.of(2023, 2, 20));
        e4.setGrade(4.0);
        Enrollment e5 = new Enrollment(carol, db, LocalDate.of(2021, 10, 5));
        e5.setGrade(5.0);
        Enrollment e6 = new Enrollment(carol, calculus, LocalDate.of(2021, 10, 5));
        e6.setGrade(3.5);

        session.persist(e1);
        session.persist(e2);
        session.persist(e3);
        session.persist(e4);
        session.persist(e5);
        session.persist(e6);

        System.out.println("Seed data inserted successfully.");
    }
}
