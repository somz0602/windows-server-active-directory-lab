[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [SecureString]$DefaultPassword,
    [string]$CsvPath = "C:\Lab\data\users.csv"
)

Import-Module ActiveDirectory

$rootDN = (Get-ADDomain).DistinguishedName
$somilaDN = "OU=Somila,$rootDN"

$ous = @(
    @{ Name = "Somila";       Path = $rootDN },
    @{ Name = "Users";        Path = $somilaDN },
    @{ Name = "Groups";       Path = $somilaDN },
    @{ Name = "Computers";    Path = $somilaDN },
    @{ Name = "IT";           Path = "OU=Users,$somilaDN" },
    @{ Name = "HR";           Path = "OU=Users,$somilaDN" },
    @{ Name = "Finance";      Path = "OU=Users,$somilaDN" },
    @{ Name = "Workstations"; Path = "OU=Computers,$somilaDN" },
    @{ Name = "Servers";      Path = "OU=Computers,$somilaDN" }
)

foreach ($ou in $ous) {
    $targetDN = "OU=$($ou.Name),$($ou.Path)"
    if (-not (Get-ADOrganizationalUnit -Filter "DistinguishedName -eq '$targetDN'" -ErrorAction SilentlyContinue)) {
        New-ADOrganizationalUnit -Name $ou.Name -Path $ou.Path -ProtectedFromAccidentalDeletion $true
        Write-Host "Created OU: $targetDN"
    }
}

$groups = @(
    @{ Name = "SG-IT-Support";    Path = "OU=Groups,$somilaDN" },
    @{ Name = "SG-HR-Users";      Path = "OU=Groups,$somilaDN" },
    @{ Name = "SG-Finance-Users"; Path = "OU=Groups,$somilaDN" }
)

foreach ($grp in $groups) {
    if (-not (Get-ADGroup -Filter "Name -eq '$($grp.Name)'" -ErrorAction SilentlyContinue)) {
        New-ADGroup -Name $grp.Name -GroupScope Global -GroupCategory Security -Path $grp.Path
        Write-Host "Created Group: $($grp.Name)"
    }
}

$users = Import-Csv -Path $CsvPath
foreach ($u in $users) {
    $sam = ($u.FirstName.Substring(0,1) + $u.LastName).ToLower()
    $upn = "$sam@somila.local"
    $targetOU = "$($u.OU),OU=Users,$somilaDN"

    if (-not (Get-ADUser -Filter "SamAccountName -eq '$sam'" -ErrorAction SilentlyContinue)) {
        New-ADUser `
            -Name "$($u.FirstName) $($u.LastName)" `
            -GivenName $u.FirstName `
            -Surname $u.LastName `
            -SamAccountName $sam `
            -UserPrincipalName $upn `
            -Department $u.Department `
            -Title $u.Title `
            -Path $targetOU `
            -AccountPassword $DefaultPassword `
            -Enabled $true `
            -ChangePasswordAtLogon $true
        Write-Host "Created User: $sam ($upn)"
    }

    $groupName = switch ($u.Department) {
        "IT"      { "SG-IT-Support" }
        "HR"      { "SG-HR-Users" }
        "Finance" { "SG-Finance-Users" }
    }
    if ($groupName) {
        Add-ADGroupMember -Identity $groupName -Members $sam -ErrorAction SilentlyContinue
    }
}
