using System;
using JetBrains.Annotations;
using Xunit;

namespace LegacyApp.Tests;

[TestSubject(typeof(UserService))]
public class UserServiceTest
{
    [Fact]
    public void Add_User_Should_Return_False_When_FirstName_Is_NotCorrect()
    {
        var userService = new UserService();
        var addResult = userService.AddUser("", "Doe", "johndoe@gmail.com", DateTime.Parse("1982-03-21"), 1);
        Assert.False(addResult);
    }

    [Fact]
    public void Add_User_Should_Return_False_When_LastName_Is_NotCorrect()
    {
        var userService = new UserService();
        var addResult = userService.AddUser("John", "", "johndoe@gmail.com", DateTime.Parse("1982-03-21"), 1);
        Assert.False(addResult);
    }

    [Fact]
    public void Add_User_Should_Return_False_When_Email_Lacks_At_Sign_And_Dot()
    {
        var userService = new UserService();
        var addResult = userService.AddUser("John", "Doe", "invalidemail", DateTime.Parse("1982-03-21"), 1);
        Assert.False(addResult);
    }

    [Fact]
    public void Add_User_Should_Return_False_When_Age_Is_Less_Than_21()
    {
        var userService = new UserService();
        var addResult = userService.AddUser("John", "Doe", "johndoe@gmail.com", DateTime.Now, 1);
        Assert.False(addResult);
    }

    [Fact]
    public void Add_User_Should_Not_Set_CreditLimit_For_VeryImportantClient()
    {
        var userService = new UserService();
        var addResult = userService.AddUser("John", "Doe", "johndoe@gmail.com", DateTime.Parse("1982-03-21"), 2);
        Assert.True(addResult);
    }

    [Fact]
    public void Add_User_Should_Return_True_For_NormalClient_With_Sufficient_CreditLimit()
    {
        var userService = new UserService();
        var addResult = userService.AddUser("John", "Kwiatkowski", "johnk@gmail.com", DateTime.Parse("1998-08-29"), 5);
        Assert.True(addResult);
    }

    [Fact]
    public void Add_User_Should_Return_True_For_ImportantClient_With_Double_CreditLimit()
    {
        var userService = new UserService();
        var addResult = userService.AddUser("Jane", "Smith", "janesmith@gmail.com", DateTime.Parse("1990-07-07"), 3);
        Assert.True(addResult);
    }

    [Fact]
    public void Add_User_Should_Return_True_When_Age_Is_Exactly_21()
    {
        var userService = new UserService();
        var today = DateTime.Today;
        var birthDate = today.AddYears(-21);
        var addResult = userService.AddUser("Jane", "Doe", "janedoe@gmail.com", birthDate, 1);
        Assert.True(addResult);
    }

    [Fact]
    public void Add_User_Should_Return_True_When_User_Has_Sufficient_CreditLimit()
    {
        var userService = new UserService();
        var addResult = userService.AddUser("John", "Smith", "johnsmith@gmail.com", DateTime.Parse("1980-01-01"), 3);
        Assert.True(addResult);
    }

    [Fact]
    public void Add_User_Should_Return_True_When_User_Successfully_Added()
    {
        var userService = new UserService();
        var result = userService.AddUser("John", "Doe", "johndoe@gmail.com", DateTime.Parse("1982-03-21"), 1);
        Assert.True(result);
    }

    [Fact]
    public void Add_User_Should_Throw_ArgumentException_When_ClientId_Doesnt_Exsist()
    {
        var userService = new UserService();
        Assert.Throws<ArgumentException>(() =>
        {
            userService.AddUser("John", "Doe", "johndoe@gmail.com", DateTime.Parse("1982-03-21"), 7);
        });
    }

    [Fact]
    public void Add_User_Should_Throw_ArgumentException_When_Client_LastName_Doesnt_Exsist()
    {
        var userService = new UserService();
        var exception = Record.Exception(() => userService.AddUser("John", "a", "john@gmail.com", DateTime.Parse("1912-09-09"), 1));
        Assert.IsType<ArgumentException>(exception);
    }
}
