using APIapbd5.DTOs;

namespace APIapbd5.Validators;

using System.Text.RegularExpressions;
using FluentValidation;

public class AnimalEditRequestValidator : AbstractValidator<UpdateAnimalRequest>
{
    public AnimalEditRequestValidator()
    {
        RuleFor(a => a.Name)
            .NotEmpty().WithMessage("Name is required.")
            .MaximumLength(200).NotNull();

        RuleFor(a => a.Description).MaximumLength(200);

        RuleFor(a => a.Category)
            .NotEmpty().WithMessage("Category is required.")
            .MaximumLength(50).NotNull();

        RuleFor(a => a.Area)
            .NotEmpty().WithMessage("Area is required.")
            .MaximumLength(100).NotNull();
    }
}
