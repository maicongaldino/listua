using Listua.API.Configurations;
using Listua.API.Endpoints;
using Listua.Infrastructure.Configurations;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();

builder.AddListuaCors();
builder.AddListuaRateLimiting();
builder.AddListuaSupabaseAuth();
builder.AddListuaUseCases();
builder.Services.AddListuaInfrastructure(builder.Configuration);

var app = builder.Build();

if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

app.UseCors(ApiCorsConfiguration.DefaultPolicyName);
app.UseRateLimiter();
app.UseAuthentication();
app.UseAuthorization();

app.MapHealthEndpoints(app.Configuration);
app.MapUserEndpoints();
app.MapShoppingListEndpoints();
app.MapHistoryEndpoints();

app.Run();

public partial class Program;
