namespace APBD2;

public class LiquidContainer : Container, IHazardNotifier
{
    public bool IsHazardous { get; set; }

    public LiquidContainer(double cargoMass, double height, double ownWeight, double depth, double maxCapacity, bool isHazardous)
        : base(cargoMass, height, ownWeight, depth, maxCapacity)
    {
        IsHazardous = isHazardous;
    }

    public override void Unload()
    {
        CargoMass = 0;
        Console.WriteLine("Liquid container unloaded.");
    }

    public override void Load(double mass)
    {
        double maxAllowedMass = IsHazardous ? MaxCapacity * 0.5 : MaxCapacity * 0.9;
        if (mass > maxAllowedMass)
        {
            SendHazardNotification();
            throw new OverfillException("Attempt to overload liquid container.");
        }
        CargoMass = mass;
        Console.WriteLine("Liquid container loaded.");
    }

    public override string ToString()
    {
        return $"CON-L-{Id}";
    }

    public void SendHazardNotification()
    {
        Console.WriteLine($"Hazard warning for container ID: CON-L-{Id}");
    }
}
