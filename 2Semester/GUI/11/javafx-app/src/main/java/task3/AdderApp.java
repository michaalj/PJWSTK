package task3;

import javafx.application.Application;
import javafx.geometry.Insets;
import javafx.geometry.Pos;
import javafx.scene.Scene;
import javafx.scene.control.Button;
import javafx.scene.control.Label;
import javafx.scene.control.TextField;
import javafx.scene.layout.HBox;
import javafx.stage.Stage;

public class AdderApp extends Application {

    @Override
    public void start(Stage primaryStage) {
        Label labelA = new Label("a:");
        TextField fieldA = new TextField("0");
        fieldA.setPrefWidth(60);

        Label labelB = new Label("b:");
        TextField fieldB = new TextField("0");
        fieldB.setPrefWidth(60);

        Button calcButton = new Button("a+b");

        // Logika dodawania z zabezpieczeniem try-catch
        calcButton.setOnAction(e -> {
            try {
                int a = Integer.parseInt(fieldA.getText().trim());
                int b = Integer.parseInt(fieldB.getText().trim());
                calcButton.setText(String.valueOf(a + b));
            } catch (NumberFormatException ex) {
                calcButton.setText("Error");
            }
        });

        // Układ poziomy (HBox)
        HBox root = new HBox(10);
        root.setAlignment(Pos.CENTER); 
        root.setPadding(new Insets(20)); 

        root.getChildren().addAll(labelA, fieldA, labelB, fieldB, calcButton);

        Scene scene = new Scene(root, 350, 100);

        primaryStage.setTitle("Task 3: JavaFX Adder");
        primaryStage.setScene(scene);
        primaryStage.show();
    }

    public static void main(String[] args) {
        launch(args);
    }
}