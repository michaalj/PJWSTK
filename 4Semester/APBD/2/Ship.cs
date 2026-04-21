using System;
using System.Collections.Generic;
using System.Linq;

namespace APBD2
{
    public class Ship
    {
        private static int _counter = 0;

        public double Id { get; } = ++_counter;
        public int MaxSpeed { get; private set; }
        public double MaxContainerWeight { get; private set; }
        private List<Container> _containers;

        public Ship(int maxSpeed, double maxContainerWeight)
        {
            MaxSpeed = maxSpeed;
            MaxContainerWeight = maxContainerWeight;
            _containers = new List<Container>();
        }

        public void AddContainer(Container container)
        {
            if (_containers.Sum(c => c.CargoMass) + container.CargoMass > MaxContainerWeight)
            {
                throw new OverfillException("Cannot add container - maximum weight exceeded.");
            }
            _containers.Add(container);
        }

        public void AddContainers(List<Container> containers)
        {
            foreach (var container in containers)
            {
                try
                {
                    AddContainer(container);
                    Console.WriteLine($"Loaded container ID: {container}");
                }
                catch (OverfillException ex)
                {
                    Console.WriteLine(ex.Message);
                }
            }
        }

        public bool TransferContainer(Ship targetShip, int containerId)
        {
            var container = _containers.FirstOrDefault(c => c.Id == containerId);
            if (container != null)
            {
                _containers.Remove(container);
                try
                {
                    targetShip.AddContainer(container);
                    Console.WriteLine($"Container ID {containerId} transferred to ship ID {targetShip.Id}.");
                    return true;
                }
                catch (OverfillException ex)
                {
                    _containers.Add(container);
                    Console.WriteLine($"Cannot transfer container ID {containerId}: {ex.Message}");
                    return false;
                }
            }
            else
            {
                Console.WriteLine($"Container ID {containerId} not found for transfer.");
                return false;
            }
        }

        public bool RemoveContainer(int id)
        {
            var container = _containers.FirstOrDefault(c => c.Id == id);
            return container != null && _containers.Remove(container);
        }

        public Container GetContainerInfo(int id)
        {
            return _containers.FirstOrDefault(c => c.Id == id);
        }

        public void PrintShipInfo()
        {
            Console.WriteLine($"Ship: {Id}, Max speed: {MaxSpeed} knots, Max container weight: {MaxContainerWeight} kg");
            foreach (var container in _containers)
            {
                Console.WriteLine(container.ToString());
            }
        }
    }
}
