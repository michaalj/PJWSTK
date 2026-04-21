package music;

import javafx.collections.FXCollections;
import javafx.collections.ObservableList;
import javafx.collections.transformation.FilteredList;
import javafx.fxml.FXML;
import javafx.fxml.Initializable;
import javafx.scene.control.*;
import javafx.scene.control.cell.PropertyValueFactory;

import java.net.URL;
import java.util.ResourceBundle;

public class MusicController implements Initializable {

    @FXML private TextField searchField;
    @FXML private Label nowPlayingLabel;
    @FXML private ListView<String> categoryList;
    @FXML private TableView<Song> songTable;
    @FXML private TableColumn<Song, String> titleCol;
    @FXML private TableColumn<Song, String> artistCol;
    @FXML private TableColumn<Song, String> albumCol;
    @FXML private TableColumn<Song, String> categoryCol;
    @FXML private Button playPauseBtn;
    @FXML private Button shuffleBtn;
    @FXML private Button loopBtn;

    private ObservableList<Song> allSongs;
    private FilteredList<Song> filteredSongs;

    private boolean isPlaying  = false;
    private boolean isShuffled = false;
    private boolean isLooping  = false;

    private static final String BTN_ACTIVE   = "-fx-background-color: #e94560; -fx-text-fill: white; -fx-background-radius: 20; -fx-padding: 8;";
    private static final String BTN_INACTIVE = "-fx-background-color: #0f3460; -fx-text-fill: white; -fx-background-radius: 20; -fx-padding: 8;";

    @Override
    public void initialize(URL url, ResourceBundle rb) {
        titleCol.setCellValueFactory(new PropertyValueFactory<>("title"));
        artistCol.setCellValueFactory(new PropertyValueFactory<>("artist"));
        albumCol.setCellValueFactory(new PropertyValueFactory<>("album"));
        categoryCol.setCellValueFactory(new PropertyValueFactory<>("category"));

        allSongs = FXCollections.observableArrayList(
            new Song("Bohemian Rhapsody",  "Queen",          "A Night at the Opera",    "Rock"),
            new Song("Hotel California",   "Eagles",         "Hotel California",         "Rock"),
            new Song("Stairway to Heaven", "Led Zeppelin",   "Led Zeppelin IV",          "Rock"),
            new Song("Blinding Lights",    "The Weeknd",     "After Hours",              "Pop"),
            new Song("Shape of You",       "Ed Sheeran",     "\u00f7 (Divide)",          "Pop"),
            new Song("Bad Guy",            "Billie Eilish",  "When We All Fall Asleep",  "Pop"),
            new Song("Levitating",         "Dua Lipa",       "Future Nostalgia",         "Pop"),
            new Song("So What",            "Miles Davis",    "Kind of Blue",             "Jazz"),
            new Song("Take Five",          "Dave Brubeck",   "Time Out",                 "Jazz"),
            new Song("Autumn Leaves",      "Chet Baker",     "Chet Baker Sings",         "Jazz"),
            new Song("Lose Yourself",      "Eminem",         "8 Mile Soundtrack",        "Hip-Hop"),
            new Song("HUMBLE.",            "Kendrick Lamar", "DAMN.",                    "Hip-Hop"),
            new Song("Strobe",             "deadmau5",       "For Lack of a Better Name","Electronic"),
            new Song("Levels",             "Avicii",         "True",                     "Electronic"),
            new Song("Midnight City",      "M83",            "Hurry Up, We're Dreaming", "Electronic")
        );

        filteredSongs = new FilteredList<>(allSongs, s -> true);
        songTable.setItems(filteredSongs);

        categoryList.setItems(FXCollections.observableArrayList(
            "All", "Pop", "Rock", "Jazz", "Hip-Hop", "Electronic"
        ));
        categoryList.getSelectionModel().select(0);
        categoryList.getSelectionModel().selectedItemProperty()
                .addListener((obs, oldVal, newVal) -> applyFilters());

        songTable.setOnMouseClicked(e -> {
            if (e.getClickCount() == 2) {
                Song selected = songTable.getSelectionModel().getSelectedItem();
                if (selected != null) {
                    nowPlayingLabel.setText(selected.getTitle() + " \u2014 " + selected.getArtist());
                    isPlaying = true;
                    playPauseBtn.setText("\u23f8 Pause");
                    playPauseBtn.setStyle(BTN_ACTIVE);
                }
            }
        });
    }

    @FXML
    private void handleSearch() {
        applyFilters();
    }

    private void applyFilters() {
        String query    = searchField.getText().toLowerCase().trim();
        String category = categoryList.getSelectionModel().getSelectedItem();

        filteredSongs.setPredicate(song -> {
            boolean matchesCategory = "All".equals(category) || song.getCategory().equals(category);
            boolean matchesSearch   = query.isEmpty()
                    || song.getTitle().toLowerCase().contains(query)
                    || song.getArtist().toLowerCase().contains(query)
                    || song.getAlbum().toLowerCase().contains(query);
            return matchesCategory && matchesSearch;
        });
    }

    @FXML
    private void handlePlayPause() {
        isPlaying = !isPlaying;
        if (isPlaying) {
            Song selected = songTable.getSelectionModel().getSelectedItem();
            if (selected != null) {
                nowPlayingLabel.setText(selected.getTitle() + " \u2014 " + selected.getArtist());
            }
            playPauseBtn.setText("\u23f8 Pause");
            playPauseBtn.setStyle(BTN_ACTIVE);
        } else {
            playPauseBtn.setText("\u25b6 Play");
            playPauseBtn.setStyle(BTN_INACTIVE);
        }
    }

    @FXML
    private void handleShuffle() {
        isShuffled = !isShuffled;
        shuffleBtn.setStyle(isShuffled ? BTN_ACTIVE : BTN_INACTIVE);
    }

    @FXML
    private void handleLoop() {
        isLooping = !isLooping;
        loopBtn.setStyle(isLooping ? BTN_ACTIVE : BTN_INACTIVE);
    }
}
