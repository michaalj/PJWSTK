package Ordered;

import java.util.ArrayList;
import java.util.List;
import java.util.Objects;

public class Artist {

    private static List<Artist> extent = new ArrayList<>();

    private String firstName;
    private String lastName;
    private List<Exhibition> exhibitions = new ArrayList<>();

    public Artist(String firstName, String lastName) {
        if (firstName == null || firstName.trim().isEmpty() || lastName == null || lastName.trim().isEmpty()) {
            throw new IllegalArgumentException("Ordered.Artist's first name and last name cannot be empty.");
        }
        this.firstName = firstName;
        this.lastName = lastName;
        extent.add(this);
    }

    public String getFirstName() {
        return firstName;
    }

    public String getLastName() {
        return lastName;
    }

    public List<Exhibition> getExhibitions() {
        return exhibitions;
    }

    public void addExhibition(Exhibition exhibition) {
        if (exhibition == null) {
            throw new IllegalArgumentException("Ordered.Exhibition cannot be null.");
        }

        if (exhibition.getArtist() != null && exhibition.getArtist() != this) {
            throw new IllegalArgumentException("Ordered.Exhibition '" + exhibition.getName()
                    + "' is already assigned to another artist: "
                    + exhibition.getArtist().getFirstName() + " " + exhibition.getArtist().getLastName());
        }

        if (!exhibitions.contains(exhibition)) {
            exhibitions.add(exhibition);
            exhibition.setArtist(this);
        }
    }

    public void removeExhibition(Exhibition exhibition) {
        if (exhibition == null) {
            throw new IllegalArgumentException("Ordered.Exhibition cannot be null.");
        }

        if (exhibitions.remove(exhibition)) {
            exhibition.removeArtist();
        }
    }

    public static List<Artist> getExtent() {
        return extent;
    }

    public void delete() {
        List<Exhibition> exhibitionsToRemove = new ArrayList<>(this.exhibitions);
        for (Exhibition ex : exhibitionsToRemove) {
            this.removeExhibition(ex);
        }
        extent.remove(this);
    }

    public void showExhibitions() {
        System.out.println("Exhibitions of artist " + firstName + " " + lastName + " (order of addition):");
        if (exhibitions.isEmpty()) {
            System.out.println("  (no exhibitions)");
        } else {
            for (int i = 0; i < exhibitions.size(); i++) {
                System.out.println("  " + (i + 1) + ". " + exhibitions.get(i).getName() + " (" + exhibitions.get(i).getYear() + ")");
            }
        }
    }

    @Override
    public String toString() {
        return "Ordered.Artist{" +
                "firstName='" + firstName + '\'' +
                ", lastName='" + lastName + '\'' +
                ", numberOfExhibitions=" + exhibitions.size() +
                '}';
    }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (o == null || getClass() != o.getClass()) return false;
        Artist artist = (Artist) o;
        return Objects.equals(firstName, artist.firstName) && Objects.equals(lastName, artist.lastName);
    }

    @Override
    public int hashCode() {
        return Objects.hash(firstName, lastName);
    }
}