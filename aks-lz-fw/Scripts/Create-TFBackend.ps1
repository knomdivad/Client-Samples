# Set variables
$tenantID = "ddddd"
$mgmtSubID = "xxxxx"
$resourceGroupName = "rg-infops-prd-cc"
$storageAccountName = "stcompinfopsf6k9"
$location = "centralus"

# Connect to Azure and set the current subscription
Clear-AzContext
Connect-AzAccount -TenantId $tenantID
Set-AzContext -Subscription $mgmtSubID

# Create the resource group and storage account
New-AzResourceGroup -Name $resourceGroupName -Location $location
New-AzStorageAccount -ResourceGroupName $resourceGroupName -Name $storageAccountName -Location $location -SkuName Standard_LRS -Kind StorageV2 -EnableHttpsTrafficOnly $true -AllowBlobPublicAccess $false -AllowCrossTenantReplication $false -MinimumTlsVersion TLS1_2

# Enable the firewall by denying all traffic to the storage account using the DefaultAction parameter
# Allow Azure Services to connect to it with the Bypass parameter
Update-AzStorageAccountNetworkRuleSet -ResourceGroupName $resourceGroupName -Name $storageAccountName -DefaultAction Deny -Bypass AzureServices

# Add the current IP to the network rule
$publicIPAddress = Invoke-RestMethod http://ipinfo.io/json | Select-Object -ExpandProperty ip
Add-AzStorageAccountNetworkRule -ResourceGroupName $resourceGroupName -Name $storageAccountName -IPAddressOrRange $publicIPAddress

# Create container for TF state files
$containerName = "tfstate"
New-AzStorageContainer -Name $containerName -Context (Get-AzStorageAccount -ResourceGroupName $resourceGroupName -Name $storageAccountName).Context -Permission Blob