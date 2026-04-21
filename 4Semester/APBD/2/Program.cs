using System;
using System.Collections.Generic;

namespace APBD2
{
    class Program
    {
        static void Main(string[] args)
        {
            var ship3 = new Ship(100, 80000);

            Container liquidContainer = new LiquidContainer(1000, 250, 20000, 400, 2000, true);
            Container gasContainer = new GasContainer(800, 250, 15000, 400, 2000, 100);
            Container refrigeratedContainer = new RefrigeratedContainer(1200, 10000, 500, 400, 2000, "Fish");

            ship3.AddContainer(liquidContainer);
            ship3.AddContainer(gasContainer);
            ship3.AddContainer(refrigeratedContainer);

            Console.WriteLine("Loading containers.\n");
            try
            {
                liquidContainer.Load(500);
                gasContainer.Load(1000);
                refrigeratedContainer.Load(1100);
            }
            catch (OverfillException e)
            {
                Console.WriteLine("OverfillException: " + e.Message);
            }

            Console.WriteLine("\nUnloading containers\n");
            liquidContainer.Unload();
            gasContainer.Unload();
            refrigeratedContainer.Unload();

            Console.WriteLine();

            var fleet = new List<Ship>();
            for (int i = 1; i <= 2; i++)
            {
                fleet.Add(new Ship(20 + i, 100000 + (i * 10000)));
            }

            var containersToLoad = new List<Container>
            {
                new LiquidContainer(2000, 250, 500, 400, 5000, true),
                new GasContainer(1500, 250, 500, 400, 5000, 101),
                new RefrigeratedContainer(2500, 250, 500, 400, 5000, "Egg"),
            };

            fleet[0].AddContainers(containersToLoad);

            foreach (var ship in fleet)
            {
                for (int i = 0; i < 3; i++)
                {
                    Container container = null;
                    if (i % 3 == 0)
                    {
                        container = new LiquidContainer(1000 + i * 200, 250, 500, 400, 2000, i % 2 == 0);
                    }
                    else if (i % 3 == 1)
                    {
                        container = new GasContainer(800 + i * 150, 250, 500, 400, 2000, 100);
                    }
                    else
                    {
                        container = new RefrigeratedContainer(1200 + i * 250, 250, 500, 400, 2000, "Fish");
                    }

                    try
                    {
                        ship.AddContainer(container);
                    }
                    catch (OverfillException ex)
                    {
                        Console.WriteLine(ex.Message);
                        if (container is IHazardNotifier notifier)
                        {
                            notifier.SendHazardNotification();
                        }
                    }
                }
            }

            Console.WriteLine();
            try
            {
                fleet[0].AddContainer(new LiquidContainer(2000000, 250, 500, 400, 500, false));
            }
            catch (OverfillException ex)
            {
                Console.WriteLine(ex.Message);
            }

            foreach (var ship in fleet)
            {
                ship.PrintShipInfo();
            }

            fleet[0].RemoveContainer(4);
            fleet[0].RemoveContainer(7);
            fleet[0].RemoveContainer(9);

            fleet[0].TransferContainer(fleet[1], 5);
            fleet[1].TransferContainer(fleet[0], 8);

            Console.WriteLine("\nFleet after changes.\n");

            foreach (var ship in fleet)
            {
                ship.PrintShipInfo();
            }
        }
    }
}
