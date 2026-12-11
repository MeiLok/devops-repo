#!/usr/bin/env bash
set -euo pipefail

export MSYS_NO_PATHCONV=1

NAME="${1:?Give the name of the web app as the first argument}"
RESOURCE_GROUP="${2:?Give the name of the resource group as the second argument}"


#PLAN_NAME=asp-waypoint-$NAME
APP_NAME=app-waypoint-$NAME

echo "==> Delete app service $APP_NAME"

az webapp delete \
  --name "$APP_NAME" \
  --resource-group "$RESOURCE_GROUP" \
  --output tsv

echo "==>query what is left in $RESOURCE_GROUP"
az resource list \
  --resource-group "$RESOURCE_GROUP" \
  --output table


  #--query "[].{Name:name, Type:type}" \ 
  #delete secret