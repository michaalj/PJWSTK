namespace APBD2;

public class GasContainer : Container, IHazardNotifier
{
    public double Pressure { get; private set; }

    public GasContainer(int cargoMass, int height, int ownWeight, int depth, int maxCapacity, double pressure)
        : base(cargoMass, height, ownWeight, depth, maxCapacity)
    {
        Pressure = pressure;
    }

    public override void Unload()
    {
        CargoMass *= 0.05;
        Console.WriteLine("Gas container partially unloaded.");
    }

    public override void Load(double mass)
    {
        if (mass > MaxCapacity)
        {
            SendHazardNotification();
            throw new OverfillException("Attempt to overload gas container.");
        }
        CargoMass = mass;
        Console.WriteLine("Gas container loaded.");
    }

    public void SendHazardNotification()
    {
        Console.WriteLine($"Hazard warning for container ID: CON-G-{Id}");
    }

    public override string ToString()
    {
        return $"CON-G-{Id}";
    }
}
