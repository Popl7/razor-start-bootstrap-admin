FROM mcr.microsoft.com/dotnet/sdk:9.0 AS build
RUN apt-get update && apt-get install -y curl && \
    curl -fsSL https://deb.nodesource.com/setup_22.x | bash - && \
    apt-get install -y nodejs && \
    npm install -g pnpm@9
WORKDIR /src
COPY . .
# pnpm-workspace.yaml as committed lacks a `packages` key, which some pnpm
# versions require even for a single-package project — unrelated to what
# we're testing here, so patch it in the image only, not in the repo.
RUN printf "packages:\n  - '.'\n" >> pnpm-workspace.yaml
RUN dotnet publish RazorStartBootstrapAdmin.csproj -c Release -o /app

FROM mcr.microsoft.com/dotnet/aspnet:9.0 AS final
WORKDIR /app
COPY --from=build /app .
USER $APP_UID
EXPOSE 8080
ENTRYPOINT ["dotnet", "RazorStartBootstrapAdmin.dll"]
