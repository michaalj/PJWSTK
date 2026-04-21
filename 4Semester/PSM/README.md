# PSM — Physical Simulation Methods

Homework assignments from the Physical Simulation Methods course (4th semester, PJWSTK).

## Tasks

| Folder | Topic | Files |
|--------|-------|-------|
| 01 | `sin(x)` via Taylor series (1–10 terms, degrees/radians) | `Task1.py`, `Task1.pdf` |
| 02 | Projectile motion — Euler & Improved Euler | `Task2.py`, `Task2.pdf` |
| 03 | Rolling objects on inclined plane — spreadsheet | `Task3.xlsx`, `Task3.pdf` |
| 04 | Rolling objects on inclined plane — MidPoint method | `Task4.py`, `Task4.pdf` |
| 05 | Spreadsheet task | `Task5.xlsx`, `Task5.pdf` |
| 06 | Wave equation (vibrating string) — MidPoint, energy plot | `Task6.py`, `Task6.pdf` |
| 07 | Heat distribution in a plate (Laplace equation) | `Task7.py`, `Task7.pdf` |
| 08 | Lorenz system — Euler, Midpoint, RK4 (z vs x plot) | `Task8.py`, `Task8.pdf` |
| 09 | Game of Life — configurable cellular automaton with GUI | `Task9.py`, `Task9.pdf` |
| 10 | L-system Fractal Plant (turtle graphics) | `Task10.py`, `Task10.pdf` |

## Requirements

```bash
pip install numpy matplotlib
```

`tkinter` is required for Task 09 and is included in standard Python distributions.  
`turtle` is required for Task 10 and is part of the Python standard library.

## Usage

Each task is a standalone script. Run from the repository root:

```bash
python 01/Task1.py
python 02/Task2.py
# ...
python 10/Task10.py
```
