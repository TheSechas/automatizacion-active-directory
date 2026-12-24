# Crea los grupos de cada OU con el formato grupo-ou (por ejemplo, sistemas-vigo)
param(
    [Parameter(Mandatory = $true)][string]$Source,   # Ruta al CSV
    [string]$DomainDN = (Get-ADDomain).DistinguishedName
)

$parejas = Import-Csv -Path $Source -Encoding UTF8 | Select-Object OU, group -Unique

foreach ($pareja in $parejas) {
    # El nombre lleva la OU porque el SamAccountName es único en todo el dominio
    $groupName = "$($pareja.group)-$($pareja.OU)"
    $ouPath = "OU=$($pareja.OU),$DomainDN"

    try {
        if (Get-ADGroup -Filter "SamAccountName -eq '$groupName'") {
            Write-Output "El grupo $groupName ya existe."
        } else {
            New-ADGroup -Name $groupName -SamAccountName $groupName -GroupCategory Security -GroupScope Global -Path $ouPath -ErrorAction Stop
            Write-Output "Grupo $groupName creado."
        }
    } catch {
        Write-Warning "Error al crear el grupo ${groupName}: $_"
    }
}
