package MyConstraint;

import java.time.LocalDate;
import java.util.*;

public class Concert {

    private static List<Concert> extent = new ArrayList<>();

    private String venue;
    private LocalDate date;
    private Set<Pianist> pianists = new HashSet<>();

    public Concert(String venue, LocalDate date) {
        if (venue == null || venue.trim().isEmpty() || date == null) {
            throw new IllegalArgumentException("MyConstraint.Concert venue and date cannot be empty.");
        }
        this.venue = venue;
        this.date = date;
        extent.add(this);
    }

    public String getVenue() { return venue; }
    public LocalDate getDate() { return date; }
    public Set<Pianist> getPianists() {
        return pianists;
    }

    public void addPianist(Pianist pianist) {
        if (pianist == null) {
            throw new IllegalArgumentException("MyConstraint.Pianist cannot be null.");
        }
        if (pianists.add(pianist)) {
            try {
                pianist.playConcert(this);
            } catch (NotEnoughSleepException e) {
                System.err.println("Consistency Error: Attempted to add pianist " + pianist.getLastName()
                        + " to concert '" + venue + "' from the concert's side, even though they do not meet the sleep requirement.");
                pianists.remove(pianist);
            } catch (Exception ex) {
                System.err.println("Consistency Error: An unexpected error occurred while linking pianist " + pianist.getLastName()
                        + " back from concert '" + venue + "': " + ex.getMessage());
                pianists.remove(pianist);
            }
        }
    }

    public void removePianist(Pianist pianist) {
        if (pianist == null) {
            throw new IllegalArgumentException("MyConstraint.Pianist cannot be null.");
        }
        if (pianists.remove(pianist)) {
            pianist.cancelConcert(this);
        }
    }

    public static List<Concert> getExtent() {
        return extent;
    }

    public void delete() {
        Set<Pianist> pianistsCopy = new HashSet<>(pianists);
        for(Pianist p : pianistsCopy) {
            this.removePianist(p);
        }
        extent.remove(this);
    }

    @Override
    public String toString() {
        return "MyConstraint.Concert{" + "venue='" + venue + '\'' + ", date=" + date + '}';
    }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (o == null || getClass() != o.getClass()) return false;
        Concert concert = (Concert) o;
        return Objects.equals(venue, concert.venue) && Objects.equals(date, concert.date);
    }

    @Override
    public int hashCode() {
        return Objects.hash(venue, date);
    }
}