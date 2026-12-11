# Incident report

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

- **[datum/tid, fyll i]**: Ändring som troligen utlöste felet, till exempel ändrade secrets, ny/ändrad app registration eller ändrad workflow `deploy-app-service-pipeline.yml`. *(Syns inte i loggen, fyll i själv.)*
- **2026-12-05 05:32:54Z**: Deploy-jobbet misslyckas vid steget "Log In to Azure" efter 5 s (jobbet totalt 9 s). Stegen "Deploy to App Service" och "Run the Smoke Test" hoppas över. "Build and Test" lyckades.
- **[tid, fyll i]**: Upptäckt, och hur (t.ex. misslyckad körning i Actions, notis, kollega).
- **[tid, fyll i]**: Åtgärdat/mildrat, om något (t.ex. manuell deploy).
- **[tid, fyll i]**: Rotorsak åtgärdad.
- **Påverkan på användare:** [fyll i]. Inget i loggen tyder på att något gick ut i produktion, eftersom deploy-steget aldrig kördes, så den körda versionen var oförändrad.

## Cause

**Utlösare:** Azure-inloggningen via OIDC avvisades eftersom appen med det angivna client ID inte finns i den angivna tenanten.

**Vad släppte igenom det:** Pipelinen validerar inte Azure-konfigurationen (client ID, tenant ID, subscription ID) före deploy, och det finns ingen kontroll eller varning när en app registration ändras eller tas bort. Felet upptäcks först när deploy körs.

**Loggrad som visar det** (rad 24):

```text
Error: AADSTS700016: Application with identifier '***' was not found in the directory '***'. ... You may have sent your authentication request to the wrong tenant.
```

Följt av rad 30:

```text
Error: Login failed with Error: The process '/usr/bin/az' failed with exit code 1.
```

## What I am doing about it

- [ ] Verifiera att `AZURE_CLIENT_ID`, `AZURE_TENANT_ID` och `AZURE_SUBSCRIPTION_ID` är rätta och hör ihop med samma app registration. *(Status: [klart/datum])*
- [ ] Kontrollera att app registration/service principal finns i rätt tenant. *(Status: [ ])*
- [ ] Kontrollera att federated credential matchar subject claim från loggen (`repo:MeiLok@333524492/devops-repo@1401973092:ref:refs/heads/main`), issuer `https://token.actions.githubusercontent.com` och audience `api://AzureADTokenExchange`. *(Status: [ ])*
- [ ] Kontrollera att workflowen har `permissions: id-token: write` och `contents: read`. *(Status: [ ])*
- [ ] Lägg till ett tidigt verifieringssteg eller en schemalagd körning som kör `azure/login`, så att trasig konfiguration upptäcks före en riktig deploy. *(Status: [planerat till datum])*
- [ ] Dokumentera var Azure-identiteten är konfigurerad och vem som äger den. *(Status: [ ])*

## AI support

- **Vad jag frågade:** Varför Deploy-jobbet misslyckades, utifrån en skärmbild av loggen, och hjälp att fylla i incident report.
- **Vad som hjälpte:** Tolkningen av AADSTS700016 som fel client ID/tenant, och observationen att subject claim har ID-format, vilket kan ge ett följdfel.
- **Vad den hade fel eller inte kunde veta:** Den kunde inte se de maskerade värdena (`***`) och kan därför inte avgöra vilket av client ID/tenant som är fel. Tider, upptäckt och faktisk påverkan måste fyllas i manuellt. **[Lägg till om något visar sig vara fel.]**
