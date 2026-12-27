# Parámetros de DC01: primer controlador de dominio (crea el bosque)
$parametros = @{
    Hostname           = "DC01"
    IPAddress          = "172.16.100.200"
    PrefixLength       = 16
    DefaultGateway     = "172.16.100.250"
    DNSServerAddresses = "172.16.100.200"   # Se usa a sí mismo como DNS
    DomainName         = "aso.local"
    NetBiosName        = "ASO"
    MachineRole        = "primary"
    ScriptInicio       = $PSCommandPath     # Se relanza tras el reinicio
    InterfaceAlias     = "Ethernet 2"       # Compruébalo con Get-NetAdapter
}

& "$PSScriptRoot\JoinDomain.ps1" @parametros
