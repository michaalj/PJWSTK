import numpy as np
import tkinter as tk
from tkinter import simpledialog
import random

class GameRules:
    def __init__(self, survival_rules, birth_rules):
        self.survival = np.zeros(10, dtype=int)
        self.birth = np.zeros(10, dtype=int)
        for c in survival_rules:
            i = int(c)
            if i <= 8:
                self.survival[i] = 1
        for c in birth_rules:
            j = int(c)
            if j <= 8:
                self.birth[j] = 1

    def should_survive(self, neighbor_count):
        return 1 if self.survival[neighbor_count] > 0 else 0

    def should_be_born(self, neighbor_count):
        return 1 if self.birth[neighbor_count] > 0 else 0

class GameOfLife:
    def __init__(self, grid_size, rules):
        self.size = grid_size
        self.rules = rules
        self.grid = np.zeros((grid_size, grid_size), dtype=int)
        self.new_grid = np.zeros((grid_size, grid_size), dtype=int)

    def set_cell(self, x, y):
        self.grid[x][y] = 1

    def iterate(self):
        for x in range(self.size):
            for y in range(self.size):
                nx, ny = np.meshgrid(
                    np.mod(np.arange(x - 1, x + 2), self.size),
                    np.mod(np.arange(y - 1, y + 2), self.size),
                    indexing="ij",
                )
                neighbor_count = np.sum(self.grid[nx, ny]) - self.grid[x, y]
                if self.grid[x][y] == 1:
                    self.new_grid[x][y] = self.rules.should_survive(neighbor_count)
                else:
                    self.new_grid[x][y] = self.rules.should_be_born(neighbor_count)
        self.grid = np.copy(self.new_grid)

class GameOfLifeGUI:
    def __init__(self, master):
        self.master = master
        self.master.title("Game of Life")

        self.grid_size = simpledialog.askinteger("Input", "Grid size:", minvalue=10, maxvalue=100)
        survival_rules = simpledialog.askstring("Input", "Survival rules (e.g. 23 for Conway):")
        birth_rules = simpledialog.askstring("Input", "Birth rules (e.g. 3 for Conway):")

        self.rules = GameRules(survival_rules, birth_rules)
        self.game = GameOfLife(self.grid_size, self.rules)

        self.canvas = tk.Canvas(self.master, width=self.grid_size * 10, height=self.grid_size * 10, borderwidth=0, highlightthickness=0)
        self.canvas.pack()

        self.init_empty_grid()
        self.master.after(100, self.update)
        self.master.bind("<space>", self.toggle_running)
        self.running = False

        self.start_button = tk.Button(self.master, text="Start", command=self.toggle_running)
        self.start_button.pack()

        self.add_glider_button = tk.Button(self.master, text="Add Glider", command=self.add_random_glider)
        self.add_glider_button.pack()

    def draw_grid(self):
        self.canvas.delete("all")
        for i in range(self.grid_size):
            for j in range(self.grid_size):
                color = "black" if self.game.grid[i][j] == 1 else "white"
                self.canvas.create_rectangle(j * 10, i * 10, j * 10 + 10, i * 10 + 10, fill=color, outline="gray")

    def update(self):
        if self.running:
            self.game.iterate()
            self.draw_grid()
        self.master.after(100, self.update)

    def toggle_running(self, event=None):
        self.running = not self.running
        self.start_button.config(text="Stop" if self.running else "Start")

    def init_empty_grid(self):
        self.draw_grid()

    def add_random_glider(self):
        x = random.randint(0, self.grid_size - 3)
        y = random.randint(0, self.grid_size - 3)
        self.game.set_cell(x, y)
        self.game.set_cell(x + 1, y)
        self.game.set_cell(x + 2, y)
        self.game.set_cell(x + 2, y - 1)
        self.game.set_cell(x + 1, y - 2)
        self.draw_grid()

def main():
    root = tk.Tk()
    app = GameOfLifeGUI(root)
    root.mainloop()

if __name__ == "__main__":
    main()
