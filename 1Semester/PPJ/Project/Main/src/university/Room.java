package university;

public class Room {

    private int number;
    private int capacity;
    private Student[] students;
    private int currentStudentCount;
    
    // Extra: Added field
    private boolean hasProjector;

    public Room(int number, int capacity) {
        this.number = number;
        this.capacity = capacity;
        this.students = new Student[capacity];
        this.currentStudentCount = 0;
        this.hasProjector = false;
    }

    // Attempts to add a student to this room. Returns true if successful.
    public boolean addStudent(Student student) {
        if (currentStudentCount < capacity) {
            students[currentStudentCount] = student;
            currentStudentCount++;
            return true;
        }
        // Room is full
        return false; 
    }

    public int getNumber() { return number; }
    public int getCapacity() { return capacity; }
    public int getCurrentStudentCount() { return currentStudentCount; }

    // Extra: 2 modifying/checking methods
    public boolean hasProjector() { return hasProjector; }
    public void setProjector(boolean state) { this.hasProjector = state; }

    public void showRoomInfo() {
        System.out.println("Room " + number + " | Capacity: " + currentStudentCount + "/" + capacity + " | Projector: " + hasProjector);
    }
}