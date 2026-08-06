#Requires -Version 7.5

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$ProjectProfile,

    [Parameter(Mandatory = $true)]
    [string]$TaskContract,

    [Parameter(Mandatory = $true)]
    [string]$DetailedReview,

    [Parameter(Mandatory = $true)]
    [string]$FinalEvaluation,

    [Parameter(Mandatory = $true)]
    [string]$ApprovalRecord,

    [Parameter(Mandatory = $true)]
    [ValidatePattern('^sha256:[a-f0-9]{64}$')]
    [string]$ExpectedManifestSha256,

    [Parameter(Mandatory = $true)]
    [ValidatePattern('^sha256:[a-f0-9]{64}$')]
    [string]$ExpectedProjectProfileSha256,

    [Parameter(Mandatory = $true)]
    [ValidatePattern('^sha256:[a-f0-9]{64}$')]
    [string]$ExpectedTaskContractSha256,

    [Parameter(Mandatory = $true)]
    [ValidatePattern('^sha256:[a-f0-9]{64}$')]
    [string]$ExpectedDetailedReviewSha256,

    [Parameter(Mandatory = $true)]
    [ValidatePattern('^sha256:[a-f0-9]{64}$')]
    [string]$ExpectedFinalEvaluationSha256,

    [Parameter(Mandatory = $true)]
    [ValidatePattern('^sha256:[a-f0-9]{64}$')]
    [string]$ExpectedApprovalRecordSha256,

    [Parameter(Mandatory = $true)]
    [ValidatePattern('^sha256:[a-f0-9]{64}$')]
    [string]$ExpectedHumanAuthoritySourceSha256,

    [Parameter(Mandatory = $true)]
    [ValidatePattern('^sha256:[a-f0-9]{64}$')]
    [string]$ExpectedAttestationPolicySourceSha256,

    [Parameter(Mandatory = $true)]
    [ValidateNotNullOrEmpty()]
    [string]$AttestationVerificationRef,

    [string]$PackageRoot = (Split-Path -Parent $PSScriptRoot),

    [Parameter(Mandatory = $true)]
    [ValidatePattern('^[0-9]{4}-(?:0[1-9]|1[0-2])-(?:0[1-9]|[12][0-9]|3[01])T(?:[01][0-9]|2[0-3]):[0-5][0-9]:[0-5][0-9](?:\.[0-9]{1,7})?(?:Z|[+-](?:0[0-9]|1[0-4]):[0-5][0-9])$')]
    [string]$EvaluationTime
)

$ErrorActionPreference = 'Stop'
$convertFromJsonCommand = Get-Command ConvertFrom-Json
if ($convertFromJsonCommand.Parameters.ContainsKey('DateKind')) {
    $PSDefaultParameterValues['ConvertFrom-Json:DateKind'] = 'String'
}
$errors = New-Object System.Collections.Generic.List[string]
$utf8Strict = New-Object System.Text.UTF8Encoding($false, $true)
$utf8 = New-Object System.Text.UTF8Encoding($false)

function Get-CanonicalTextSha256 {
    param([string]$Path)

    $text = $utf8Strict.GetString([System.IO.File]::ReadAllBytes($Path))
    if ($text.Length -gt 0 -and $text[0] -eq [char]0xFEFF) {
        $text = $text.Substring(1)
    }
    $text = $text.Replace("`r`n", "`n").Replace("`r", "`n")
    $sha = [System.Security.Cryptography.SHA256]::Create()
    try {
        $hex = ([System.BitConverter]::ToString(
            $sha.ComputeHash($utf8.GetBytes($text))
        )).Replace('-', '').ToLowerInvariant()
        return "sha256:$hex"
    }
    finally {
        $sha.Dispose()
    }
}

function Read-Contract {
    param(
        [string]$Kind,
        [string]$Path
    )

    $schemaPath = Join-Path (Join-Path $PackageRoot 'schemas') "$Kind.schema.json"
    $text = Get-Content -LiteralPath $Path -Raw
    $schemaValid = $text |
        Test-Json -SchemaFile $schemaPath -ErrorAction SilentlyContinue
    if (-not $schemaValid) {
        $errors.Add("Schema validation failed: $Kind - $Path")
    }
    return $text | ConvertFrom-Json
}

