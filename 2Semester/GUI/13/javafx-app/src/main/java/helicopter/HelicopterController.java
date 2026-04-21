package helicopter;

import javafx.fxml.FXML;
import javafx.fxml.Initializable;
import javafx.scene.control.Label;
import javafx.scene.control.ProgressBar;
import javafx.scene.control.Slider;

import java.net.URL;
import java.util.ResourceBundle;

public class HelicopterController implements Initializable {

    @FXML private ProgressBar fuelBar;
    @FXML private Label       fuelLabel;
    @FXML private ProgressBar altitudeBar;
    @FXML private Label       altitudeLabel;
    @FXML private Slider      rotorSlider;
    @FXML private Label       rotorLabel;
    @FXML private Label       statusLabel;

    private double altitude = 0.0; // 0.0–1.0, where 1.0 = 1000 m

    @Override
    public void initialize(URL url, ResourceBundle rb) {
        // Rotor speed drives fuel consumption
        rotorSlider.valueProperty().addListener((obs, oldVal, newVal) -> {
            double rpm = newVal.doubleValue();
            rotorLabel.setText((int) rpm + " RPM");

            double currentFuel = fuelBar.getProgress();
            double consumption = rpm / 8000.0;
            double newFuel = Math.max(0.0, currentFuel - consumption);
            fuelBar.setProgress(newFuel);
            fuelLabel.setText((int) (newFuel * 100) + "%");

            // Change fuel bar color to red when below 25%
            String fuelColor = newFuel < 0.25 ? "#e74c3c" : "#e67e22";
            fuelBar.setStyle("-fx-accent: " + fuelColor + ";");

            if (newFuel == 0.0) {
                setStatus("WARNING: Out of fuel! Emergency landing required.");
            } else if (rpm > 0) {
                setStatus("Engines running at " + (int) rpm + " RPM — fuel at "
                        + (int) (newFuel * 100) + "%");
            } else {
                setStatus("Engines off — set rotor speed to take off.");
            }
        });
    }

    @FXML
    private void handleUp() {
        if (rotorSlider.getValue() < 30) {
            setStatus("Increase rotor speed above 30 RPM to lift off.");
            return;
        }
        altitude = Math.min(1.0, altitude + 0.1);
        updateAltitude();
        setStatus("Ascending \u2014 altitude: " + altitudeLabel.getText());
    }

    @FXML
    private void handleDown() {
        altitude = Math.max(0.0, altitude - 0.1);
        updateAltitude();
        if (altitude == 0.0) {
            setStatus("Landed.");
        } else {
            setStatus("Descending \u2014 altitude: " + altitudeLabel.getText());
        }
    }

    @FXML
    private void handleLeft() {
        if (altitude > 0) {
            setStatus("Banking left at " + altitudeLabel.getText());
        } else {
            setStatus("Cannot turn while on the ground.");
        }
    }

    @FXML
    private void handleRight() {
        if (altitude > 0) {
            setStatus("Banking right at " + altitudeLabel.getText());
        } else {
            setStatus("Cannot turn while on the ground.");
        }
    }

    @FXML
    private void handleHover() {
        if (altitude > 0) {
            setStatus("Hovering at " + altitudeLabel.getText());
        } else {
            setStatus("Take off first before hovering.");
        }
    }

    private void updateAltitude() {
        altitudeBar.setProgress(altitude);
        altitudeLabel.setText((int) (altitude * 1000) + " m");
    }

    private void setStatus(String message) {
        statusLabel.setText("Status: " + message);
    }
}
