package monsters;

public class Monster {
    
    private String name;
    private int health;
    private int maxHealth;
    private int strength;
    private int wins;

    // Default constructor
    public Monster() {
        this.name = "Unknown Creature";
        this.health = 100;
        this.maxHealth = 100;
        this.strength = 10;
        this.wins = 0;
    }

    // Parameterized constructor
    public Monster(String name, int health, int strength) {
        this.name = name;
        this.health = health;
        this.maxHealth = health;
        this.strength = strength;
        this.wins = 0;
    }

    public int getHealth() {
        return health;
    }

    public void takeDamage(int damage) {
        this.health -= damage;
        if (this.health < 0) this.health = 0;
    }

    public int getPower() {
        return strength;
    }

    public boolean isAlive() {
        return health > 0;
    }

    public void show() {
        System.out.println("Monster [" + name + "] -> Health: " + health + "/" + maxHealth + " | Strength: " + strength + " | Wins: " + wins);
    }

    // Utility methods for the Tournament
    public String getName() {
        return name;
    }

    public void addWin() {
        this.wins++;
    }

    public int getWins() {
        return wins;
    }

    public void heal() {
        this.health = maxHealth;
    }
}