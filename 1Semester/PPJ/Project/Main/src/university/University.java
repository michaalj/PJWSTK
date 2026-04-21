package university;

public class University {
    private String name;
    private int totalStudents;
    private Room[] rooms;
    
    // Extra: Added field
    private String address;

    public University(String name) {
        this.name = name;
        this.totalStudents = 0;
        this.rooms = new Room[0];
        this.address = "Unknown Address";
    }

    // Static method to add a room to the university
    public static void addRoom(University uni, Room room) {
        Room[] newRooms = new Room[uni.rooms.length + 1];
        for (int i = 0; i < uni.rooms.length; i++) {
            newRooms[i] = uni.rooms[i];
        }
        newRooms[newRooms.length - 1] = room;
        uni.rooms = newRooms;
    }

    // Non-static method to add a student to the first available room
    public void addStudent(Student student) {
        boolean placed = false;
        for (Room room : rooms) {
            if (room.addStudent(student)) {
                totalStudents++;
                placed = true;
                System.out.println("Success: " + student.getFirstName() + " was added to Room " + room.getNumber());
                break;
            }
        }
        if (!placed) {
            System.err.println("Error: No available seats in any room for " + student.getFirstName() + "!");
        }
    }

    // Extra: 2 modifying/checking methods
    public String getAddress() { return address; }
    public void setAddress(String address) { this.address = address; }

    public void showUniversityInfo() {
        System.out.println("\n--- University: " + name + " ---");
        System.out.println("Address: " + address);
        System.out.println("Total Enrolled Students: " + totalStudents);
        System.out.println("Total Rooms: " + rooms.length);
        for (Room r : rooms) {
            r.showRoomInfo();
        }
        System.out.println("--------------------------\n");
    }
}