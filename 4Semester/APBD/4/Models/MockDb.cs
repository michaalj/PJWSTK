namespace APIapbd4;

public interface IMockDb
{
    public ICollection<Animal> GetAllAnimals();
    public bool AddAnimal(Animal animal);
    public Animal? RemoveAnimal(int id);
    public Animal? GetDetailsOfAnimal(int id);
    public Animal? UpdateAnimal(int id, Animal updatedAnimal);
    //
    public ICollection<Visit> GetVisitsByAnimalId(int animalID);
    public bool AddVisit(Visit visit);

}

public class MockDb : IMockDb
{
    private ICollection<Animal> _animals;
    private ICollection<Visit> _visits;

    public MockDb()
    {
        _animals = new List<Animal>
        {
            new Animal()
            {
                id = 1,
                category = "Yak",
                hair_colour = "Dark brown",
                name = "Kike",
                Weight = 78.4
            },
            new Animal()
            {
                category = "Cat",
                hair_colour = "Black",
                id = 2,
                name = "Piku",
                Weight = 14.89
            },
            new Animal()
            {
                category = "Crocodile",
                hair_colour = "Green",
                id = 3,
                name = "Dandi",
                Weight = 50.86,
            }
        };
        _visits = new List<Visit>
        {
            new Visit()
            {
                Id = 1,
                Animal = _animals.First(animal => animal.id == 1),
                DateOfVisit = Convert.ToDateTime("2024-03-11"),
                Description = "Dental cleaning",
                Cost = 250.00m,
            },
            new Visit()
            {
                Id = 2,
                Animal = _animals.First(animal => animal.id == 2),
                DateOfVisit = Convert.ToDateTime("2024-01-17"),
                Description = "Follow-up visit",
                Cost = 100.00m,
            },
            new Visit()
            {
                Id = 3,
                Animal = _animals.First(animal => animal.id == 3),
                DateOfVisit = Convert.ToDateTime("2022-06-12"),
                Description = "Dental Cleaning",
                Cost = 600.00m,
            }
            
        };
    }

    public ICollection<Animal> GetAllAnimals()
    {
        return _animals;
    }

    public bool AddAnimal(Animal animal)
    {
        _animals.Add(animal);
        return true;
    }

    public Animal? GetDetailsOfAnimal(int id)
    {
        return _animals.FirstOrDefault(ani => ani.id == id);
    }

    public Animal? RemoveAnimal(int id)
    {
        var animalToDelete = _animals.FirstOrDefault(ani => ani.id == id);
        if (animalToDelete is null)
        {
            return null;
        }

        _animals.Remove(animalToDelete);
        return animalToDelete;
    }
    
    public Animal? UpdateAnimal(int id, Animal updatedAnimal)
    {
        var animal = _animals.FirstOrDefault(a => a.id == id);
        if (animal is null)
        {
            return null;
        }
        animal.name = updatedAnimal.name;
        animal.category = updatedAnimal.category;
        animal.Weight = updatedAnimal.Weight;
        animal.hair_colour = updatedAnimal.hair_colour;
        return updatedAnimal;
    }
    public ICollection<Visit> GetVisitsByAnimalId(int animalID)
    {
        List<Visit> visitsForAnimal = new List<Visit>();
        foreach (var visit in _visits)
        {
            if (visit.Animal.id == animalID)
            {
                visitsForAnimal.Add(visit);
            }
        }
        return visitsForAnimal;
    }

    public bool AddVisit(Visit visit)
    {
        var newId = _visits.Any() ? _visits.Max(v => v.Id) + 1 : 1;
        visit.Id = newId;
        _visits.Add(visit);
        return true;
    }
}
