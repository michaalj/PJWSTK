using APIapbd5.DTOs;

namespace APIapbd5.Validators;

using System.Text.RegularExpressions;
using FluentValidation;

public class AnimalCreateRequestValidator : AbstractValidator<CreateAnimalRequest>
{
    public AnimalCreateRequestValidator()
    {
        RuleFor(x => x.Name)
            .NotEmpty().WithMessage("Name is required.")
            .MaximumLength(200).NotNull();

        RuleFor(x => x.Description).MaximumLength(200);
            
        RuleFor(x => x.Category)
            .NotEmpty().WithMessage("Category is required.")
            .MaximumLength(200).NotNull();

        RuleFor(x => x.Area)
            .NotEmpty().WithMessage("Area is required.")
            .MaximumLength(200).NotNull();

    }
}
