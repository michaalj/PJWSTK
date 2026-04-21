namespace APIapbd5.Validators;

using FluentValidation;
using Microsoft.Extensions.DependencyInjection;

    public static class Validators
    {
        public static void RegisterValidators(this IServiceCollection services)
        {
            services.AddValidatorsFromAssemblyContaining<AnimalCreateRequestValidator>();
            services.AddValidatorsFromAssemblyContaining<AnimalEditRequestValidator>();
        }
    }
