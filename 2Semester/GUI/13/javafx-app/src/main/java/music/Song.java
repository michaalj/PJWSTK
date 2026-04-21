package music;

import javafx.beans.property.SimpleStringProperty;
import javafx.beans.property.StringProperty;

public class Song {

    private final StringProperty title;
    private final StringProperty artist;
    private final StringProperty album;
    private final StringProperty category;

    public Song(String title, String artist, String album, String category) {
        this.title    = new SimpleStringProperty(title);
        this.artist   = new SimpleStringProperty(artist);
        this.album    = new SimpleStringProperty(album);
        this.category = new SimpleStringProperty(category);
    }

    public String getTitle()    { return title.get(); }
    public StringProperty titleProperty() { return title; }

    public String getArtist()   { return artist.get(); }
    public StringProperty artistProperty() { return artist; }

    public String getAlbum()    { return album.get(); }
    public StringProperty albumProperty() { return album; }

    public String getCategory() { return category.get(); }
    public StringProperty categoryProperty() { return category; }
}
