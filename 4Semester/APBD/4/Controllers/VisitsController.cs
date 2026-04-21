using Microsoft.AspNetCore.Mvc;

namespace APIapbd4.Controllers;


[ApiController]
[Route("Visits")]
public class VisitsController : ControllerBase
{
    private IMockDb _mockDb;

    public VisitsController(IMockDb mockDb)
    {
        _mockDb = mockDb;
    }

    [HttpGet("{Animal_id}")]
    public IActionResult GetVisits(int Animal_id)
    {
        var visits = _mockDb.GetVisitsByAnimalId(Animal_id);
        if (visits is null)
        {
            return NotFound();
        }
        return Ok(visits);
    }

    [HttpPost]
    public IActionResult Add(Visit visit)
    {
        _mockDb.AddVisit(visit);
        return Created($"visits/{visit.Id}", visit);
    }
    
}