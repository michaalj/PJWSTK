package task4;

import javafx.animation.TranslateTransition;
import javafx.application.Application;
import javafx.scene.Scene;
import javafx.scene.layout.Pane;
import javafx.scene.paint.Color;
import javafx.scene.shape.Rectangle;
import javafx.stage.Stage;
import javafx.util.Duration;

public class TranslateRectApp extends Application {

    private static final int SCENE_SIZE = 400;
    private static final int RECT_SIZE = 80;

    @Override
    public void start(Stage primaryStage) {
        Rectangle rect = new Rectangle(0, 0, RECT_SIZE, RECT_SIZE);
        rect.setFill(Color.TOMATO);

        TranslateTransition translate = new TranslateTransition(Duration.seconds(3), rect);
        translate.setFromX(0);
        translate.setFromY(0);
        translate.setToX(SCENE_SIZE - RECT_SIZE);
        translate.setToY(SCENE_SIZE - RECT_SIZE);
        translate.setCycleCount(TranslateTransition.INDEFINITE);
        translate.setAutoReverse(true);
        translate.play();

        Pane root = new Pane(rect);
        primaryStage.setScene(new Scene(root, SCENE_SIZE, SCENE_SIZE));
        primaryStage.setTitle("Task 4: Translate Rectangle");
        primaryStage.show();
    }

    public static void main(String[] args) {
        launch(args);
    }
}
