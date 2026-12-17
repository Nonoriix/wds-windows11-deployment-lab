<#
.SYNOPSIS
    Verifie l'etat d'un serveur WDS (service, fichier EFI, images de demarrage, espace disque, DHCP).

.DESCRIPTION
    Reprend les verifications faites pendant le lab de deploiement de Windows 11.
    Avec -Repair, copie wdsmgfw.efi s'il manque et redemarre le service WDS s'il est arrete.

.PARAMETER RemoteInstall
    Dossier RemoteInstall de WDS (par defaut C:\RemoteInstall).

.PARAMETER Repair
    Tente de corriger les problemes simples (fichier EFI manquant, service arrete).

.EXAMPLE
    .\Check-WDS.ps1
    .\Check-WDS.ps1 -RemoteInstall D:\RemoteInstall -Repair
#>
[CmdletBinding()]
param(
    [string]$RemoteInstall = "C:\RemoteInstall",
    [switch]$Repair
)

function Write-Check {
    param([bool]$Ok, [string]$Message)
    if ($Ok) { Write-Host "[OK]  $Message" -ForegroundColor Green }
    else     { Write-Host "[KO]  $Message" -ForegroundColor Red }
}

# 1. Service WDS
$svc = Get-Service -Name WDSServer -ErrorAction SilentlyContinue
$svcOk = ($null -ne $svc) -and ($svc.Status -eq 'Running')
$svcState = if ($svc) { $svc.Status } else { 'absent' }
Write-Check $svcOk "Service WDSServer : $svcState"

# 2. Fichier de demarrage UEFI (cause de l'erreur PXE-E23)
$efi = Join-Path $RemoteInstall "Boot\x64\wdsmgfw.efi"
$efiSource = "C:\Windows\System32\RemInst\boot\x64\wdsmgfw.efi"
$efiOk = Test-Path $efi
Write-Check $efiOk "Fichier $efi"
if (-not $efiOk -and $Repair) {
    if (Test-Path $efiSource) {
        Copy-Item -Path $efiSource -Destination (Split-Path $efi) -Force
        $efiOk = Test-Path $efi
        Write-Check $efiOk "  -> copie depuis $efiSource"
    } else {
        Write-Check $false "  -> source introuvable : $efiSource"
    }
}

# 3. Images de demarrage
$bootDir = Join-Path $RemoteInstall "Boot\x64\Images"
$bootImages = @(Get-ChildItem -Path $bootDir -Filter *.wim -ErrorAction SilentlyContinue)
Write-Check ($bootImages.Count -gt 0) "Images de demarrage dans $bootDir : $($bootImages.Count)"
foreach ($img in $bootImages) { Write-Host "      - $($img.Name)" }

# 4. Espace disque (l'image win11 fait environ 40 Go)
$item = Get-Item -Path $RemoteInstall -ErrorAction SilentlyContinue
if ($item) {
    $drive = Get-PSDrive -Name $item.PSDrive.Name
    $freeGb = [math]::Round($drive.Free / 1GB, 1)
    Write-Check ($freeGb -gt 10) "Espace libre sur $($drive.Name): $freeGb Go (minimum conseille : 10 Go)"
} else {
    Write-Check $false "Dossier $RemoteInstall introuvable"
}

# 5. DHCP (si DHCP et WDS sont sur la meme machine)
$dhcp = Get-Service -Name DHCPServer -ErrorAction SilentlyContinue
$dhcpOk = ($null -ne $dhcp) -and ($dhcp.Status -eq 'Running')
$dhcpState = if ($dhcp) { $dhcp.Status } else { 'absent' }
Write-Check $dhcpOk "Service DHCPServer : $dhcpState"

# 6. Reparation du service
if ($Repair -and $svc -and -not $svcOk) {
    Write-Host "Tentative de demarrage du service WDSServer..." -ForegroundColor Yellow
    try {
        Restart-Service -Name WDSServer -ErrorAction Stop
        Write-Check $true "Service WDSServer demarre"
    } catch {
        Write-Check $false "Echec du demarrage : $($_.Exception.Message)"
        Write-Host "Essayez : wdsutil /Start-Server, puis consultez le journal Systeme." -ForegroundColor Yellow
    }
}
