#!/bin/bash

# Nombre del repo y organización
REPO_NAME="$1"
ORG_NAME="Interseguro"
GITHUB_API="https://api.github.com"
AUTH_HEADER="Authorization: Bearer $GH_TOKEN"

# Environments a crear
ENVIRONMENTS=("dev" "test" "main")

echo "🛠️ Configurando repo $ORG_NAME/$REPO_NAME..."

# 1. Obtener ID del team
echo "🔍 Obteniendo ID del team infrastructure-operations..."
TEAM_INFO=$(curl -s -H "$AUTH_HEADER" \
  -H "Accept: application/vnd.github+json" \
  "$GITHUB_API/orgs/$ORG_NAME/teams/infrastructure-operations")
TEAM_ID=$(echo "$TEAM_INFO" | grep '"id":' | head -n 1 | awk '{print $2}' | tr -d ',')

echo "➡️ ID del team: $TEAM_ID"

# 2. Agregar team con permiso "triage" al repo
echo "👥 Agregando team al repo..."
curl -s -X PUT -H "$AUTH_HEADER" \
     -H "Accept: application/vnd.github+json" \
     "$GITHUB_API/orgs/$ORG_NAME/teams/infrastructure-operations/repos/$ORG_NAME/$REPO_NAME" \
     -d '{"permission":"triage"}'

# 3. Crear environments y configurarlos
for ENV in "${ENVIRONMENTS[@]}"; do
  echo "➡️ Creando environment: $ENV..."
  curl -s -X PUT -H "$AUTH_HEADER" \
       -H "Accept: application/vnd.github+json" \
       "$GITHUB_API/repos/$ORG_NAME/$REPO_NAME/environments/$ENV"

  # 3a. Required reviewers - Solo para test y main
  if [[ "$ENV" == "main" || "$ENV" == "test" ]]; then
    echo "🔐 Configurando reviewers para $ENV..."
    curl -s -X PUT -H "$AUTH_HEADER" \
         -H "Accept: application/vnd.github+json" \
         "$GITHUB_API/repos/$ORG_NAME/$REPO_NAME/environments/$ENV" \
         -d '{
            "reviewers": [
              {
                "type": "Team",
                "id": '$TEAM_ID'
              }
            ]
          }'
  fi

  # 3b. Deployment branches - Para todas las ramas (dev, test, main)
  BRANCH_NAME="$ENV"
  echo "🌱 Configurando deployment branches para $ENV..."
  curl -s -X PUT -H "$AUTH_HEADER" \
       -H "Accept: application/vnd.github+json" \
       "$GITHUB_API/repos/$ORG_NAME/$REPO_NAME/environments/$ENV" \
       -d '{
          "deployment_branch_policy": {
            "protected_branches": false,
            "custom_branch_policies": true
          }
        }'

  # 3c. Add the specific branch to the policy
  echo "🔗 Vinculando branch $BRANCH_NAME con environment $ENV..."
  curl -s -X POST -H "$AUTH_HEADER" \
       -H "Accept: application/vnd.github+json" \
       "$GITHUB_API/repos/$ORG_NAME/$REPO_NAME/environments/$ENV/deployment-branch-policies" \
       -d '{
         "name": "'"$BRANCH_NAME"'"
       }'
done

# 4. Eliminar archivos de configuración de la rama main
echo "🧹 Eliminando archivos de configuración en main..."

# Configurar remote con token para autenticación
git remote set-url origin "https://x-access-token:${GH_TOKEN}@github.com/${ORG_NAME}/${REPO_NAME}.git"

# Eliminar archivos de configuración
git rm -f setup-repo.sh
git rm -f .github/workflows/setup.yaml

# Crear commit con mensaje descriptivo
git commit -m "🧹 Cleanup: Eliminar archivos de configuración inicial" -m "Elimina archivos de setup luego de la configuración inicial del repositorio"

# Push a main (usando token de autenticación)
git push origin main

# 5. Crear branches dev y test a partir de main ya limpio
echo "🔄 Obteniendo último commit SHA de main..."
MAIN_SHA=$(curl -s -H "$AUTH_HEADER" \
  "$GITHUB_API/repos/$ORG_NAME/$REPO_NAME/git/refs/heads/main" | jq -r '.object.sha')

echo "🌱 Creando branch dev desde main ya limpio..."
curl -s -X POST -H "$AUTH_HEADER" \
     -H "Accept: application/vnd.github+json" \
     "$GITHUB_API/repos/$ORG_NAME/$REPO_NAME/git/refs" \
     -d "{\"ref\":\"refs/heads/dev\",\"sha\":\"$MAIN_SHA\"}"

echo "🌱 Creando branch test desde main ya limpio..."
curl -s -X POST -H "$AUTH_HEADER" \
     -H "Accept: application/vnd.github+json" \
     "$GITHUB_API/repos/$ORG_NAME/$REPO_NAME/git/refs" \
     -d "{\"ref\":\"refs/heads/test\",\"sha\":\"$MAIN_SHA\"}"

echo "✅ Proceso de configuración completado. Ramas dev y test creadas desde main limpio."

