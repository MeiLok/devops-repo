## Fault log
 issuer - https://token.actions.githubusercontent.com
 subject claim - repo:MeiLok@333524492/devops-repo@1401973092:ref:refs/heads/main
 audience - api://AzureADTokenExchange
 job_workflow_ref - MeiLok/devops-repo/.github/workflows/deploy-app-service-pipeline.yml@refs/heads/main
Attempting Azure CLI login by using OIDC...
Error: AADSTS700016: Application with identifier '***' was not found in the directory '***'. This can happen if the application has not been installed by the administrator of the tenant or consented to by any user in the tenant. You may have sent your authentication request to the wrong tenant. Trace ID: af7c8d83-8ef9-46c5-998d-da1fb8964700 Correlation ID: 207955b0-8ded-4615-9166-7c7b352df29a Timestamp: 2026-12-05 05:32:54Z

Error: Run the command below to authenticate interactively; additional arguments may be added as needed:
az logout
az login

Error: Login failed with Error: The process '/usr/bin/az' failed with exit code 1. Double check if the 'auth-type' is correct. Refer to https://github.com/Azure/login#readme for more information.


## Timeline
* **Förändring (`[ange tidpunkt]`):** Pipeline/workflow (`deploy-app-service-pipeline.yml` på `main`) eller Azure AD/Entra-konfiguration/secret ändrades.
* **Användare påverkade (`2026-12-05 05:32:54Z`):** Deploymenten till App Service kunde inte genomföras (nya ändringar/releaser nådde inte ut till användarna).
* **Upptäckt och hur (`[ange tidpunkt]`):** Upptäcktes via misslyckat jobb (`Deploy` / `Log In to Azure` failed in 9s) i GitHub Actions.
* **Mildrad (`[ange tidpunkt]`):** `[Fyll i t.ex. rollback av workflow/variabler eller manuell driftåtgärd]`.
* **Åtgärdad (`[ange tidpunkt]`):** `[Fyll i när korrekt client/tenant ID och federated credential var på plats och pipeline gick grönt]`.

## Cause
* **Vad som triggade det:** `azure/login@v3` försökte logga in mot Azure med OIDC, och Microsoft Entra ID avvisade förfrågan med `AADSTS700016` (applikationen hittades inte i den angivna katalogen/tenanten, ofta på grund av fel `AZURE_CLIENT_ID`, `AZURE_TENANT_ID` eller att appen/service principalen inte finns/är consentad i rätt tenant).
* **Vad i systemet som släppte igenom det:** GitHub Actions-workflowet validerade inte att rätt tenant/client-ID och federated identity credential matchade målmiljön innan `azure/login@v3` kördes.
* **Loggrad eller mätning som visade det:** `Error: AADSTS700016: Application with identifier '***' was not found in the directory '***'. ... Trace ID: af7c8d83-8ef9-46c5-998d-da1fb8964700 Correlation ID: 207955b0-8ded-4615-9166-7c7b352df29a Timestamp: 2026-12-05 05:32:54Z`

## What I am doing about it
* **Verifiera och korrigera `AZURE_CLIENT_ID`, `AZURE_TENANT_ID` och `AZURE_SUBSCRIPTION_ID` (samt federated credentials i Entra ID):** `[Ange status: Klar / Pågår / Planerad till datum]`.
* **Lägga till förkontroll / miljöskydd (GitHub Environments) för deployment-variabler:** `[Ange status: Klar / Pågår / Planerad till datum]`.
* **Lägga till larm/notis vid misslyckad `Deploy`-workflow:** `[Ange status: Klar / Pågår / Planerad till datum]`.

## AI support
* **Vad jag frågade:** Bad om hjälp att hitta felet i GitHub Actions-loggen och fylla i postmortem-mallen på svenska.
* **Vad som hjälpte:** Snabb identifiering av `AADSTS700016`-felet i `Log In to Azure` (OIDC mot Azure) och en färdig ifyllning av mallen.
* **Vad den fick fel:** `[Fyll i om något antogs fel, t.ex. tider eller vad som faktiskt orsakade fel ID]`.