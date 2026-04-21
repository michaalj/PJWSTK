package university;

public class Student {
    private static int idCounter = 1;
    
    private int id;
    private String firstName;
    private String lastName;
    
    // Extra: Added field
    private double gpa; 

    public Student(String firstName, String lastName) {
        this.id = idCounter++;
        this.firstName = firstName;
        this.lastName = lastName;
        this.gpa = 0.0;
    }

    public int getId() { return id; }
    public String getFirstName() { return firstName; }
    public String getLastName() { return lastName; }

    // Extra: 2 modifying/checking methods
    public double getGpa() { return gpa; }
    
    public void setGpa(double gpa) { 
        if (gpa >= 2.0 && gpa <= 5.0) {
            this.gpa = gpa; 
        }
    }

    public void show() {
        System.out.println("Student ID: " + id + " | " + firstName + " " + lastName + " | GPA: " + gpa);
    }
}