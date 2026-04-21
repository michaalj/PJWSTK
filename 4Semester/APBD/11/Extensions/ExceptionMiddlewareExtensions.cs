using Microsoft.AspNetCore.Diagnostics;

namespace JWT.Extensions
{
    public static class ExceptionMiddlewareExtensions
    {
        public static void ConfigureExceptionHandler(this IApplicationBuilder appBuilder)
        {
            appBuilder.UseExceptionHandler(appError =>
            {
                appError.Run(async context =>
                {
                    var contextFeature = context.Features.Get<IExceptionHandlerFeature>();
                    if (contextFeature != null)
                    {
                        context.Response.StatusCode = 500;
                        await context.Response.WriteAsync("Internal server error");
                    }
                });
            });
        }
    }
}
