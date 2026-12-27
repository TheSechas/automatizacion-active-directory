# Crea los usuarios del CSV en su OU y los añade a su grupo
param(
    [Parameter(Mandatory = $true)][string]$Source,   # Ruta al CSV
    [Parameter(Mandatory = $true)][securestring]$InitialPassword,   # Se pide al ejecutar
    [string]$DomainDN = (Get-ADDomain).DistinguishedName
)

$creados = 0
$saltados = 0
$errores = 0
$vistos = @{}
$dominio = (Get-ADDomain).DNSRoot

foreach ($user in Import-Csv -Path $Source -Encoding UTF8) {
    # Nombre de usuario: nombre.apellido
    # Si se repite, se numera: ana.lopez, ana.lopez2, ana.lopez3
    $base = "$($user.firstname).$($user.lastname)".ToLower()
    $nombre = "$($user.firstname) $($user.lastname)"

    # Máximo 20 caracteres: se corta a 18 para dejar sitio al número
    if ($base.Length -gt 18) { $base = $base.Substring(0, 18) }

    $vistos[$base]++
    $n = $vistos[$base]
    if ($n -gt 1) {
        $username = "$base$n"
        $nombre = "$nombre $n"
    } else {
        $username = $base
    }
    $groupName = "$($user.group)-$($user.OU)"

    try {
        if (Get-ADUser -Filter "SamAccountName -eq '$username'") {
            Write-Output "El usuario $username ya existe. Saltando."
            $saltados++
            continue
        }

        $datos = @{
            Name                  = $nombre
            GivenName             = $user.firstname
            Surname               = $user.lastname
            SamAccountName        = $username
            UserPrincipalName     = "$username@$dominio"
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
