# Manifest.json を id 順にソートする
param (
    [Parameter(Mandatory = $true)]
    [string]$InputFile,
    [string]$OutputFile
)

Set-StrictMode -Version Latest

if (-not $OutputFile) {
    $OutputFile = $InputFile
}

function Sort-PackageProperty {
    param (
        [Parameter(Mandatory = $true)]
        [PSCustomObject]$Package
    )

    $propertyOrder = @(
        "id"
        "source"
        "description"
        "disabled"
        "pin"
        "skip_install"
        "option"
        "device"
    )

    $formatted = [PSCustomObject]@{}

    foreach ($propertyName in $propertyOrder) {
        if ($null -ne $Package.PSObject.Properties[$propertyName]) {
            $formatted | Add-Member -MemberType NoteProperty -Name $propertyName -Value $Package.$propertyName
        }
    }

    $formatted
}

$manifest = Get-Content $InputFile -Raw -Encoding UTF8 | ConvertFrom-Json
$manifest.packages = $manifest.packages | ForEach-Object { Sort-PackageProperty $_ } | Sort-Object id
$manifest | ConvertTo-Json -Depth 10 | Out-File $OutputFile -Encoding UTF8
