package Ordered;

import java.util.ArrayList;
import java.util.List;
import java.util.Objects;

public class Exhibition {

    private static List<Exhibition> extent = new ArrayList<>();

    private String name;
    private int year;
    private Artist artist;

    public Exhibition(String name, int year) {
        if (name == null || name.trim().isEmpty()) {
            throw new IllegalArgumentException("Ordered.Exhibition name cannot be empty.");
        }
        if (year <= 0) {
            throw new IllegalArgumentException("Ordered.Exhibition year must be positive.");
        }
        this.name = name;
        this.year = year;
        extent.add(this);
    }

    public String getName() {
        return name;
    }

    public int getYear() {
        return year;
    }

    public Artist getArtist() {
        return artist;
    }

    void setArtist(Artist newArtist) {
        if (this.artist != null && this.artist != newArtist) {
            throw new IllegalStateException("Consistency Error: Ordered.Exhibition '" + this.name
                    + "' is already assigned to artist: " + this.artist.getFirstName() + " " + this.artist.getLastName());
        }
        this.artist = newArtist;
    }

    void removeArtist() {
        this.artist = null;
    }

    public static List<Exhibition> getExtent() {
        return extent;
    }

    public void delete() {
        if (this.artist != null) {
            this.artist.removeExhibition(this);
        }
        extent.remove(this);
    }

    @Override
    public String toString() {
        String artistInfo = (artist != null) ? ", Ordered.Artist: " + artist.getFirstName() + " " + artist.getLastName() : ", Ordered.Artist: none";
        return "Ordered.Exhibition{" +
                "name='" + name + '\'' +
                ", year=" + year +
                artistInfo +
                '}';
    }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (o == null || getClass() != o.getClass()) return false;
        Exhibition exhibition = (Exhibition) o;
        return year == exhibition.year && Objects.equals(name, exhibition.name);
    }

    @Override
    public int hashCode() {
        return Objects.hash(name, year);
    }
}