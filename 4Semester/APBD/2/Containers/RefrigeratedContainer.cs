using System;
using System.Collections.Generic;

namespace APBD2
{
    public class RefrigeratedContainer : Container
    {
        public string ProductType { get; private set; }
        public double Temperature { get; private set; }

        private readonly Dictionary<string, double> _products = new Dictionary<string, double>
        {
            { "Banana", 13.3 },
            { "Chocolate", 18 },
            { "Fish", 2 },
            { "Meat", -15 },
            { "Ice Creams", -18 },
            { "Cheese", 7.2 },
            { "Butter", 20.5 },
            { "Egg", 19 }
        };

        public RefrigeratedContainer(double cargoMass, double height, double ownWeight, double depth, double maxCapacity,
            string productType)
            : base(cargoMass, height, ownWeight, depth, maxCapacity)
        {
            if (!_products.ContainsKey(productType))
            {
                throw new ArgumentException("Unknown product type.");
            }

            ProductType = productType;
            Temperature = _products[productType];
        }

        public override void Unload()
        {
            CargoMass = 0.0;
            Temperature = _products.Values.Max();
            Console.WriteLine("Refrigerated container unloaded.");
        }

        public override void Load(double mass)
        {
            if (mass > MaxCapacity)
            {
                throw new OverfillException("Mass exceeds container capacity.");
            }

            CargoMass = mass;
            Console.WriteLine("Refrigerated container loaded.");
        }

        public override string ToString()
        {
            return $"CON-R-{Id}";
        }
    }
}
