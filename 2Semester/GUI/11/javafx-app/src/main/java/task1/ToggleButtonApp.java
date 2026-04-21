package task1;

import javafx.application.Application;
import javafx.scene.Scene;
import javafx.scene.control.Button;
import javafx.scene.layout.StackPane;
import javafx.stage.Stage;

public class ToggleButtonApp extends Application {

    @Override
    public void start(Stage primaryStage) {
        Button btn = new Button("Hello world!");

        // Akcja po kliknięciu
        btn.setOnAction(e -> {
            if (btn.getText().equals("Hello world!")) {
                btn.setText("Hi");
            } else {
                btn.setText("Hello world!");
            }
        });

        StackPane root = new StackPane();
        root.getChildren().add(btn);

        Scene scene = new Scene(root, 300, 200);

        primaryStage.setTitle("Task 1: Toggle Button");
        primaryStage.setScene(scene);
        primaryStage.show();
    }

    public static void main(String[] args) {
        launch(args);
    }
}