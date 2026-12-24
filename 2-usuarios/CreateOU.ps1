# Crea una unidad organizativa (OU) por cada valor distinto de la columna OU del CSV
param(
    [Parameter(Mandatory = $true)][string]$Source,   # Ruta al CSV
    [string]$DomainDN = (Get-ADDomain).DistinguishedName
)

$OUs = Import-Csv -Path $Source -Encoding UTF8 | Select-Object -ExpandProperty OU -Unique

foreach ($OUName in $OUs) {
    try {
        if (Get-ADOrganizationalUnit -Filter "Name -eq '$OUName'" -SearchBase $DomainDN -SearchScope OneLevel) {
            Write-Output "La OU $OUName ya existe."
        } else {
            # Sin protección contra borrado para poder limpiar el laboratorio
            New-ADOrganizationalUnit -Name $OUName -Path $DomainDN -ProtectedFromAccidentalDeletion $false -ErrorAction Stop
            Write-Output "OU $OUName creada."
        }
    } catch {
        Write-Warning "Error al crear la OU ${OUName}: $_"
    }
}
