package task5;

import javafx.animation.RotateTransition;
import javafx.application.Application;
import javafx.scene.Scene;
import javafx.scene.layout.StackPane;
import javafx.scene.paint.Color;
import javafx.scene.shape.Rectangle;
import javafx.stage.Stage;
import javafx.util.Duration;

public class RotateRectApp extends Application {

    @Override
    public void start(Stage primaryStage) {
        Rectangle rect = new Rectangle(120, 120, Color.MEDIUMPURPLE);

        RotateTransition rotate = new RotateTransition(Duration.seconds(2), rect);
        rotate.setFromAngle(0);
        rotate.setToAngle(360);
        rotate.setCycleCount(RotateTransition.INDEFINITE);
        rotate.play();

        StackPane root = new StackPane(rect);
        primaryStage.setScene(new Scene(root, 400, 400));
        primaryStage.setTitle("Task 5: Rotate Rectangle");
        primaryStage.show();
    }

    public static void main(String[] args) {
        launch(args);
    }
}
