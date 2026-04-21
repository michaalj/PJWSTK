using System.Globalization;
using Exercise6.Models;

namespace Exercise6
{
    public static class LinqTasks
    {
        public static IEnumerable<Emp> Emps { get; set; }
        public static IEnumerable<Dept> Depts { get; set; }

        static LinqTasks()
        {
            #region Load depts

            List<Dept> depts =
            [
                new Dept
                {
                    Deptno = 1,
                    Dname = "Research",
                    Loc = "Warsaw"
                },
                new Dept
                {
                    Deptno = 2,
                    Dname = "Human Resources",
                    Loc = "New York"
                },
                new Dept
                {
                    Deptno = 3,
                    Dname = "IT",
                    Loc = "Los Angeles"
                }
            ];

            Depts = depts;

            #endregion

            #region Load emps

            var e1 = new Emp
            {
                Deptno = 1,
                Empno = 1,
                Ename = "Jan Kowalski",
                HireDate = DateTime.Now.AddMonths(-5),
                Job = "Backend programmer",
                Mgr = null,
                Salary = 2000
            };

            var e2 = new Emp
            {
                Deptno = 1,
                Empno = 20,
                Ename = "Anna Malewska",
                HireDate = DateTime.Now.AddMonths(-7),
                Job = "Frontend programmer",
                Mgr = e1,
                Salary = 4000
            };

            var e3 = new Emp
            {
                Deptno = 1,
                Empno = 2,
                Ename = "Marcin Korewski",
                HireDate = DateTime.Now.AddMonths(-3),
                Job = "Frontend programmer",
                Mgr = null,
                Salary = 5000
            };

            var e4 = new Emp
            {
                Deptno = 2,
                Empno = 3,
                Ename = "Pawel Latowski",
                HireDate = DateTime.Now.AddMonths(-2),
                Job = "Frontend programmer",
                Mgr = e2,
                Salary = 5500
            };

            var e5 = new Emp
            {
                Deptno = 2,
                Empno = 4,
                Ename = "Michal Kowalski",
                HireDate = DateTime.Now.AddMonths(-2),
                Job = "Backend programmer",
                Mgr = e2,
                Salary = 5500
            };

            var e6 = new Emp
            {
                Deptno = 2,
                Empno = 5,
                Ename = "Katarzyna Malewska",
                HireDate = DateTime.Now.AddMonths(-3),
                Job = "Manager",
                Mgr = null,
                Salary = 8000
            };

            var e7 = new Emp
            {
                Deptno = null,
                Empno = 6,
                Ename = "Andrzej Kwiatkowski",
                HireDate = DateTime.Now.AddMonths(-3),
                Job = "System administrator",
                Mgr = null,
                Salary = 7500
            };

            var e8 = new Emp
            {
                Deptno = 2,
                Empno = 7,
                Ename = "Marcin Polewski",
                HireDate = DateTime.Now.AddMonths(-3),
                Job = "Mobile developer",
                Mgr = null,
                Salary = 4000
            };

            var e9 = new Emp
            {
                Deptno = 2,
                Empno = 8,
                Ename = "Wladyslaw Torzewski",
                HireDate = DateTime.Now.AddMonths(-9),
                Job = "CTO",
                Mgr = null,
                Salary = 12000
            };

            var e10 = new Emp
            {
                Deptno = 2,
                Empno = 9,
                Ename = "Andrzej Dalewski",
                HireDate = DateTime.Now.AddMonths(-4),
                Job = "Database administrator",
                Mgr = null,
                Salary = 9000
            };

            List<Emp> emps =
            [
                e1, e2, e3, e4, e5, e6, e7, e8, e9, e10
            ];

            Emps = emps;

            #endregion
        }

        /// <summary>
        ///     SELECT * FROM Emps WHERE Job = "Backend programmer";
        /// </summary>
        public static IEnumerable<Emp> Task1()
        {
            IEnumerable<Emp> result = Emps.Where(e => e.Job == "Backend programmer");
            return result;
        }

        /// <summary>
        ///     SELECT * FROM Emps WHERE Job = "Frontend programmer" AND Salary>1000 ORDER BY Ename DESC;
        /// </summary>
        public static IEnumerable<Emp> Task2()
        {
            IEnumerable<Emp> result = Emps
                .Where(e => e.Job == "Frontend programmer" && e.Salary > 1000)
                .OrderByDescending(e => e.Ename);
            return result;
        }

        /// <summary>
        ///     SELECT MAX(Salary) FROM Emps;
        /// </summary>
        public static int Task3()
        {
            int result = 0;
            result = Emps.Max(e => e.Salary);
            return result;
        }

        /// <summary>
        ///     SELECT * FROM Emps WHERE Salary=(SELECT MAX(Salary) FROM Emps);
        /// </summary>
        public static IEnumerable<Emp> Task4()
        {
            IEnumerable<Emp> result = Emps.Where(e => e.Salary == Emps.Max(emp => emp.Salary));
            return result;
        }

