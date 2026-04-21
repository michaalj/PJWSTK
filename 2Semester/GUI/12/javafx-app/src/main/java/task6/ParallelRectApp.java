package task6;

import javafx.animation.ParallelTransition;
import javafx.animation.RotateTransition;
import javafx.animation.ScaleTransition;
import javafx.animation.TranslateTransition;
import javafx.application.Application;
import javafx.scene.Scene;
import javafx.scene.layout.Pane;
import javafx.scene.paint.Color;
import javafx.scene.shape.Rectangle;
import javafx.stage.Stage;
import javafx.util.Duration;

public class ParallelRectApp extends Application {

    private static final int SCENE_SIZE = 400;
    private static final int RECT_SIZE = 80;

    @Override
    public void start(Stage primaryStage) {
        Rectangle rect = new Rectangle(0, 0, RECT_SIZE, RECT_SIZE);
        rect.setFill(Color.DARKORANGE);

        ScaleTransition scale = new ScaleTransition(Duration.seconds(2), rect);
        scale.setFromX(1.0);
        scale.setFromY(1.0);
        scale.setToX(1.8);
        scale.setToY(1.8);
        scale.setAutoReverse(true);

        TranslateTransition translate = new TranslateTransition(Duration.seconds(3), rect);
        translate.setFromX(0);
        translate.setFromY(0);
        translate.setToX(SCENE_SIZE - RECT_SIZE);
        translate.setToY(SCENE_SIZE - RECT_SIZE);
        translate.setAutoReverse(true);

        RotateTransition rotate = new RotateTransition(Duration.seconds(2), rect);
        rotate.setFromAngle(0);
        rotate.setToAngle(360);

        ParallelTransition parallel = new ParallelTransition(scale, translate, rotate);
        parallel.setCycleCount(ParallelTransition.INDEFINITE);
        parallel.play();

        Pane root = new Pane(rect);
        primaryStage.setScene(new Scene(root, SCENE_SIZE, SCENE_SIZE));
        primaryStage.setTitle("Task 6: Parallel Transitions");
        primaryStage.show();
    }

    public static void main(String[] args) {
        launch(args);
    }
}
