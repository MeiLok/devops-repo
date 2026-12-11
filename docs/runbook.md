Din drifthandbok (runbook): 
CI/CD: <GitHub / Actions Azure DevOps Pipelines>
Plattform: Microsoft Azure (<Azure / App Apps Azure Container Service>)
Miljö: Produktion (<prod-resursgrupp>)

hur man driftsätter ditt system,  (Deployment) Manuell
Systemet driftsätts automatiskt via CI/CD-pipelinen när kod mergas in i huvudbranchen (main).

echo $SUBJECT_PREFIX
echo $NAME
echo $RESOURCE_GROUP
echo $IDENTITY_NAME
echo $APP_NAME
echo $APP_URL

NAME=meilok
RESOURCE_GROUP=$(az group list --query "[0].name" --output tsv)
APP_NAME=app-waypoint-$NAME
IDENTITY_NAME=id-waypoint-pipeline-$NAME
SUBJECT_PREFIX=$(gh api "repos/{owner}/{repo}/actions/oidc/customization/sub" --jq .sub_claim_prefix)

az deployment group create \
  --resource-group "$RESOURCE_GROUP" \
  --template-file infra/identity.bicep \
  --parameters identityName="$IDENTITY_NAME" subjectPrefix="$SUBJECT_PREFIX" \
  --query properties.outputs.clientId.value \
  --output tsv


CLIENT_ID=$(az deployment group show \
  --resource-group "$RESOURCE_GROUP" \
  --name identity \
  --query properties.outputs.clientId.value \
  --output tsv)
TENANT_ID=$(az account show --query tenantId --output tsv)
SUBSCRIPTION_ID=$(az account show --query id --output tsv)

gh secret set AZURE_CLIENT_ID --body "$CLIENT_ID"
gh secret set AZURE_TENANT_ID --body "$TENANT_ID"
gh secret set AZURE_SUBSCRIPTION_ID --body "$SUBSCRIPTION_ID"
gh variable set AZURE_APP_NAME --body "$APP_NAME"
gh variable set AZURE_RESOURCE_GROUP --body "$RESOURCE_GROUP"
export ALERT_EMAIL=namn@example.com
gh variable set ALERT_EMAIL --body "$ALERT_EMAIL"

az deployment group create \
  --resource-group "$RESOURCE_GROUP" \
  --template-file infra/main.bicep \
  --parameters infra/dev.bicepparam \
  --query properties.outputs.appServiceUrl.value \
  --output tsv


  APP_URL=$(az deployment group show \
  --resource-group "$RESOURCE_GROUP" \
  --name main \
  --query properties.outputs.appServiceUrl.value \
  --output tsv)

gh variable set AZURE_APP_URL --body "$APP_URL"



./scripts/deploy-app-service.sh "$APP_NAME" "$RESOURCE_GROUP"
./scripts/health-check.sh $APP_URL


## TEARDOWN

for ROLE_ID in $(az role assignment list \
  --resource-group "$RESOURCE_GROUP" \
  --query "[?principalType=='ServicePrincipal'].id" \
  --output tsv | tr -d '\r'); do
  az role assignment delete --ids "$ROLE_ID"
done

az webapp delete \
  --name "$APP_NAME" \
  --resource-group "$RESOURCE_GROUP"

az appservice plan delete \
  --name "$PLAN_NAME" \
  --resource-group "$RESOURCE_GROUP" \
  --yes

az identity delete \
  --name "$IDENTITY_NAME" \
  --resource-group "$RESOURCE_GROUP"


Automatisk driftsättning (Standard)
Skapa en Pull Request (PR) mot main och säkerställ att alla automatiska tester och byggsteg (CI) blir gröna.

Merga PR:en till main.

Pipelinen bygger en ny Docker-image, taggar den med commit-SHA (samt latest), pushar den till <ACR-namn>.azurecr.io och uppdaterar applikationen i Azure.

Verifiering: Öppna https://<din-app>.azurewebsites.net/health (eller motsvarande hälsokontroll-endpoint) och kontrollera att den svarar med HTTP 200 OK samt att rätt versionsnummer/commit visas.

hur man backar till förra versionen


- var man ser loggarna

CI/CD-byggloggar
Om en driftsättning misslyckas innan den når Azure: gå till GitHub Actions / Azure DevOps Pipelines, klicka på det misslyckade körnings-ID:t och expandera det röda steget för att läsa felmeddelandet.

az monitor scheduled-query list \
  --resource-group "$RESOURCE_GROUP" \
  --query "[].{name:name, enabled:enabled, severity:severity}" \
  --output table