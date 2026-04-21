package login;

import javafx.fxml.FXML;
import javafx.scene.control.Label;
import javafx.scene.control.PasswordField;
import javafx.scene.control.TextField;

public class LoginController {

    private static final String VALID_USER = "admin";
    private static final String VALID_PASS = "password123";

    @FXML private TextField usernameField;
    @FXML private PasswordField passwordField;
    @FXML private Label statusLabel;

    @FXML
    private void handleLogin() {
        String user = usernameField.getText().trim();
        String pass = passwordField.getText();

        if (user.isEmpty() || pass.isEmpty()) {
            setStatus("Please fill in all fields.", false);
            return;
        }

        if (VALID_USER.equals(user) && VALID_PASS.equals(pass)) {
            setStatus("Login successful! Welcome, " + user + ".", true);
        } else {
            setStatus("Invalid username or password.", false);
        }
    }

    private void setStatus(String message, boolean success) {
        statusLabel.setText(message);
        statusLabel.setStyle("-fx-font-size: 13px; -fx-text-fill: "
                + (success ? "#27ae60" : "#e74c3c") + ";");
    }
}
