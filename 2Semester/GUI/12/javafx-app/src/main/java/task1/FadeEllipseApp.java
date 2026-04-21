package task1;

import javafx.animation.FadeTransition;
import javafx.application.Application;
import javafx.scene.Scene;
import javafx.scene.layout.StackPane;
import javafx.scene.paint.Color;
import javafx.scene.shape.Ellipse;
import javafx.stage.Stage;
import javafx.util.Duration;

public class FadeEllipseApp extends Application {

    @Override
    public void start(Stage primaryStage) {
        Ellipse ellipse = new Ellipse(150, 80);
        ellipse.setFill(Color.CORNFLOWERBLUE);

        FadeTransition fade = new FadeTransition(Duration.seconds(2), ellipse);
        fade.setFromValue(1.0);
        fade.setToValue(0.1);
        fade.setCycleCount(FadeTransition.INDEFINITE);
        fade.setAutoReverse(true);
        fade.play();

        StackPane root = new StackPane(ellipse);
        primaryStage.setScene(new Scene(root, 400, 300));
        primaryStage.setTitle("Task 1: Fade Ellipse");
        primaryStage.show();
    }

    public static void main(String[] args) {
        launch(args);
    }
}
