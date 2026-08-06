#Requires -Version 7.5

[CmdletBinding()]
param(
    [string]$PackageRoot = (Split-Path -Parent $PSScriptRoot)
)

$ErrorActionPreference = 'Stop'
$utf8Strict = New-Object System.Text.UTF8Encoding($false, $true)
$utf8 = New-Object System.Text.UTF8Encoding($false)
$textExtensions = @('.md', '.json', '.csv', '.ps1')

function Get-CanonicalBytes {
    param([string]$Path)

    $bytes = [System.IO.File]::ReadAllBytes($Path)
    $name = [System.IO.Path]::GetFileName($Path)
    $extension = [System.IO.Path]::GetExtension($Path).ToLowerInvariant()
    $isText = $textExtensions -contains $extension -or $name -eq '.gitattributes'
    if (-not $isText) {
        return $bytes
    }

    $text = $utf8Strict.GetString($bytes)
    if ($text.Length -gt 0 -and $text[0] -eq [char]0xFEFF) {
        $text = $text.Substring(1)
    }
    $text = $text.Replace("`r`n", "`n").Replace("`r", "`n")
    return $utf8.GetBytes($text)
}

function Get-Sha256Hex {
    param([byte[]]$Bytes)

    $sha = [System.Security.Cryptography.SHA256]::Create()
    try {
        return ([System.BitConverter]::ToString(
            $sha.ComputeHash($Bytes)
        )).Replace('-', '').ToLowerInvariant()
    }
    finally {
        $sha.Dispose()
    }
}

function Get-PortableRelativePath {
    param(
        [string]$Root,
        [string]$FullPath
    )

    $relative = [System.IO.Path]::GetRelativePath($Root, $FullPath)
    return $relative.Replace(
        [System.IO.Path]::DirectorySeparatorChar,
        [char]'/'
    ).Replace(
        [System.IO.Path]::AltDirectorySeparatorChar,
        [char]'/'
    )
}

function Get-PlatformPath {
    param([string]$PortablePath)

    return $PortablePath.Replace(
        [char]'/', [System.IO.Path]::DirectorySeparatorChar
    )
}

$root = (Resolve-Path -LiteralPath $PackageRoot).Path
$manifestPath = Join-Path $root 'manifest.json'
$sidecarPath = Join-Path $root 'manifest.sha256'
$manifest = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json

if ($manifest.status -ne 'draft-not-deployed' -or $manifest.activation -ne 'none') {
    throw 'The draft manifest generator only accepts status=draft-not-deployed and activation=none.'
}
if (@($manifest.distributions | Where-Object { $_.active }).Count -ne 0) {
    throw 'The draft manifest generator refuses an active distribution.'
}

$paths = [string[]]@(
    Get-ChildItem -LiteralPath $root -File -Recurse -Force |
        ForEach-Object { Get-PortableRelativePath $root $_.FullName } |
        Where-Object {
            -not [string]::Equals(
                $_, 'manifest.json', [StringComparison]::Ordinal
            ) -and
            -not [string]::Equals(
                $_, 'manifest.sha256', [StringComparison]::Ordinal
            )
        }
)
[System.Array]::Sort($paths, [System.StringComparer]::Ordinal)

$entries = New-Object System.Collections.Generic.List[object]
$setBuilder = New-Object System.Text.StringBuilder
foreach ($path in $paths) {
    $filePath = Join-Path $root (Get-PlatformPath $path)
    $hex = Get-Sha256Hex (Get-CanonicalBytes $filePath)
    $entries.Add([ordered]@{
        path = $path
        sha256 = "sha256:$hex"
    })
    [void]$setBuilder.Append($hex).Append('  ').Append($path).Append("`n")
}

$manifest.integrity.artifacts = $entries.ToArray()
$setHex = Get-Sha256Hex ($utf8.GetBytes($setBuilder.ToString()))
$manifest.integrity.artifact_set_digest = "sha256:$setHex"

$json = ($manifest | ConvertTo-Json -Depth 100).Replace("`r`n", "`n") + "`n"
[System.IO.File]::WriteAllText($manifestPath, $json, $utf8)

$manifestHex = Get-Sha256Hex (Get-CanonicalBytes $manifestPath)
$sidecar = "sha256:$manifestHex  manifest.json`n"
[System.IO.File]::WriteAllText($sidecarPath, $sidecar, $utf8)

Write-Output "Draft manifest updated: $($paths.Count) payload files"
Write-Output "Artifact set: $($manifest.integrity.artifact_set_digest)"
Write-Output "Manifest: sha256:$manifestHex"