        /// <summary>
        ///     SELECT ename AS Name, job AS Job FROM Emps;
        /// </summary>
        public static IEnumerable<object> Task5()
        {
            IEnumerable<object> result = Emps.Select(emp => new
            {
                Name = emp.Ename,
                Job = emp.Job
            });
            return result;
        }

        /// <summary>
        ///     SELECT Emps.Ename, Emps.Job, Depts.Dname FROM Emps
        ///     INNER JOIN Depts ON Emps.Deptno=Depts.Deptno
        ///     Result: inner join of Emps and Depts collections.
        /// </summary>
        public static IEnumerable<object> Task6()
        {
            IEnumerable<object> result = Emps.Join(
                Depts,
                employee => employee.Deptno,
                department => department.Deptno,
                (employee, department) => new
                {
                    Ename = employee.Ename,
                    Job = employee.Job,
                    Dname = department.Dname
                }
            );
            return result;
        }

        /// <summary>
        ///     SELECT Job, COUNT(1) AS EmployeeCount FROM Emps GROUP BY Job;
        /// </summary>
        public static IEnumerable<object> Task7()
        {
            IEnumerable<object> result = Emps.GroupBy(emp => emp.Job)
                .Select(group => new
                {
                    Job = group.Key,
                    EmployeeCount = group.Count()
                });
            return result;
        }

        /// <summary>
        ///     Return true if at least one employee works as "Backend programmer".
        /// </summary>
        public static bool Task8()
        {
            bool result = Emps.Any(employee => employee.Job == "Backend programmer");
            return result;
        }

        /// <summary>
        ///     SELECT TOP 1 * FROM Emp WHERE Job="Frontend programmer"
        ///     ORDER BY HireDate DESC;
        /// </summary>
        public static Emp Task9()
        {
            Emp result = Emps.Where(emp => emp.Job == "Frontend programmer")
                                .OrderByDescending(emp => emp.HireDate)
                                .FirstOrDefault();
            return result;
        }

        /// <summary>
        ///     SELECT Ename, Job, HireDate FROM Emps
        ///     UNION
        ///     SELECT "No value", null, null;
        /// </summary>
        public static IEnumerable<object> Task10()
        {
            IEnumerable<object> result = Emps.Select(e => new
            {
                e.Ename,
                Job = (string?)e.Job,
                e.HireDate
            }).Union(new[]
            {
                new
                {
                    Ename = "No value",
                    Job = (string?)null,
                    HireDate = (DateTime?)null
                }
            });
            return result;
        }

        /// <summary>
        ///     Using LINQ, get employees grouped by department where department has more than 1 employee.
        ///     Return a list of anonymous objects: { Name: "RESEARCH", NumOfEmployees: 3 }
        /// </summary>
        public static IEnumerable<object> Task11()
        {
            IEnumerable<object> result = Depts.GroupJoin(
                Emps,
                dept => dept.Deptno,
                emp => emp.Deptno,
                (dept, emps) => new
                {
                    Name = dept.Dname,
                    NumOfEmployees = emps.Count()
                }).Where(e => e.NumOfEmployees > 1);
            return result;
        }

        /// <summary>
        ///     Write a custom extension method that returns only employees with at least one direct subordinate.
        ///     Employees should be sorted by name (ascending) and salary (descending).
        /// </summary>
        public static IEnumerable<Emp> Task12()
        {
            IEnumerable<Emp> result = Emps.EmployeesWithAtLeastOneSubordinate();
            return result;
        }

        /// <summary>
        ///     Find the single integer that appears an odd number of times in the input array.
        ///     Assumes exactly one such number exists.
        ///     Example: {1,1,1,1,1,1,10,1,1,1,1} => 10
        /// </summary>
        public static int Task13(int[] arr)
        {
            int result = arr
                .GroupBy(num => num)
                .Where(group => group.Count() % 2 == 1)
                .Select(e => e.Key)
                .First();
            return result;
        }

        /// <summary>
        ///     Return departments that have exactly 5 employees or no employees at all.
        ///     Sort results by department name ascending.
        /// </summary>
        public static IEnumerable<Dept> Task14()
        {
            IEnumerable<Dept> result = null;
            result = Depts.Where(dept => Emps.Count(emp => emp.Deptno == dept.Deptno) == 5 ||
                                         !Emps.Any(emp => emp.Deptno == dept.Deptno))
                .OrderBy(dept => dept.Dname);
            return result;
        }
    }

    public static class CustomExtensionMethods
    {
        /// <summary>Returns employees with at least one direct subordinate, sorted by name asc then salary desc.</summary>
        public static IEnumerable<Emp> EmployeesWithAtLeastOneSubordinate(this IEnumerable<Emp> employees)
        {
            var result = employees
                .Where(e => employees.Any(subordinate => subordinate.Mgr != null && subordinate.Mgr.Empno == e.Empno))
                .OrderBy(e => e.Ename).ThenByDescending(e => e.Salary);
            return result;
        }
    }
}
