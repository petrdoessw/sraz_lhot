FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src
COPY src/SrazLhot.Web/SrazLhot.Web.csproj src/SrazLhot.Web/
RUN dotnet restore src/SrazLhot.Web/SrazLhot.Web.csproj
COPY src/ src/
RUN dotnet publish src/SrazLhot.Web/SrazLhot.Web.csproj -c Release -o /app --no-restore

FROM mcr.microsoft.com/dotnet/aspnet:10.0
WORKDIR /app
COPY --from=build /app .
ENV ASPNETCORE_URLS=http://+:8080
# Caddy před aplikací posílá X-Forwarded-Proto/For – ať appka ví, že běží na https.
ENV ASPNETCORE_FORWARDEDHEADERS_ENABLED=true
EXPOSE 8080
ENTRYPOINT ["dotnet", "SrazLhot.Web.dll"]
