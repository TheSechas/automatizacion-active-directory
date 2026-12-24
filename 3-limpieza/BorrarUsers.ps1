# Borra los usuarios de las OU indicadas. Pide confirmación.
# Para ver qué borraría sin borrar nada: .\BorrarUsers.ps1 -WhatIf
[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = "High")]
param(
    [string[]]$OUs = @("ourense", "lugo", "santiago", "vigo"),
    [string]$DomainDN = (Get-ADDomain).DistinguishedName
)

foreach ($OUName in $OUs) {
    foreach ($user in Get-ADUser -Filter * -SearchBase "OU=$OUName,$DomainDN") {
        if ($PSCmdlet.ShouldProcess($user.SamAccountName, "Borrar usuario")) {
            Remove-ADUser -Identity $user -Confirm:$false
            Write-Output "Usuario $($user.SamAccountName) eliminado."
        }
    }
}
