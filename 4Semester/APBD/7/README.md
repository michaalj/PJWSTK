# Exercise 7 – LINQ Exercises

**Topic:** LINQ, query syntax, method chaining, extension methods

## Description

A set of 14 LINQ tasks using in-memory `Emp` (employee) and `Dept` (department) collections, equivalent to SQL queries. Includes a test project to validate each solution.

## Project Structure

```
7/
├── LinqExercises/
│   ├── LinqTasks.cs       # 14 LINQ implementations
│   ├── Models/
│   │   ├── Emp.cs         # Employee model
│   │   └── Dept.cs        # Department model
│   └── Program.cs
└── LinqExercises.Tests/
    └── LinqTasksTests.cs  # xUnit tests for all tasks
```

## Tasks Summary

| Task | SQL Equivalent |
|------|----------------|
| Task1 | `WHERE Job = 'Backend programmer'` |
| Task2 | `WHERE Job = 'Frontend programmer' AND Salary > 1000 ORDER BY Ename DESC` |
| Task3 | `SELECT MAX(Salary)` |
| Task4 | `WHERE Salary = MAX(Salary)` |
| Task5 | `SELECT ename AS Name, job AS Job` |
| Task6 | `INNER JOIN Emps ON Depts.Deptno = Emps.Deptno` |
| Task7 | `GROUP BY Job, COUNT(1) AS EmployeeCount` |
| Task8 | `EXISTS WHERE Job = 'Backend programmer'` |
| Task9 | `TOP 1 WHERE Job = 'Frontend programmer' ORDER BY HireDate DESC` |
| Task10 | `UNION SELECT 'No value', null, null` |
| Task11 | `GROUP JOIN` — departments with employee count > 1 |
| Task12 | Custom extension method — employees with subordinates |
| Task13 | Find integer appearing odd number of times |
| Task14 | Departments with exactly 5 or 0 employees |

## How to Run

```bash
dotnet test LinqExercises.Tests/Exercise6.Tests.csproj
```

## Technology

- .NET 8, xUnit, LINQ
