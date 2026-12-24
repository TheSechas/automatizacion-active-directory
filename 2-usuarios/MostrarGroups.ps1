# Muestra los grupos que hay en cada OU
Import-Module ActiveDirectory

$resultado = foreach ($ou in Get-ADOrganizationalUnit -Filter *) {
    foreach ($grupo in Get-ADGroup -Filter * -SearchBase $ou.DistinguishedName -SearchScope OneLevel) {
        [PSCustomObject]@{
            OU    = $ou.Name
            Grupo = $grupo.Name
        }
    }
}

if ($resultado) {
    $resultado | Sort-Object OU, Grupo | Format-Table -AutoSize
} else {
    Write-Output "No se encontraron grupos en las OU."
}
