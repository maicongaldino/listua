# syntax=docker/dockerfile:1
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src

COPY Listua.sln ./
COPY Listua.Domain/Listua.Domain.csproj Listua.Domain/
COPY Listua.Application/Listua.Application.csproj Listua.Application/
COPY Listua.Infrastructure/Listua.Infrastructure.csproj Listua.Infrastructure/
COPY Listua.API/Listua.API.csproj Listua.API/
RUN dotnet restore Listua.API/Listua.API.csproj

COPY Listua.Domain/ Listua.Domain/
COPY Listua.Application/ Listua.Application/
COPY Listua.Infrastructure/ Listua.Infrastructure/
COPY Listua.API/ Listua.API/

RUN dotnet publish Listua.API/Listua.API.csproj -c Release -o /app/publish --no-restore

FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS runtime
WORKDIR /app

ENV ASPNETCORE_URLS=http://+:8080
ENV ASPNETCORE_ENVIRONMENT=Production
EXPOSE 8080

COPY --from=build /app/publish .
USER $APP_UID

ENTRYPOINT ["dotnet", "Listua.API.dll"]
