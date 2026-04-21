namespace APIapbd5.Controller;

using System.Data.SqlClient;
using Microsoft.AspNetCore.Mvc;
using APIapbd5.DTOs;

[ApiController]
[Route("animal")]
public class AnimalsController : ControllerBase
{
    private readonly IConfiguration _configuration;

    public AnimalsController(IConfiguration configuration)
    {
        _configuration = configuration;
    }

    [HttpGet]
    public IActionResult GetAllAnimals(string orderBy = "name")
    {
        var allowedSortColumns = new HashSet<string> { "name", "description", "category", "area" };

        if (!allowedSortColumns.Contains(orderBy.ToLower()))
        {
            return BadRequest("Invalid order");
        }

        var query = $"SELECT * FROM Animal ORDER BY {orderBy} ASC";

        var allAnimals = new List<GetAnimalsResponse>();
        using (var sqlConnection = new SqlConnection(_configuration.GetConnectionString("Default")))
        {
            var sqlCommand = new SqlCommand(query, sqlConnection);
            sqlCommand.Connection.Open();
            var reader = sqlCommand.ExecuteReader();
            while (reader.Read())
            {
                allAnimals.Add(new GetAnimalsResponse(
                    reader.GetInt32(0),
                    reader.GetString(1),
                    reader.GetString(2),
                    reader.GetString(3),
                    reader.GetString(4)
                ));
            }
        }

        return Ok(allAnimals);
    }
    
    [HttpPost]
    public IActionResult CreateAnimal(CreateAnimalRequest request)
    {
        using (var sqlConnection = new SqlConnection(_configuration.GetConnectionString("Default")))
        {
            var sqlCommand = new SqlCommand(
                "INSERT INTO Animal (Name, Description, Category, Area) VALUES (@1, @2, @3, @4); SELECT CAST(SCOPE_IDENTITY() as int)",
                sqlConnection
            );

            sqlCommand.Parameters.AddWithValue("@1", request.Name);
            sqlCommand.Parameters.AddWithValue("@2", request.Description);
            sqlCommand.Parameters.AddWithValue("@3", request.Category);
            sqlCommand.Parameters.AddWithValue("@4", request.Area);

            sqlConnection.Open();

            var id = (int)sqlCommand.ExecuteScalar();

            return Created($"api/animals/{id}", new { Id = id, request });
        }
    }


    [HttpPut("{IdAnimal}")]
    public IActionResult UpdateAnimal(int IdAnimal, UpdateAnimalRequest AnimalUpdate)
    {
        using (var sqlConnection = new SqlConnection(_configuration.GetConnectionString("Default")))
        {
            var sqlCommand = new SqlCommand(
                "UPDATE Animal SET Name = @1, Description = @2, Category = @3, Area = @4 WHERE IdAnimal = @5",
                sqlConnection
            );

            sqlCommand.Parameters.AddWithValue("@1", AnimalUpdate.Name);
            sqlCommand.Parameters.AddWithValue("@2", AnimalUpdate.Description);
            sqlCommand.Parameters.AddWithValue("@3", AnimalUpdate.Category);
            sqlCommand.Parameters.AddWithValue("@4", AnimalUpdate.Area);
            sqlCommand.Parameters.AddWithValue("@5", IdAnimal);

            sqlConnection.Open();

            var affectedRows = sqlCommand.ExecuteNonQuery();

            if (affectedRows == 0)
            {
                return NotFound();
            }

            return Ok(AnimalUpdate);
        }
    }

    [HttpDelete("{idAnimal}")]
    public IActionResult DeleteAnimal(int idAnimal)
    {
        using (var sqlConnection = new SqlConnection(_configuration.GetConnectionString("Default")))
        {
            var sqlCommand = new SqlCommand("DELETE FROM Animal  WHERE IdAnimal = @1", sqlConnection);
            sqlCommand.Parameters.AddWithValue("@1", idAnimal);
            sqlCommand.Connection.Open();

            var affectedRows = sqlCommand.ExecuteNonQuery();

            if (affectedRows == 0)
            {
                return NotFound();
            }

            return NoContent();
        }
    }
}
