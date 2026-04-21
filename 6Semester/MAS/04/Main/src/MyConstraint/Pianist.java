package MyConstraint;

import java.util.*;

public class Pianist {

    private static List<Pianist> extent = new ArrayList<>();

    private String firstName;
    private String lastName;
    private double hoursSleptLastNight = 0;

    private Set<Concert> concerts = new HashSet<>();

    public Pianist(String firstName, String lastName) {
        if (firstName == null || firstName.trim().isEmpty() || lastName == null || lastName.trim().isEmpty()) {
            throw new IllegalArgumentException("MyConstraint.Pianist's first name and last name cannot be empty.");
        }
        this.firstName = firstName;
        this.lastName = lastName;
        extent.add(this);
    }

    public String getFirstName() { return firstName; }
    public String getLastName() { return lastName; }
    public double getHoursSleptLastNight() { return hoursSleptLastNight; }
    public Set<Concert> getConcerts() {
        return concerts;
    }

    public void setHoursSleptLastNight(double hours) {
        if (hours < 0) {
            throw new IllegalArgumentException("Number of sleep hours cannot be negative.");
        }
        this.hoursSleptLastNight = hours;
        System.out.println("   INFO: " + firstName + " " + lastName + " has now slept " + hours + " hours.");
    }

    public void playConcert(Concert concert) throws NotEnoughSleepException {
        if (concert == null) {
            throw new IllegalArgumentException("MyConstraint.Concert cannot be null.");
        }

        if (this.hoursSleptLastNight < 8.0) {
            throw new NotEnoughSleepException("MyConstraint.Pianist " + firstName + " " + lastName
                    + " only slept " + hoursSleptLastNight + " hours and cannot play the concert at '"
                    + concert.getVenue() + "'. Minimum 8 hours sleep required.");
        }

        if (concerts.add(concert)) {
            concert.addPianist(this);
        }
    }

    public void cancelConcert(Concert concert) {
        if (concert == null) {
            throw new IllegalArgumentException("MyConstraint.Concert cannot be null.");
        }
        if (concerts.remove(concert)) {
            concert.removePianist(this);
        }
    }

    public static List<Pianist> getExtent() {
        return extent;
    }

    public void delete() {
        Set<Concert> concertsCopy = new HashSet<>(concerts);
        for (Concert c : concertsCopy) {
            this.cancelConcert(c);
        }
        extent.remove(this);
    }

    @Override
    public String toString() {
        return "MyConstraint.Pianist{" + "firstName='" + firstName + '\'' + ", lastName='" + lastName + '\'' + ", sleep=" + hoursSleptLastNight + '}';
    }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (o == null || getClass() != o.getClass()) return false;
        Pianist pianist = (Pianist) o;
        return Objects.equals(firstName, pianist.firstName) && Objects.equals(lastName, pianist.lastName);
    }

    @Override
    public int hashCode() {
        return Objects.hash(firstName, lastName);
    }
}