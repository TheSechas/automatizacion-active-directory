# Parámetros de DC02: segundo controlador del mismo dominio
$parametros = @{
    Hostname           = "DC02"
    IPAddress          = "172.16.100.201"
    PrefixLength       = 16
    DefaultGateway     = "172.16.100.250"
    DNSServerAddresses = "172.16.100.200"   # IP de DC01
    DomainName         = "aso.local"
    NetBiosName        = "ASO"
    MachineRole        = "secondary"
    ScriptInicio       = $PSCommandPath     # Se relanza tras el reinicio
    InterfaceAlias     = "Ethernet 2"       # Compruébalo con Get-NetAdapter
}

& "$PSScriptRoot\JoinDomain.ps1" @parametros
