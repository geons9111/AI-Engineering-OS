#Requires -Version 7.5

[CmdletBinding()]
param(
    [string]$PackageRoot = (Split-Path -Parent $PSScriptRoot),
    [ValidatePattern('^sha256:[a-f0-9]{64}$')]
    [string]$ExpectedManifestSha256,
    [switch]$RequireExternalPin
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
        return ([System.BitConverter]::ToString($sha.ComputeHash($Bytes))).Replace('-', '').ToLowerInvariant()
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
$digestPath = Join-Path $root 'manifest.sha256'
$manifestSchemaPath = Join-Path (Join-Path $root 'schemas') 'package-manifest.schema.json'
$manifestText = Get-Content -LiteralPath $manifestPath -Raw
$errors = New-Object System.Collections.Generic.List[string]

if (-not (Get-Command Test-Json -ErrorAction SilentlyContinue)) {
    $errors.Add('Test-Json is required for manifest schema validation.')
}
elseif (-not (
    $manifestText |
        Test-Json -SchemaFile $manifestSchemaPath -ErrorAction SilentlyContinue
)) {
    $errors.Add('Manifest schema validation failed.')
}
$manifest = $manifestText | ConvertFrom-Json

if ($manifest.integrity.canonicalization_id -ne 'aieng-text-v1') {
    $errors.Add('Unsupported canonicalization_id.')
}

if ($manifest.status -ne 'deployed') {
    if ($manifest.activation -ne 'none') {
        $errors.Add('A non-deployed package must use activation=none.')
    }
    foreach ($distribution in $manifest.distributions) {
        if ($distribution.active) {
            $errors.Add("Inactive package has active distribution: $($distribution.platform)")
        }
    }
}

$listed = [Collections.Generic.Dictionary[string, string]]::new(
    [StringComparer]::Ordinal
)
foreach ($artifact in $manifest.integrity.artifacts) {
    if ($listed.ContainsKey([string]$artifact.path)) {
        $errors.Add("Duplicate manifest path: $($artifact.path)")
    }
    else {
        $listed.Add([string]$artifact.path, [string]$artifact.sha256)
    }
}

$actualPaths = [string[]]@(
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
$actualSet = [Collections.Generic.HashSet[string]]::new(
    $actualPaths,
    [StringComparer]::Ordinal
)

foreach ($path in $actualPaths) {
    if (-not $listed.ContainsKey($path)) {
        $errors.Add("Unlisted package file: $path")
    }
}
foreach ($path in $listed.Keys) {
    if (-not $actualSet.Contains($path)) {
        $errors.Add("Manifest path is missing: $path")
    }
}
foreach ($path in $manifest.normative_documents) {
    if (-not $listed.ContainsKey([string]$path)) {
        $errors.Add("Normative document is absent from integrity.artifacts: $path")
    }
}
foreach ($distribution in $manifest.distributions) {
    $distributionPath = ([string]$distribution.path).TrimEnd('/')
    $distributionPrefix = "$distributionPath/"
    $matched = $listed.ContainsKey($distributionPath)
    if (-not $matched) {
        foreach ($path in $listed.Keys) {
            if ($path.StartsWith($distributionPrefix, [StringComparison]::Ordinal)) {
                $matched = $true
                break
            }
        }
    }
    if (-not $matched) {
        $errors.Add(
            "Distribution path has no payload artifact: $($distribution.path)"
        )
    }
}

if ($errors.Count -gt 0) {
    $errors | ForEach-Object { Write-Error $_ }
    exit 1
}

$paths = [string[]]@($listed.Keys)
[System.Array]::Sort($paths, [System.StringComparer]::Ordinal)
$setBuilder = New-Object System.Text.StringBuilder
foreach ($path in $paths) {
    $filePath = Join-Path $root (Get-PlatformPath $path)
    if (-not (Test-Path -LiteralPath $filePath -PathType Leaf)) {
        continue
    }
    $hex = Get-Sha256Hex (Get-CanonicalBytes $filePath)
    $expected = "sha256:$hex"
    if (-not [string]::Equals(
        $expected,
        $listed[$path],
        [StringComparison]::Ordinal
    )) {
        $errors.Add("Digest mismatch: $path")
    }
    [void]$setBuilder.Append($hex).Append('  ').Append($path).Append("`n")
}

$setHex = Get-Sha256Hex ($utf8.GetBytes($setBuilder.ToString()))
if (-not [string]::Equals(
    "sha256:$setHex",
    [string]$manifest.integrity.artifact_set_digest,
    [StringComparison]::Ordinal
)) {
    $errors.Add('Artifact-set digest mismatch.')
}

$manifestHex = Get-Sha256Hex (Get-CanonicalBytes $manifestPath)
$digestText = (Get-Content -LiteralPath $digestPath -Raw).Trim()
if (-not [string]::Equals(
    $digestText,
    "sha256:$manifestHex  manifest.json",
    [StringComparison]::Ordinal
)) {
    $errors.Add('Detached manifest digest mismatch.')
}
if ($ExpectedManifestSha256) {
    if (-not [string]::Equals(
        $ExpectedManifestSha256,
        "sha256:$manifestHex",
        [StringComparison]::Ordinal
    )) {
        $errors.Add('External manifest pin mismatch.')
    }
}
elseif ($RequireExternalPin) {
    $errors.Add('An external manifest pin is required but was not provided.')
}

if ($errors.Count -gt 0) {
    $errors | ForEach-Object { Write-Error $_ }
    exit 1
}

Write-Output "Package integrity OK: $($paths.Count) payload files"
Write-Output "Artifact set: sha256:$setHex"
Write-Output "Manifest: sha256:$manifestHex"
if ($ExpectedManifestSha256) {
    Write-Output 'External manifest pin: verified'
}
else {
    Write-Warning 'External manifest pin was not checked; this proves local consistency only.'
}