function Assert-Equal {
    param(
        [string]$Label,
        $Actual,
        $Expected
    )

    if (-not [string]::Equals(
        [string]$Actual,
        [string]$Expected,
        [StringComparison]::Ordinal
    )) {
        $errors.Add("$Label mismatch: actual='$Actual', expected='$Expected'.")
    }
}

function Test-OrdinalContains {
    param(
        [object[]]$Values,
        [string]$Expected
    )

    foreach ($value in $Values) {
        if ([string]::Equals(
            [string]$value,
            $Expected,
            [StringComparison]::Ordinal
        )) {
            return $true
        }
    }
    return $false
}

function Test-ConcreteRegistryValue {
    param(
        [string]$Label,
        [string]$Value
    )

    $placeholderPattern = (
        'unconfigured|unverified|unpinned|template|placeholder|sample|example|' +
        'dummy|tbd|todo|changeme|replace(?:[-_ ]me| +with)'
    )
    if ([string]::IsNullOrWhiteSpace($Value)) {
        $errors.Add("$Label is empty.")
        return $false
    }
    if ([regex]::IsMatch($Value, $placeholderPattern, [Text.RegularExpressions.RegexOptions]::IgnoreCase)) {
        $errors.Add("$Label contains a placeholder token: $Value")
        return $false
    }
    return $true
}

function Convert-Rfc3339Time {
    param(
        [string]$Label,
        [string]$Value
    )

    $normalized = if ($Value.EndsWith('Z', [StringComparison]::Ordinal)) {
        $Value.Substring(0, $Value.Length - 1) + '+00:00'
    }
    else {
        $Value
    }
    $parsed = [datetimeoffset]::MinValue
    $formats = [string[]]@(
        "yyyy-MM-dd'T'HH:mm:sszzz",
        "yyyy-MM-dd'T'HH:mm:ss.FFFFFFFzzz"
    )
    if (-not [datetimeoffset]::TryParseExact(
        $normalized,
        $formats,
        [Globalization.CultureInfo]::InvariantCulture,
        [Globalization.DateTimeStyles]::None,
        [ref]$parsed
    )) {
        $errors.Add(
            "$Label must be an RFC 3339 timestamp with an explicit offset: $Value"
        )
        return $null
    }
    return $parsed.ToUniversalTime()
}

