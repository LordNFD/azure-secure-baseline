# Bootstrap de l'état Terraform distant.
# Crée un groupe de ressources permanent et un compte de stockage durci.
# Relançable sans danger : chaque étape vérifie si l'élément existe déjà.

$ErrorActionPreference = "Stop"

# Les erreurs d'az ne lèvent pas d'exception en PowerShell 5.1, on teste le code de sortie.
function Verifier($etape) {
    if ($LASTEXITCODE -ne 0) { throw "Échec : $etape" }
}

$region       = "germanywestcentral"
$regionCourte = "gwc"
$groupe       = "rg-asb-tfstate-$regionCourte"
$conteneur    = "tfstate"
$tags         = "owner=franck", "project=azure-secure-baseline", "env=permanent", "managed_by=bootstrap"

# Suffixe stable dérivé de l'abonnement : le nom du compte doit être unique dans tout Azure.
# Seuls 5 caractères du hachage sont gardés, on ne peut pas remonter à l'ID.
$abonnement = az account show --query id -o tsv
Verifier "lecture de l'abonnement"
$octets  = [System.Text.Encoding]::UTF8.GetBytes($abonnement)
$hachage = [System.Security.Cryptography.SHA256]::Create().ComputeHash($octets)
$suffixe = ([BitConverter]::ToString($hachage) -replace "-", "").Substring(0, 5).ToLower()
$compte  = "stasbtfstate$suffixe"

Write-Host "Groupe : $groupe / Compte : $compte / Région : $region"

az group create --name $groupe --location $region --tags $tags | Out-Null
Verifier "création du groupe de ressources"

# Clé partagée désactivée : seul Entra ID donne accès à l'état.
# Pas de restriction par IP, les exécuteurs GitHub changent d'adresse (voir les limites du README).
az storage account create `
    --name $compte `
    --resource-group $groupe `
    --location $region `
    --sku Standard_LRS `
    --kind StorageV2 `
    --min-tls-version TLS1_2 `
    --https-only true `
    --allow-blob-public-access false `
    --allow-shared-key-access false `
    --tags $tags | Out-Null
Verifier "création du compte de stockage"

# Versions et suppression douce : permettent de récupérer un état écrasé par erreur.
az storage account blob-service-properties update `
    --account-name $compte `
    --resource-group $groupe `
    --enable-versioning true `
    --enable-delete-retention true --delete-retention-days 7 `
    --enable-container-delete-retention true --container-delete-retention-days 7 | Out-Null
Verifier "réglage des versions et de la suppression douce"

# Être Owner ne suffit pas : sans clé partagée, il faut un rôle sur les données.
$moi = az ad signed-in-user show --query id -o tsv
Verifier "lecture de mon identité"
$portee = az storage account show --name $compte --resource-group $groupe --query id -o tsv
Verifier "lecture du compte"

# Pas de parenthèses dans la requête : az est un .cmd, PowerShell 5.1 retire les guillemets
# des arguments sans espace et cmd.exe plante sur les parenthèses nues.
$existe = az role assignment list --assignee $moi --scope $portee --role "Storage Blob Data Contributor" --query "[0].id" -o tsv
Verifier "lecture des rôles"
if (-not $existe) {
    az role assignment create `
        --role "Storage Blob Data Contributor" `
        --assignee-object-id $moi `
        --assignee-principal-type User `
        --scope $portee | Out-Null
    Verifier "attribution du rôle"
    Write-Host "Rôle attribué. La propagation peut prendre quelques minutes."
}

# Si cette étape échoue juste après l'attribution du rôle, attendre 2 minutes et relancer le script.
az storage container create --name $conteneur --account-name $compte --auth-mode login | Out-Null
Verifier "création du conteneur (rôle pas encore propagé ?)"

# Fichier de configuration du backend, ignoré par Git. Écrit en UTF-8 sans BOM.
$dossier = Join-Path $PSScriptRoot "..\envs\demo"
New-Item -ItemType Directory -Force -Path $dossier | Out-Null
$config = @"
resource_group_name  = "$groupe"
storage_account_name = "$compte"
container_name       = "$conteneur"
key                  = "demo.tfstate"
use_azuread_auth     = true
"@
$utf8SansBom = New-Object System.Text.UTF8Encoding $false
[System.IO.File]::WriteAllText((Join-Path $dossier "backend.hcl"), $config, $utf8SansBom)

Write-Host "Terminé. Configuration écrite dans envs\demo\backend.hcl"