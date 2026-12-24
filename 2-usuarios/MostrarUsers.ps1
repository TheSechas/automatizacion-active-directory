# Muestra los usuarios del dominio con su OU, sus grupos y su correo
Import-Module ActiveDirectory

$usuarios = @(Get-ADUser -Filter * -Properties MemberOf, EmailAddress)
Write-Output "Total de usuarios: $($usuarios.Count)"

$usuarios | Sort-Object SamAccountName | ForEach-Object {
    [PSCustomObject]@{
        Usuario = $_.SamAccountName
        # El DN es "CN=nombre,OU=...,DC=...": se quita la primera parte
        OU      = ($_.DistinguishedName -split ',', 2)[1]
        # De "CN=sistemas-vigo,OU=..." se queda con "sistemas-vigo"
        Grupos  = ($_.MemberOf | ForEach-Object { ($_ -split ',')[0] -replace '^CN=' }) -join ', '
        Correo  = $_.EmailAddress
    }
} | Format-Table -AutoSize
