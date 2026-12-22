# syntax=docker/dockerfile:1

# ---------------------------------------------------------------------------
# Daleel.Api in a container.
# Build from the repository root:  docker build -t daleel-api .
# ---------------------------------------------------------------------------

# ---------- build ----------
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src

# Restore first, on its own layer, so a code change does not re-download packages.
COPY Daleel.Api/Daleel.Api.csproj Daleel.Api/
RUN dotnet restore Daleel.Api/Daleel.Api.csproj

COPY Daleel.Api/ Daleel.Api/
RUN dotnet publish Daleel.Api/Daleel.Api.csproj -c Release -o /app/publish /p:UseAppHost=false

# ---------- run ----------
FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS final
WORKDIR /app

# The host (Render, Railway, Docker) passes its own port in PORT; the app reads
# it on startup. 8080 is only the fallback for a plain `docker run`.
ENV ASPNETCORE_ENVIRONMENT=Production \
    ASPNETCORE_URLS=http://0.0.0.0:8080 \
    DOTNET_RUNNING_IN_CONTAINER=true

EXPOSE 8080

COPY --from=build /app/publish .

# Run as the non-root user that ships with the .NET images.
USER $APP_UID

ENTRYPOINT ["dotnet", "Daleel.Api.dll"]
