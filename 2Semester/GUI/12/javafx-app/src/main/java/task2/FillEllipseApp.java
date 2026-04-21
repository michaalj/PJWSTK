package task2;

import javafx.animation.FillTransition;
import javafx.application.Application;
import javafx.scene.Scene;
import javafx.scene.layout.StackPane;
import javafx.scene.paint.Color;
import javafx.scene.shape.Ellipse;
import javafx.stage.Stage;
import javafx.util.Duration;

public class FillEllipseApp extends Application {

    @Override
    public void start(Stage primaryStage) {
        Ellipse ellipse = new Ellipse(150, 80);
        ellipse.setFill(Color.BLUE);

        FillTransition fill = new FillTransition(Duration.seconds(2), ellipse, Color.BLUE, Color.RED);
        fill.setCycleCount(FillTransition.INDEFINITE);
        fill.setAutoReverse(true);
        fill.play();

        StackPane root = new StackPane(ellipse);
        primaryStage.setScene(new Scene(root, 400, 300));
        primaryStage.setTitle("Task 2: Fill Ellipse");
        primaryStage.show();
    }

    public static void main(String[] args) {
        launch(args);
    }
}
