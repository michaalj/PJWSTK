public class Subject {
    private String name;
    private Person teacher;
    private Student[] students;
    private int studentCount;

    public Subject(String name) {
        this.name = name;
        this.students = new Student[15]; 
        this.studentCount = 0;
    }

    public void setTeacher(Person teacher) {
        this.teacher = teacher;
    }

    public void addStudent(Student student) throws TooManyStudentsException {
        if (studentCount >= students.length) {
            throw new TooManyStudentsException("Cannot add more students. Subject capacity exceeded!");
        }
        students[studentCount++] = student;
    }

    @Override
    public String toString() {
        StringBuilder sb = new StringBuilder();
        sb.append(name).append(", teacher: ");
        
        if (teacher != null) {
            sb.append(teacher.getName());
        } else {
            sb.append("None");
        }
        
        sb.append(", students: ");
        
        for (int i = 0; i < studentCount; i++) {
            sb.append(students[i].getName());
            if (i < studentCount - 1) {
                sb.append(", ");
            }
        }
        
        return sb.toString();
    }
}