package music;

import javafx.application.Application;
import javafx.fxml.FXMLLoader;
import javafx.scene.Scene;
import javafx.stage.Stage;

public class MusicApp extends Application {

    @Override
    public void start(Stage primaryStage) throws Exception {
        FXMLLoader loader = new FXMLLoader(getClass().getResource("/music/music.fxml"));
        primaryStage.setScene(new Scene(loader.load()));
        primaryStage.setTitle("Task II: Music Player");
        primaryStage.show();
    }

    public static void main(String[] args) {
        launch(args);
    }
}
