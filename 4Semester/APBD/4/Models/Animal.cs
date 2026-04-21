namespace APIapbd4;

public class Animal
{
    public int id { get; set; } 
    public string name { get; set; }
    public string category { get; set; }
    
    private double _weight;
    public double Weight
    {
        get => _weight;
        set
        {
            if (value <= 0)
            {
                throw new ArgumentException("Weight must be greater than zero");
            }
            _weight = value;
        }
    }
    
    public string hair_colour { get; set; }
}