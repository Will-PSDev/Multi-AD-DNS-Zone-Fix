
# Configure DNS routing for multiple AD domains
# Run as Administrator
param(
    [string]$domain1,
    [string]$domain2,
    [string]$dnsIP1,
    [string]$dnsIP2
)


# Check for elevated PowerShell session
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator
)

if (-not $isAdmin) {
    Write-Warning "This script must be run as Administrator."
    exit
}

$DnsRules = @(
    @{
        Domain = ".$domain1"
        DnsServer = "$dnsIP1"
    },
    @{
        Domain = ".$domain2"
        DnsServer = "$dnsIP2"
    }
)

foreach ($Rule in $DnsRules) {

    # Check whether the rule already exists
    $Existing = Get-DnsClientNrptRule |
        Where-Object { $_.Namespace -contains $Rule.Domain }

    if ($Existing) {
        Write-Host "Updating existing rule: $($Rule.Domain)"

        Set-DnsClientNrptRule `
            -Name $Existing.Name `
            -NameServers $Rule.DnsServer
    }
    else {
        Write-Host "Creating rule: $($Rule.Domain)"

        Add-DnsClientNrptRule `
            -Namespace $Rule.Domain `
            -NameServers $Rule.DnsServer
    }
}

Set-DnsClientGlobalSetting -SuffixSearchList @(
    "$domain1",
    "$domain2"
)

# Refresh DNS cache
Clear-DnsClientCache

Write-Host "`nDNS routing rules configured."
Get-DnsClientNrptRule
Get-DnsClientGlobalSetting
