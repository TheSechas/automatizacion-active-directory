# Crea los usuarios del CSV en su OU y los añade a su grupo
param(
    [Parameter(Mandatory = $true)][string]$Source,   # Ruta al CSV
    [Parameter(Mandatory = $true)][securestring]$InitialPassword,   # Se pide al ejecutar
    [string]$DomainDN = (Get-ADDomain).DistinguishedName
)

$creados = 0
$saltados = 0
$errores = 0

foreach ($user in Import-Csv -Path $Source -Encoding UTF8) {
    # Nombre de usuario: nombre.apellido
    # PENDIENTE: si dos personas se llaman igual, la segunda se salta (ver README)
    $username = "$($user.firstname).$($user.lastname)".ToLower()
    $groupName = "$($user.group)-$($user.OU)"

    try {
        if (Get-ADUser -Filter "SamAccountName -eq '$username'") {
            Write-Output "El usuario $username ya existe. Saltando."
            $saltados++
            continue
        }

        $datos = @{
            Name                  = "$($user.firstname) $($user.lastname)"
            GivenName             = $user.firstname
            Surname               = $user.lastname
            SamAccountName        = $username
            UserPrincipalName     = $user.email
            EmailAddress          = $user.email
            Path                  = "OU=$($user.OU),$DomainDN"
            AccountPassword       = $InitialPassword
            ChangePasswordAtLogon = $true
            Enabled               = $true
        }
        New-ADUser @datos -ErrorAction Stop
        $creados++
        Add-ADGroupMember -Identity $groupName -Members $username -ErrorAction Stop
        Write-Output "Usuario $username creado y añadido a $groupName."
    } catch {
        Write-Warning "Error con el usuario ${username}: $_"
        $errores++
    }
}

Write-Output "Creados: $creados | Saltados: $saltados | Errores: $errores"
