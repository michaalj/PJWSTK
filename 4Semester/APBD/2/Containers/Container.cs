namespace APBD2;

public abstract class Container
{
    private static int _counter = 0;

    public double CargoMass { get; set; }
    public double Height { get; private set; }
    public double OwnWeight { get; private set; }
    public double Depth { get; private set; }
    public int Id { get; } = ++_counter;
    public double MaxCapacity { get; set; }

    protected Container(double cargoMass, double height, double ownWeight, double depth, double maxCapacity)
    {
        CargoMass = cargoMass;
        Height = height;
        OwnWeight = ownWeight;
        Depth = depth;
        MaxCapacity = maxCapacity;
    }

    public abstract void Unload();
    public abstract void Load(double mass);

    public override string ToString()
    {
        return $"ID: {Id}";
    }
}
