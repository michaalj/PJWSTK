import turtle

class FractalPlant:
    def __init__(self, axiom, iterations, angle, length):
        self.axiom = axiom
        self.iterations = iterations
        self.angle = angle
        self.length = length
        self.rules = {
            "X": "F+[[X]-X]-F[-FX]+X",
            "F": "FF"
        }

    def apply_rules(self, char):
        return self.rules.get(char, char)

    def generate_sequence(self):
        sequence = self.axiom
        for _ in range(self.iterations):
            next_sequence = []
            for char in sequence:
                next_sequence.append(self.apply_rules(char))
            sequence = ''.join(next_sequence)
        return sequence

    def draw_sequence(self, sequence):
        turtle.speed(0)
        turtle.bgcolor("white")
        turtle.color("green")
        turtle.width(2)
        turtle.hideturtle()

        turtle.penup()
        turtle.goto(0, 0)
        turtle.pendown()
        turtle.setheading(90)

        stack = []
        actions = {
            "F": lambda: turtle.forward(self.length),
            "+": lambda: turtle.left(self.angle),
            "-": lambda: turtle.right(self.angle),
            "[": lambda: stack.append((turtle.position(), turtle.heading())),
            "]": lambda: self.restore_state(stack)
        }

        for char in sequence:
            action = actions.get(char)
            if action:
                action()

    def restore_state(self, stack):
        if stack:
            position, heading = stack.pop()
            turtle.penup()
            turtle.goto(position)
            turtle.setheading(heading)
            turtle.pendown()

    def run(self):
        sequence = self.generate_sequence()
        self.draw_sequence(sequence)
        turtle.done()

if __name__ == "__main__":
    plant = FractalPlant("X", 5, 25, 5)
    plant.run()
