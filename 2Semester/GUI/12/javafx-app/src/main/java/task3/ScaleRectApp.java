package task3;

import javafx.animation.ScaleTransition;
import javafx.application.Application;
import javafx.scene.Scene;
import javafx.scene.layout.StackPane;
import javafx.scene.paint.Color;
import javafx.scene.shape.Rectangle;
import javafx.stage.Stage;
import javafx.util.Duration;

public class ScaleRectApp extends Application {

    @Override
    public void start(Stage primaryStage) {
        Rectangle rect = new Rectangle(100, 100, Color.MEDIUMSEAGREEN);

        ScaleTransition scale = new ScaleTransition(Duration.seconds(2), rect);
        scale.setFromX(1.0);
        scale.setFromY(1.0);
        scale.setToX(2.5);
        scale.setToY(2.5);
        scale.setCycleCount(ScaleTransition.INDEFINITE);
        scale.setAutoReverse(true);
        scale.play();

        StackPane root = new StackPane(rect);
        primaryStage.setScene(new Scene(root, 400, 400));
        primaryStage.setTitle("Task 3: Scale Rectangle");
        primaryStage.show();
    }

    public static void main(String[] args) {
        launch(args);
    }
}
