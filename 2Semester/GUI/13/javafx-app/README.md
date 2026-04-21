# JavaFX App — GUI Lab 13

Three FXML-based JavaFX applications developed as part of the GUI course at PJWSTK (2nd semester).

## Prerequisites

- Java 22+
- Maven 3.9+

## Tasks

### Task I — Login Screen
A login screen built with FXML containing:
- Welcome text and subtitle
- Username (`TextField`) and password (`PasswordField`) fields with labels
- Login button that validates credentials against a hardcoded user (`admin` / `password123`)
- Status label that displays success or error feedback in green/red

### Task II — Music Player UI
A music player interface built with FXML featuring:
- **Now Playing** bar showing the currently selected track (double-click a row to play)
- **Category sidebar** (All, Pop, Rock, Jazz, Hip-Hop, Electronic)
- **Search bar** filtering by title, artist, or album in real time
- **Playback controls**: Play/Pause, Shuffle toggle, Loop toggle (active state highlighted in red)

### Task III — Helicopter Control Panel (SceneBuilder task)
A helicopter cockpit panel built with FXML featuring:
- **Cockpit view** — styled pane simulating a HUD with sky/ground horizon and crosshair
- **Altitude indicator** — `ProgressBar` updated by the UP/DOWN buttons
- **Fuel indicator** (`fx:id="fuelBar"`) — `ProgressBar` that decreases as rotor speed increases; turns red below 25%
- **Rotor speed control** — `Slider` (0–100 RPM) driving fuel consumption
- **Directional controls** — UP / LEFT / HOVER / RIGHT / DOWN buttons
- **Status bar** — reports current flight state in real time

## Running the Applications

```bash
# Task I — Login Screen (default)
mvn javafx:run

# Task II — Music Player
mvn javafx:run -Ptask2

# Task III — Helicopter Panel
mvn javafx:run -Ptask3
```

## Project Structure

```
13/
└── javafx-app/
    ├── pom.xml
    ├── README.md
    └── src/
        └── main/
            ├── java/
            │   ├── helicopter/
            │   │   ├── HelicopterApp.java
            │   │   └── HelicopterController.java
            │   ├── login/
            │   │   ├── LoginApp.java
            │   │   └── LoginController.java
            │   └── music/
            │       ├── MusicApp.java
            │       ├── MusicController.java
            │       └── Song.java
            └── resources/
                ├── helicopter/
                │   └── helicopter.fxml
                ├── login/
                │   └── login.fxml
                └── music/
                    └── music.fxml
```
