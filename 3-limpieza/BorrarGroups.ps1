# Borra los grupos de las OU indicadas. Pide confirmación.
# Para ver qué borraría sin borrar nada: .\BorrarGroups.ps1 -WhatIf
[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = "High")]
param(
    [string[]]$OUs = @("ourense", "lugo", "santiago", "vigo"),
    [string]$DomainDN = (Get-ADDomain).DistinguishedName
)

foreach ($OUName in $OUs) {
    foreach ($group in Get-ADGroup -Filter * -SearchBase "OU=$OUName,$DomainDN") {
        if ($PSCmdlet.ShouldProcess($group.Name, "Borrar grupo")) {
            Remove-ADGroup -Identity $group -Confirm:$false
            Write-Output "Grupo $($group.Name) eliminado."
        }
    }
}
