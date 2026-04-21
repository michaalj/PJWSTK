package overlapping;

public class Passenger {
    private String document;
    private Person owner;

    public Passenger(String document, Person owner) {
        this.document = document;
        this.owner = owner;
    }

    public String getDocument() {
        return document;
    }

    public Person getOwner() {
        return owner;
    }

    void clearOwnerReference() {
        this.owner = null;
    }
}
