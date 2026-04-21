# SFML Graphics Problems

## Overview

C++ project using SFML library for graphics programming. Three problems demonstrating window creation, event handling, shapes, sprites, and animations.

## Requirements

- **SFML 2.5+** library
- **C++17** compiler
- **CMake 3.16+** (optional)

## Installation

### Ubuntu/Debian
```bash
sudo apt-get install libsfml-dev
```

### macOS
```bash
brew install sfml
```

### Windows
Download from: https://www.sfml-dev.org/download.php

## Compilation

### Method 1: Direct compilation
```bash
g++ -std=c++17 main.cpp -o main -lsfml-graphics -lsfml-window -lsfml-system
./main
```

### Method 2: CMake
```bash
mkdir build && cd build
cmake ..
make
./bin/main
```

## Problems

### Task 1: Rotating Circle
- Circle rotates around window center
- Click to change color (blue ↔ yellow)

### Task 2: Click to Multiply Circles
- Click anywhere to create new circle
- Random colors for each circle

### Task 3: Sprite Object with Collision
- Sprite bounces off window edges
- Click sprite to move it down
- Object appears in window using Sprite class

## Controls

- **Mouse Left Click**: Interaction
- **Close button**: Exit

## Usage

Run program and choose problem number (1, 2, or 3).