function Resolve-ProfileRelativeFile {
    param(
        [string]$Label,
        [string]$RelativePath,
        [string]$ProfileDirectory
    )

    $platformPath = $RelativePath.Replace(
        [char]'/', [System.IO.Path]::DirectorySeparatorChar
    )
    $resolved = [System.IO.Path]::GetFullPath(
        (Join-Path $ProfileDirectory $platformPath)
    )
    $relative = [System.IO.Path]::GetRelativePath($ProfileDirectory, $resolved)
    if ($relative -eq '..' -or
        $relative.StartsWith(
            "..$([System.IO.Path]::DirectorySeparatorChar)",
            [StringComparison]::Ordinal
        ) -or
        [System.IO.Path]::IsPathRooted($relative)) {
        $errors.Add("$Label escapes the project-profile directory: $RelativePath")
        return $null
    }
    $current = $ProfileDirectory
    $rootItem = Get-Item -LiteralPath $current -Force
    if (($rootItem.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -or
        -not [string]::IsNullOrEmpty([string]$rootItem.LinkType)) {
        $errors.Add("$Label uses a reparse-point profile directory: $current")
        return $null
    }
    $segments = $relative.Split(
        [char[]]@(
            [System.IO.Path]::DirectorySeparatorChar,
            [System.IO.Path]::AltDirectorySeparatorChar
        ),
        [StringSplitOptions]::RemoveEmptyEntries
    )
    foreach ($segment in $segments) {
        $current = Join-Path $current $segment
        if (-not (Test-Path -LiteralPath $current)) {
            break
        }
        $item = Get-Item -LiteralPath $current -Force
        if (($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -or
            -not [string]::IsNullOrEmpty([string]$item.LinkType)) {
            $errors.Add("$Label traverses a reparse point: $current")
            return $null
        }
    }
    if (-not (Test-Path -LiteralPath $resolved -PathType Leaf)) {
        $errors.Add("$Label is missing: $resolved")
        return $null
    }
    return $resolved
}

function Assert-ProfileFileDigest {
    param(
        [string]$Label,
        [string]$RelativePath,
        [string]$ExpectedSha256,
        [string]$ProfileDirectory
    )

    $resolved = Resolve-ProfileRelativeFile $Label $RelativePath $ProfileDirectory
    if ($null -ne $resolved) {
        Assert-Equal "$Label digest" (
            Get-CanonicalTextSha256 $resolved
        ) $ExpectedSha256
    }
}

function Assert-TargetEqual {
    param(
        [string]$Label,
        $Actual,
        $Expected
    )

    foreach ($field in @(
        'project_id',
        'task_id',
        'revision',
        'artifact_set_digest',
        'core_manifest_sha256'
    )) {
        Assert-Equal "$Label.$field" $Actual.$field $Expected.$field
    }
}

if (-not (Get-Command Test-Json -ErrorAction SilentlyContinue)) {
    throw 'Test-Json is required for approval-chain validation.'
}

$runner = (Get-Process -Id $PID).Path
$packageOutput = & $runner -NoProfile -NonInteractive -File `
    (Join-Path $PSScriptRoot 'verify-package.ps1') `
    -PackageRoot $PackageRoot `
    -ExpectedManifestSha256 $ExpectedManifestSha256 `
    -RequireExternalPin 2>&1
if ($LASTEXITCODE -ne 0) {
    $errors.Add("Package verification failed: $($packageOutput -join ' ')")
}

$contracts = @(
    @{ Kind = 'project-profile'; Path = $ProjectProfile },
    @{ Kind = 'task-contract'; Path = $TaskContract },
    @{ Kind = 'review-record'; Path = $DetailedReview },
    @{ Kind = 'review-record'; Path = $FinalEvaluation },
    @{ Kind = 'approval-record'; Path = $ApprovalRecord }
)
foreach ($contract in $contracts) {
    $output = & $runner -NoProfile -NonInteractive -File `
        (Join-Path $PSScriptRoot 'verify-contract.ps1') `
        -Kind $contract.Kind `
        -Path $contract.Path `
        -PackageRoot $PackageRoot 2>&1
    if ($LASTEXITCODE -ne 0) {
        $errors.Add(
            "Contract verification failed: $($contract.Kind) $($contract.Path): " +
            ($output -join ' ')
        )
    }
}

$profile = Read-Contract 'project-profile' $ProjectProfile
$task = Read-Contract 'task-contract' $TaskContract
$detailed = Read-Contract 'review-record' $DetailedReview
$final = Read-Contract 'review-record' $FinalEvaluation
$approval = Read-Contract 'approval-record' $ApprovalRecord
$manifest = Get-Content -LiteralPath (Join-Path $PackageRoot 'manifest.json') -Raw |
    ConvertFrom-Json
$evaluationInstant = Convert-Rfc3339Time '-EvaluationTime' $EvaluationTime

Assert-Equal 'Project profile external pin' `
    (Get-CanonicalTextSha256 $ProjectProfile) `
    $ExpectedProjectProfileSha256
Assert-Equal 'Task contract external pin' `
    (Get-CanonicalTextSha256 $TaskContract) `
    $ExpectedTaskContractSha256
Assert-Equal 'Detailed review external pin' `
    (Get-CanonicalTextSha256 $DetailedReview) `
    $ExpectedDetailedReviewSha256
Assert-Equal 'Final evaluation external pin' `
    (Get-CanonicalTextSha256 $FinalEvaluation) `
    $ExpectedFinalEvaluationSha256
Assert-Equal 'Approval record external pin' `
    (Get-CanonicalTextSha256 $ApprovalRecord) `
    $ExpectedApprovalRecordSha256
Assert-Equal 'Attestation verification reference' `
    $AttestationVerificationRef `
    $profile.control_plane.attestation_verification_ref
[void](Test-ConcreteRegistryValue `
    'Attestation verification reference' `
    $AttestationVerificationRef)

$profileDirectory = [System.IO.Path]::GetFullPath(
    (Split-Path -Parent (Resolve-Path -LiteralPath $ProjectProfile).Path)
)

$authorityById = [Collections.Generic.Dictionary[string, object]]::new(
    [StringComparer]::Ordinal
)
$policySourceById = [Collections.Generic.Dictionary[string, object]]::new(
    [StringComparer]::Ordinal
)
foreach ($source in $profile.authority.policy_sources) {
    if ($policySourceById.ContainsKey([string]$source.id)) {
        $errors.Add("Duplicate policy source: $($source.id)")
    }
    else {
        $policySourceById.Add([string]$source.id, $source)
    }
}
foreach ($source in @(
    $profile.authority.policy_sources + $profile.authority.canonical_sources
)) {
    if ($authorityById.ContainsKey([string]$source.id)) {
        $errors.Add("Duplicate project authority source: $($source.id)")
    }
    else {
        $authorityById.Add([string]$source.id, $source)
    }
    Assert-ProfileFileDigest "Authority source $($source.id)" `
        $source.path $source.sha256 $profileDirectory
}

Assert-ProfileFileDigest 'Portable contract' `
    $profile.portable_contract.path `
    $profile.portable_contract.sha256 `
    $profileDirectory
Assert-ProfileFileDigest 'Project agent' `
    $profile.project_agent.profile_path `
    $profile.project_agent.sha256 `
    $profileDirectory
foreach ($reference in @($profile.methods + $profile.compliance_profiles)) {
    Assert-ProfileFileDigest "Versioned reference $($reference.id)" `
        $reference.path $reference.sha256 $profileDirectory
}
foreach ($skill in $profile.skill_refs) {
    Assert-ProfileFileDigest "Skill $($skill.id)" `
        $skill.path $skill.sha256 $profileDirectory
}

$humanAuthoritySourceId = [string](
    $profile.capability_registry.human_approver_authority_source_id
)
if (-not $policySourceById.ContainsKey($humanAuthoritySourceId)) {
    $errors.Add(
        "Human-approver authority source is absent from policy_sources: " +
        $humanAuthoritySourceId
    )
}
else {
    Assert-Equal 'Human-approver authority external pin' `
        $policySourceById[$humanAuthoritySourceId].sha256 `
        $ExpectedHumanAuthoritySourceSha256
}

$attestationPolicySourceId = [string](
    $profile.control_plane.attestation_verification_ref
)
if ($policySourceById.ContainsKey($attestationPolicySourceId)) {
    Assert-Equal 'Attestation-verification policy external pin' `
        $policySourceById[$attestationPolicySourceId].sha256 `
        $ExpectedAttestationPolicySourceSha256
}

$registryPath = Resolve-ProfileRelativeFile `
    'Capability registry' `
    $profile.capability_registry.path `
    $profileDirectory
$registryRows = @()
if ($null -ne $registryPath) {
    Assert-Equal 'Capability registry digest' `
        (Get-CanonicalTextSha256 $registryPath) `
        $profile.capability_registry.sha256
    try {
        $registryRows = @(Import-Csv -LiteralPath $registryPath -ErrorAction Stop)
    }
    catch {
        $errors.Add("Capability registry CSV parsing failed: $($_.Exception.Message)")
    }
}

$requiredColumns = @(
    'binding_id',
    'actor_kind',
    'capability',
    'provider',
    'model_id',
    'deployment_id',
    'tool_profile',
    'approved_use',
    'policy_ref',
    'approval_authority_ref',
    'approved_at',
    'expires_at',
    'status',
    'independent_from_json'
)
if ($registryRows.Count -gt 0) {
    $actualColumns = @($registryRows[0].PSObject.Properties.Name)
    foreach ($column in $requiredColumns) {
        if (-not (Test-OrdinalContains $actualColumns $column)) {
            $errors.Add("Capability registry column is missing: $column")
        }
    }
}
else {
    $errors.Add('Capability registry has no rows.')
}

$rowsById = [Collections.Generic.Dictionary[string, object]]::new(
    [StringComparer]::Ordinal
)
foreach ($row in $registryRows) {
    if (-not (Test-ConcreteRegistryValue 'Capability binding ID' $row.binding_id)) {
        continue
    }
    if ($rowsById.ContainsKey($row.binding_id)) {
        $errors.Add("Duplicate capability binding: $($row.binding_id)")
    }
    else {
        $rowsById.Add($row.binding_id, $row)
    }
}

foreach ($authorityId in $authorityById.Keys) {
    if ($rowsById.ContainsKey($authorityId)) {
        $errors.Add(
            "Authority source ID collides with a capability binding ID: $authorityId"
        )
    }
}
foreach ($row in $registryRows) {
    if (-not (Test-ConcreteRegistryValue 'Capability policy_ref' $row.policy_ref)) {
        continue
    }
    if (-not $policySourceById.ContainsKey([string]$row.policy_ref)) {
        $errors.Add(
            "Capability policy_ref is absent from project policy_sources: " +
            "$($row.binding_id) -> $($row.policy_ref)"
        )
    }
}

$bindingDefinitions = @(
    [pscustomobject]@{
        Role = 'author'
        Id = [string]$profile.capability_bindings.author
        Capability = 'AUTHOR'
        ActorKind = 'ai'
    },
    [pscustomobject]@{
        Role = 'independent_reviewer'
        Id = [string]$profile.capability_bindings.independent_reviewer
        Capability = 'INDEPENDENT_REVIEWER'
        ActorKind = 'ai'
    },
    [pscustomobject]@{
        Role = 'final_evaluator'
        Id = [string]$profile.capability_bindings.final_evaluator
        Capability = 'FINAL_EVALUATOR'
        ActorKind = 'ai'
    },
    [pscustomobject]@{
        Role = 'human_approver'
        Id = [string]$profile.capability_bindings.human_approver
        Capability = 'HUMAN_APPROVER'
        ActorKind = 'human'
    }
)

$independenceById = [Collections.Generic.Dictionary[string, object[]]]::new(
    [StringComparer]::Ordinal
)
foreach ($definition in $bindingDefinitions) {
    if (-not $rowsById.ContainsKey($definition.Id)) {
        $errors.Add("Capability registry row is missing for $($definition.Role): $($definition.Id)")
        continue
    }
    $row = $rowsById[$definition.Id]
    Assert-Equal "$($definition.Role) capability" $row.capability $definition.Capability
    Assert-Equal "$($definition.Role) actor_kind" $row.actor_kind $definition.ActorKind
    Assert-Equal "$($definition.Role) status" $row.status 'approved'
    $expectedAuthorityRef = if ($definition.Role -eq 'human_approver') {
        $humanAuthoritySourceId
    }
    else {
        [string]$profile.capability_bindings.human_approver
    }
    Assert-Equal "$($definition.Role) approval authority" `
        $row.approval_authority_ref `
        $expectedAuthorityRef

    foreach ($field in @(
        'approved_use',
        'policy_ref',
        'approval_authority_ref',
        'tool_profile'
    )) {
        [void](Test-ConcreteRegistryValue "$($definition.Role).$field" $row.$field)
    }
    if ($definition.ActorKind -eq 'ai') {
        foreach ($field in @('provider', 'model_id', 'deployment_id')) {
            [void](Test-ConcreteRegistryValue "$($definition.Role).$field" $row.$field)
        }
    }

    $approvedAt = Convert-Rfc3339Time "$($definition.Role).approved_at" $row.approved_at
    $expiresAt = Convert-Rfc3339Time "$($definition.Role).expires_at" $row.expires_at
    if ($null -ne $approvedAt -and $approvedAt -gt $evaluationInstant) {
        $errors.Add("$($definition.Role) binding is not yet effective.")
    }
    if ($null -ne $expiresAt -and $expiresAt -le $evaluationInstant) {
        $errors.Add("$($definition.Role) binding expired at $expiresAt.")
    }
    if ($null -ne $approvedAt -and $null -ne $expiresAt -and
        $expiresAt -le $approvedAt) {
        $errors.Add("$($definition.Role) binding expires before it becomes effective.")
    }

    try {
        $parsedIndependence = $row.independent_from_json |
            ConvertFrom-Json -NoEnumerate -ErrorAction Stop
        if ($parsedIndependence -isnot [array]) {
            $errors.Add(
                "$($definition.Role).independent_from_json must be a JSON array."
            )
            $independence = @()
        }
        else {
            $independence = @($parsedIndependence)
        }
        foreach ($independentId in $independence) {
            if (-not $rowsById.ContainsKey([string]$independentId)) {
                $errors.Add(
                    "$($definition.Role).independent_from_json references an unknown binding: " +
                    $independentId
                )
            }
            if ([string]::Equals(
                [string]$independentId,
                [string]$definition.Id,
                [StringComparison]::Ordinal
            )) {
                $errors.Add("$($definition.Role) cannot be independent from itself.")
            }
        }
        $independenceById[$definition.Id] = $independence
    }
    catch {
        $errors.Add(
            "$($definition.Role).independent_from_json is invalid JSON: " +
            $_.Exception.Message
        )
    }
}

$authorId = [string]$profile.capability_bindings.author
$reviewerId = [string]$profile.capability_bindings.independent_reviewer
$evaluatorId = [string]$profile.capability_bindings.final_evaluator
$humanId = [string]$profile.capability_bindings.human_approver
if ($independenceById.ContainsKey($reviewerId) -and
    -not (Test-OrdinalContains $independenceById[$reviewerId] $authorId)) {
    $errors.Add('Independent reviewer is not declared independent from the author.')
}
if ($independenceById.ContainsKey($evaluatorId)) {
    foreach ($requiredIndependent in @($authorId, $reviewerId)) {
        if (-not (Test-OrdinalContains $independenceById[$evaluatorId] $requiredIndependent)) {
            $errors.Add("Final evaluator lacks independence from: $requiredIndependent")
        }
    }
}
if ($independenceById.ContainsKey($humanId)) {
    foreach ($requiredIndependent in @($authorId, $reviewerId, $evaluatorId)) {
        if (-not (Test-OrdinalContains $independenceById[$humanId] $requiredIndependent)) {
            $errors.Add("Human approver lacks independence from: $requiredIndependent")
        }
    }
}

Assert-Equal 'Project profile status' $profile.status 'approved'
Assert-Equal 'Task status' $task.status 'completed'
Assert-Equal 'Detailed review type' $detailed.review_type 'detailed_review'
Assert-Equal 'Detailed review recommendation' $detailed.recommendation 'APPROVAL_RECOMMENDED'
Assert-Equal 'Final evaluation type' $final.review_type 'final_evaluation'
Assert-Equal 'Final evaluation recommendation' $final.recommendation 'APPROVAL_RECOMMENDED'
Assert-Equal 'Approval decision' $approval.decision 'approved'

Assert-Equal 'Profile core manifest' $profile.core.manifest_sha256 $ExpectedManifestSha256
Assert-Equal 'Profile core version' $profile.core.version $manifest.package_version
Assert-Equal 'Task project ID' $task.project.project_id $profile.project_id
Assert-Equal 'Task profile version' $task.project.profile_version $profile.profile_version
Assert-Equal 'Task core version' $task.project.core_version $profile.core.version
Assert-Equal 'Task core manifest' $task.project.core_manifest_sha256 $ExpectedManifestSha256
Assert-Equal 'Task profile digest' $task.project.profile_sha256 `
    (Get-CanonicalTextSha256 $ProjectProfile)
Assert-Equal 'Task author binding' $task.author_binding_id `
    $profile.capability_bindings.author
foreach ($policyReference in @(
    [pscustomobject]@{
        Label = 'Control-plane attestation verification policy'
        Id = [string]$profile.control_plane.attestation_verification_ref
    },
    [pscustomobject]@{
        Label = 'Evidence retention policy'
        Id = [string]$profile.required_evidence.retention_policy_ref
    }
)) {
    if (-not $policySourceById.ContainsKey($policyReference.Id)) {
        $errors.Add(
            "$($policyReference.Label) is absent from project policy_sources: " +
            $policyReference.Id
        )
    }
}

foreach ($snapshot in $task.authority_snapshot) {
    if (-not $authorityById.ContainsKey([string]$snapshot.source_id)) {
        $errors.Add("Task authority source is absent from the project profile: $($snapshot.source_id)")
        continue
    }
    $source = $authorityById[[string]$snapshot.source_id]
    Assert-Equal "Authority $($snapshot.source_id) revision" `
        $snapshot.revision `
        $source.revision
    Assert-Equal "Authority $($snapshot.source_id) digest" `
        $snapshot.sha256 `
        $source.sha256
}

foreach ($validation in $task.validations) {
    if (-not (Test-OrdinalContains $profile.required_evidence.test_classes $validation.kind)) {
        $errors.Add("Validation kind is not approved by the project profile: $($validation.kind)")
    }
}

foreach ($operation in $task.operations.protected) {
    if (-not (Test-OrdinalContains $profile.protected_operations $operation)) {
        $errors.Add("Task protected operation is absent from project profile: $operation")
    }
}
foreach ($operation in $task.operations.allowed) {
    if (Test-OrdinalContains $profile.protected_operations $operation) {
        $errors.Add("Task allows a project-protected operation: $operation")
    }
}

$acceptancePattern = $null
$requirementPattern = $null
try {
    $acceptancePattern = [regex]::new(
        [string]$profile.acceptance_criterion_id_pattern,
        [Text.RegularExpressions.RegexOptions]::CultureInvariant,
        [TimeSpan]::FromMilliseconds(250)
    )
    $requirementPattern = [regex]::new(
        [string]$profile.requirement_id_pattern,
        [Text.RegularExpressions.RegexOptions]::CultureInvariant,
        [TimeSpan]::FromMilliseconds(250)
    )
}
catch {
    $errors.Add("Project identifier pattern is invalid: $($_.Exception.Message)")
}
foreach ($requirementId in $task.requirement_ids) {
    if ($null -ne $requirementPattern) {
        try {
            if (-not $requirementPattern.IsMatch([string]$requirementId)) {
                $errors.Add("Requirement ID violates the project pattern: $requirementId")
            }
        }
        catch [Text.RegularExpressions.RegexMatchTimeoutException] {
            $errors.Add('Requirement ID pattern exceeded the 250 ms match timeout.')
        }
    }
}
foreach ($artifact in $task.expected_artifacts) {
    foreach ($criterion in $artifact.acceptance_criteria) {
        if ($null -ne $acceptancePattern) {
            try {
                if (-not $acceptancePattern.IsMatch([string]$criterion.ac_id)) {
                    $errors.Add(
                        "Acceptance criterion ID violates the project pattern: " +
                        $criterion.ac_id
                    )
                }
            }
            catch [Text.RegularExpressions.RegexMatchTimeoutException] {
                $errors.Add(
                    'Acceptance-criterion ID pattern exceeded the 250 ms match timeout.'
                )
            }
        }
    }
}

foreach ($skill in $profile.skill_refs) {
    $approvedAt = Convert-Rfc3339Time "skill $($skill.id).approved_at" $skill.approved_at
    $expiresAt = Convert-Rfc3339Time "skill $($skill.id).expires_at" $skill.expires_at
    if ($null -ne $approvedAt -and $approvedAt -gt $evaluationInstant) {
        $errors.Add("Skill is not yet effective: $($skill.id)")
    }
    if ($null -ne $expiresAt -and $expiresAt -le $evaluationInstant) {
        $errors.Add("Skill expired: $($skill.id)")
    }
    if ($null -ne $approvedAt -and $null -ne $expiresAt -and
        $expiresAt -le $approvedAt) {
        $errors.Add("Skill expires before it becomes effective: $($skill.id)")
    }
    Assert-Equal "Skill $($skill.id) approver binding" `
        $skill.approver_binding_id `
        $profile.capability_bindings.human_approver
    if (-not $policySourceById.ContainsKey([string]$skill.policy_ref)) {
        $errors.Add(
            "Skill policy_ref is absent from project policy_sources: $($skill.id)"
        )
    }
}

$expectedTarget = [pscustomobject]@{
    project_id = $task.project.project_id
    task_id = $task.task_id
    revision = $task.completion.target_revision
    artifact_set_digest = $task.completion.artifact_set_digest
    core_manifest_sha256 = $task.project.core_manifest_sha256
}
Assert-TargetEqual 'Detailed review target' $detailed.target $expectedTarget
Assert-Equal 'Detailed reviewer binding' $detailed.actor_binding_id `
    $profile.capability_bindings.independent_reviewer
Assert-Equal 'Detailed-review author binding' $detailed.author_binding_id `
    $profile.capability_bindings.author
Assert-Equal 'Detailed-review store' $detailed.control_plane_attestation.store_uri `
    $profile.control_plane.review_store_uri

Assert-TargetEqual 'Final evaluation target' $final.target $detailed.target
Assert-Equal 'Final evaluation predecessor' $final.preceding_detailed_review_id `
    $detailed.review_id
Assert-Equal 'Final evaluator binding' $final.actor_binding_id `
    $profile.capability_bindings.final_evaluator
Assert-Equal 'Final-evaluation author binding' $final.author_binding_id `
    $profile.capability_bindings.author
Assert-Equal 'Final-evaluation store' $final.control_plane_attestation.store_uri `
    $profile.control_plane.review_store_uri

Assert-TargetEqual 'Approval target' $approval.target $final.target
Assert-Equal 'Approval detailed review' $approval.detailed_review_id $detailed.review_id
Assert-Equal 'Approval final evaluation' $approval.final_evaluation_id $final.review_id
Assert-Equal 'Approver binding' $approval.approver_binding_id `
    $profile.capability_bindings.human_approver
Assert-Equal 'Approval store' $approval.control_plane_attestation.store_uri `
    $profile.control_plane.approval_store_uri

$attestationIds = [Collections.Generic.HashSet[string]]::new(
    [StringComparer]::Ordinal
)
foreach ($attestation in @(
    $detailed.control_plane_attestation,
    $final.control_plane_attestation,
    $approval.control_plane_attestation
)) {
    if (-not $attestationIds.Add([string]$attestation.attestation_id)) {
        $errors.Add(
            "Duplicate control-plane attestation ID: $($attestation.attestation_id)"
        )
    }
}

$taskCompletedAt = Convert-Rfc3339Time 'task.completion.completed_at' `
    $task.completion.completed_at
$detailedCreatedAt = Convert-Rfc3339Time 'detailed.created_at' $detailed.created_at
$finalCreatedAt = Convert-Rfc3339Time 'final.created_at' $final.created_at
$approvalDecidedAt = Convert-Rfc3339Time 'approval.decided_at' $approval.decided_at
$timeline = @(
    [pscustomobject]@{ Label = 'task completion'; Time = $taskCompletedAt },
    [pscustomobject]@{ Label = 'detailed review'; Time = $detailedCreatedAt },
    [pscustomobject]@{ Label = 'final evaluation'; Time = $finalCreatedAt },
    [pscustomobject]@{ Label = 'human approval'; Time = $approvalDecidedAt },
    [pscustomobject]@{ Label = 'chain evaluation'; Time = $evaluationInstant }
)
for ($index = 1; $index -lt $timeline.Count; $index++) {
    $previous = $timeline[$index - 1]
    $current = $timeline[$index]
    if ($null -ne $previous.Time -and
        $null -ne $current.Time -and
        $current.Time -lt $previous.Time) {
        $errors.Add(
            "$($current.Label) precedes $($previous.Label): " +
            "$($current.Time) < $($previous.Time)"
        )
    }
}

foreach ($scopeItem in $task.scope.included) {
    if (-not (Test-OrdinalContains $approval.scope $scopeItem)) {
        $errors.Add("Approval scope omits task scope: $scopeItem")
    }
}

foreach ($gate in $task.required_gates) {
    if (-not (Test-OrdinalContains $approval.approved_gates $gate)) {
        $errors.Add("Required Gate is not approved: $gate")
    }
}
foreach ($operation in $approval.approved_operations) {
    if (-not (Test-OrdinalContains $task.operations.protected $operation)) {
        $errors.Add("Approved operation is outside the task contract: $operation")
    }
    if (-not (Test-OrdinalContains $profile.protected_operations $operation)) {
        $errors.Add("Approved operation is outside the project profile: $operation")
    }
}

if ($null -ne $approval.expires_at) {
    $approvalExpiresAt = Convert-Rfc3339Time 'approval.expires_at' $approval.expires_at
    if ($null -ne $approvalExpiresAt -and
        $null -ne $approvalDecidedAt -and
        $approvalExpiresAt -le $approvalDecidedAt) {
        $errors.Add('Approval expires before or when it is decided.')
    }
    if ($null -ne $approvalExpiresAt -and
        $evaluationInstant -ge $approvalExpiresAt) {
        $errors.Add("Approval expired at $($approval.expires_at).")
    }
}

if ($errors.Count -gt 0) {
    $errors | ForEach-Object { Write-Error $_ }
    exit 1
}

Write-Output 'Approval chain and externally supplied trust pins OK'
Write-Output "Target revision: $($approval.target.revision)"
Write-Output "Artifact set: $($approval.target.artifact_set_digest)"
Write-Output "Core manifest: $ExpectedManifestSha256"
Write-Output "Attestation verification policy: $AttestationVerificationRef"
Write-Output "Project profile pin: $ExpectedProjectProfileSha256"
Write-Output "Task contract pin: $ExpectedTaskContractSha256"
Write-Output "Detailed review pin: $ExpectedDetailedReviewSha256"
Write-Output "Final evaluation pin: $ExpectedFinalEvaluationSha256"
Write-Output "Approval record pin: $ExpectedApprovalRecordSha256"
Write-Output "Human authority source pin: $ExpectedHumanAuthoritySourceSha256"
Write-Output "Attestation policy source pin: $ExpectedAttestationPolicySourceSha256"
