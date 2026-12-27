# Configura el nombre y la red del servidor y lo promociona a controlador de dominio.
# Se ejecuta en dos fases: cambia el nombre, reinicia y continúa solo con RunOnce.
param(
    [Parameter(Mandatory = $true)][string]$Hostname,
    [Parameter(Mandatory = $true)][string]$IPAddress,
    [Parameter(Mandatory = $true)][int]$PrefixLength,
    [Parameter(Mandatory = $true)][string]$DefaultGateway,
    [Parameter(Mandatory = $true)][string]$DNSServerAddresses,
    [Parameter(Mandatory = $true)][string]$DomainName,
    [Parameter(Mandatory = $true)][string]$NetBiosName,
    [Parameter(Mandatory = $true)][ValidateSet("primary", "secondary")][string]$MachineRole,
    [Parameter(Mandatory = $true)][string]$ScriptInicio,   # Script que se relanza tras el reinicio
    [string]$InterfaceAlias = "Ethernet 2"
)

$ErrorActionPreference = "Stop"

# Fase 1: cambiar el nombre y programar la fase 2 para después del reinicio
if ($env:COMPUTERNAME -ne $Hostname) {
    $KeyPath = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\RunOnce"
    # RunOnce admite 260 caracteres como máximo: se relanza ConfigureDC01/02.ps1, que ya tiene los parámetros.
    # Las contraseñas no se guardan en el registro: se piden en la fase 2.
    $comando = "powershell.exe -NoExit -ExecutionPolicy Bypass -File `"$ScriptInicio`""
    if ($comando.Length -gt 260) {
        throw "La ruta es demasiado larga para RunOnce. Copia la carpeta a una ruta corta, como C:\AD."
    }

    New-ItemProperty -Path $KeyPath -Name JoinDomain -Value $comando -Force | Out-Null
    Rename-Computer -NewName $Hostname -Force
    Restart-Computer -Force
    exit
}

# Fase 2: pedir las credenciales
$dsrmPassword = Read-Host "Contraseña del modo de restauración (DSRM)" -AsSecureString
if ($MachineRole -eq "secondary") {
    $credential = Get-Credential -UserName "$NetBiosName\Administrator" -Message "Administrador del dominio $DomainName"
}

# Red estática (solo si la IP no está ya puesta)
if (-not (Get-NetIPAddress -IPAddress $IPAddress -ErrorAction SilentlyContinue)) {
    Set-NetIPInterface -InterfaceAlias $InterfaceAlias -Dhcp Disabled
    New-NetIPAddress -InterfaceAlias $InterfaceAlias -IPAddress $IPAddress -PrefixLength $PrefixLength -DefaultGateway $DefaultGateway | Out-Null
}
Set-DnsClientServerAddress -InterfaceAlias $InterfaceAlias -ServerAddresses $DNSServerAddresses

Install-WindowsFeature -Name AD-Domain-Services -IncludeManagementTools | Out-Null

# El servidor se reinicia solo al terminar la promoción
if ($MachineRole -eq "primary") {
    Write-Output "Creando el bosque $DomainName..."
    Install-ADDSForest -DomainName $DomainName -DomainNetbiosName $NetBiosName -InstallDns -SafeModeAdministratorPassword $dsrmPassword -Force
} else {
    Write-Output "Añadiendo este servidor como controlador de $DomainName..."
    Install-ADDSDomainController -DomainName $DomainName -Credential $credential -InstallDns -SafeModeAdministratorPassword $dsrmPassword -Force
}
