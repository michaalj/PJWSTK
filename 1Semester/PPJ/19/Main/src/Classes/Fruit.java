public class Fruit {
    private String name;
    private double weight;

    public Fruit(String name){
        this.name = name;
        this.weight = Math.random() * (0.8-0.5) + 0.5;
    }

    public void show(){
        System.out.println(name + " " + weight);
    }
    
}
