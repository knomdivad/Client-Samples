# Recommended Tools for Workstation Configuration

## Windows Workstations
Recommended you use `WSL` for a Windows Workstation as this helps keeping configurations sharable for those using Linux / Mac

* https://learn.microsoft.com/en-us/windows/wsl/

### Command Line Options

    * PowerShell v7 (Core)
    * WSL

| Requirement   | Install       |
| ------------- | ------------- |
| `az cli`      | `winget install --exact --id Microsoft.AzureCLI` |
| `Terraform`   | `winget install --id=Hashicorp.Terraform  -e` |
| `TerrGrunt`   | `winget install --id=Gruntwork.Terragrunt -e` |


## Tooling

[Azure CLI](https://learn.microsoft.com/en-us/cli/azure/install-azure-cli-linux?pivots=apt)

[AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html)

[PowerShell Core](https://learn.microsoft.com/en-us/powershell/scripting/install/install-debian?view=powershell-7.3)

[Github Desktop](https://docs.github.com/en/desktop/installing-and-configuring-github-desktop/)

[Azure Storage Explorer](https://azure.microsoft.com/en-us/products/storage/storage-explorer)

[Windows Terminal App](https://apps.microsoft.com/detail/9n0dx20hk701?hl=en-US&gl=US)

[Visual Studio Code](https://code.visualstudio.com/)

 ### VSCode Exentions
See `vscode-extensions.txt` for full list and can be installed with
 ```
 xargs -n1 code --install-extension < vscode-extensions.txt
 ```
---
 * Open In New Window
 * Prettify JSON
 * Vscode-icons
 * YAML - Redhat one
 * Jinja
 * TODO Tree
 * Atlassian JIRA
 * Git Blame