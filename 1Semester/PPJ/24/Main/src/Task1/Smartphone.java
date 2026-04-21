package Task1;

public class Smartphone extends MobilePhone {
    private Person[] contacts;
    private int contactIndex;

    public Smartphone(String communicationInterface, String color) {
        super(communicationInterface, color);
        contacts = new Person[10];
        contactIndex = 0;
    }

    public void addContact(Person person) {
        if (contactIndex > 9) {
            contactIndex = 0;
        }
        contacts[contactIndex++] = person;
    }

    @Override
    public void displayCallHistory() {
        for (String number : getCallHistory()) {
            if (number == null) continue;

            boolean isContact = false;
            for (Person person : contacts) {
                if (person != null && person.getNumber().equals(number)) {
                    System.out.println(person.toString());
                    isContact = true;
                    break;
                }
            }
            if (!isContact) {
                System.out.println(number);
            }
        }
    }

    @Override
    public String toString() {
        return "Smartphone " + getCommunicationInterface() + " " + getColor();
    }
}