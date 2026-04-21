package task2;

import javafx.application.Application;
import javafx.scene.Scene;
import javafx.scene.control.TextArea;
import javafx.scene.layout.BorderPane;
import javafx.stage.Stage;

public class TextEditorApp extends Application {

    @Override
    public void start(Stage primaryStage) {
        TextArea textArea = new TextArea("Wpisz swój tekst tutaj...\nJavaFX jest super!");

        // Ustawianie stylów za pomocą JavaFX CSS
        textArea.setStyle(
            "-fx-control-inner-background: #282C34; " + 
            "-fx-text-fill: #98C379; " +                
            "-fx-font-family: 'Courier New'; " +        
            "-fx-font-size: 16px; " +                   
            "-fx-font-weight: bold; " +                 
            "-fx-font-style: italic;"                   
        );

        BorderPane root = new BorderPane();
        root.setCenter(textArea);

        Scene scene = new Scene(root, 500, 400);

        primaryStage.setTitle("Task 2: JavaFX Text Editor");
        primaryStage.setScene(scene);
        primaryStage.show();
    }

    public static void main(String[] args) {
        launch(args);
    }
}