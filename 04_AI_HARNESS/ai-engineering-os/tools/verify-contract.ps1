#Requires -Version 7.5

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidateSet('project-profile', 'task-contract', 'review-record', 'approval-record')]
    [string]$Kind,

    [Parameter(Mandatory = $true)]
    [string]$Path,

    [string]$PackageRoot = (Split-Path -Parent $PSScriptRoot)
)

$ErrorActionPreference = 'Stop'
$convertFromJsonCommand = Get-Command ConvertFrom-Json
if ($convertFromJsonCommand.Parameters.ContainsKey('DateKind')) {
    $PSDefaultParameterValues['ConvertFrom-Json:DateKind'] = 'String'
}
$schemaPath = Join-Path (Join-Path $PackageRoot 'schemas') "$Kind.schema.json"
$jsonText = Get-Content -LiteralPath $Path -Raw

if (-not (Get-Command Test-Json -ErrorAction SilentlyContinue)) {
    throw 'Test-Json is required for structural schema validation.'
}
$schemaValid = $jsonText |
    Test-Json -SchemaFile $schemaPath -ErrorAction SilentlyContinue
if (-not $schemaValid) {
    throw "Schema validation failed: $Path"
}

$document = $jsonText | ConvertFrom-Json
$errors = New-Object System.Collections.Generic.List[string]

function Test-OrdinalEqual {
    param(
        [string]$Left,
        [string]$Right
    )

    return [string]::Equals($Left, $Right, [StringComparison]::Ordinal)
}

function Test-OrdinalContains {
    param(
        [object[]]$Values,
        [string]$Expected
    )

    foreach ($value in $Values) {
        if (Test-OrdinalEqual ([string]$value) $Expected) {
            return $true
        }
    }
    return $false
}

function Test-Rfc3339Time {
    param(
        [string]$Label,
        [AllowNull()]
        [string]$Value
    )

    if ([string]::IsNullOrEmpty($Value)) {
        return
    }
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
        $errors.Add("$Label must be an RFC 3339 timestamp with an explicit offset: $Value")
    }
}

switch ($Kind) {
    'project-profile' {
        $bindingIds = @(
            $document.capability_bindings.author,
            $document.capability_bindings.independent_reviewer,
            $document.capability_bindings.final_evaluator,
            $document.capability_bindings.human_approver
        )
        $bindingSet = New-Object 'System.Collections.Generic.HashSet[string]' (
            [StringComparer]::Ordinal
        )
        foreach ($bindingId in $bindingIds) {
            [void]$bindingSet.Add([string]$bindingId)
        }
        if ($bindingSet.Count -ne $bindingIds.Count) {
            $errors.Add('Author, reviewer, evaluator, and human-approver bindings must be distinct.')
        }
        $authorityIdSet = New-Object 'System.Collections.Generic.HashSet[string]' (
            [StringComparer]::Ordinal
        )
        foreach ($source in @(
            $document.authority.policy_sources +
            $document.authority.canonical_sources
        )) {
            $sourceId = [string]$source.id
            if (-not $authorityIdSet.Add($sourceId)) {
                $errors.Add("Duplicate authority source ID: $sourceId")
            }
            if ($bindingSet.Contains($sourceId)) {
                $errors.Add(
                    "Authority source ID collides with a capability binding ID: $sourceId"
                )
            }
        }

        $invocationByMode = @{
            'inline-profile' = 'inline'
            'manual-selection' = 'manual'
            'verified-subagent' = 'subagent'
        }
        $expectedInvocation = $invocationByMode[$document.project_agent.composition_mode]
        $runtimeNames = New-Object 'System.Collections.Generic.HashSet[string]' (
            [StringComparer]::Ordinal
        )
        foreach ($binding in $document.project_agent.runtime_bindings) {
            if (-not $runtimeNames.Add([string]$binding.runtime)) {
                $errors.Add("Duplicate runtime binding: $($binding.runtime)")
            }
            if (-not (Test-OrdinalEqual $binding.invocation $expectedInvocation)) {
                $errors.Add(
                    "Runtime $($binding.runtime) uses invocation=$($binding.invocation), " +
                    "but composition_mode=$($document.project_agent.composition_mode) requires $expectedInvocation."
                )
            }
        }

        foreach ($patternName in @(
            'requirement_id_pattern',
            'acceptance_criterion_id_pattern'
        )) {
            $patternValue = [string]$document.$patternName
            if (-not ($patternValue.StartsWith('^', [StringComparison]::Ordinal) -and
                $patternValue.EndsWith('$', [StringComparison]::Ordinal))) {
                $errors.Add("$patternName must be anchored with ^ and `$.")
                continue
            }
            try {
                [void][regex]::new(
                    $patternValue,
                    [Text.RegularExpressions.RegexOptions]::CultureInvariant,
                    [TimeSpan]::FromMilliseconds(250)
                )
            }
            catch {
                $errors.Add("Invalid regular expression in ${patternName}: $($_.Exception.Message)")
            }
        }

        foreach ($skill in $document.skill_refs) {
            Test-Rfc3339Time "skill $($skill.id).approved_at" $skill.approved_at
            Test-Rfc3339Time "skill $($skill.id).expires_at" $skill.expires_at
        }

        if ($document.status -eq 'approved') {
            if ($document.template_only) {
                $errors.Add('An approved project profile cannot be a template.')
            }
            if ($document.control_plane.enforcement_kind -eq 'unconfigured') {
                $errors.Add('An approved profile requires a protected control plane.')
            }
        }
    }
    'task-contract' {
        foreach ($operation in $document.operations.allowed) {
            if (Test-OrdinalContains $document.operations.protected $operation) {
                $errors.Add("Operation is both allowed and protected: $operation")
            }
            if (Test-OrdinalContains $document.operations.prohibited $operation) {
                $errors.Add("Operation is both allowed and prohibited: $operation")
            }
        }
        foreach ($operation in $document.operations.protected) {
            if (Test-OrdinalContains $document.operations.prohibited $operation) {
                $errors.Add("Operation is both protected and prohibited: $operation")
            }
        }

        $artifactIds = [Collections.Generic.Dictionary[string, bool]]::new(
            [StringComparer]::Ordinal
        )
        $acceptanceIds = [Collections.Generic.Dictionary[string, string]]::new(
            [StringComparer]::Ordinal
        )
        foreach ($artifact in $document.expected_artifacts) {
            if ($artifactIds.ContainsKey($artifact.artifact_id)) {
                $errors.Add("Duplicate expected artifact: $($artifact.artifact_id)")
            }
            else {
                $artifactIds.Add([string]$artifact.artifact_id, $true)
            }
            foreach ($criterion in $artifact.acceptance_criteria) {
                if ($acceptanceIds.ContainsKey($criterion.ac_id)) {
                    $errors.Add("Duplicate acceptance criterion: $($criterion.ac_id)")
                }
                else {
                    $acceptanceIds.Add(
                        [string]$criterion.ac_id,
                        [string]$criterion.verification_ref
                    )
                }
            }
        }
        $validationIds = [Collections.Generic.Dictionary[string, object]]::new(
            [StringComparer]::Ordinal
        )
        foreach ($validation in $document.validations) {
            if ($validationIds.ContainsKey($validation.validation_id)) {
                $errors.Add("Duplicate validation: $($validation.validation_id)")
            }
            else {
                $validationIds.Add([string]$validation.validation_id, $validation)
            }
        }
        foreach ($acId in $acceptanceIds.Keys) {
            $verificationRef = $acceptanceIds[$acId]
            if (-not $validationIds.ContainsKey($verificationRef)) {
                $errors.Add("Acceptance criterion has no validation: $acId")
            }
            elseif (-not (Test-OrdinalContains (
                $validationIds[$verificationRef].acceptance_criterion_ids
            ) $acId)) {
                $errors.Add("Validation does not link back to acceptance criterion: $acId")
            }
        }
        foreach ($validation in $document.validations) {
            foreach ($acId in $validation.acceptance_criterion_ids) {
                if (-not $acceptanceIds.ContainsKey($acId)) {
                    $errors.Add(
                        "Validation $($validation.validation_id) references unknown acceptance criterion: $acId"
                    )
                }
                elseif (-not (Test-OrdinalEqual (
                    $acceptanceIds[$acId]
                ) $validation.validation_id)) {
                    $errors.Add(
                        "Validation $($validation.validation_id) is not the declared verification_ref for $acId."
                    )
                }
            }
        }
        Test-Rfc3339Time 'task.created_at' $document.created_at
        if ($null -ne $document.completion) {
            Test-Rfc3339Time 'task.completion.completed_at' $document.completion.completed_at
        }
        if ($document.status -eq 'completed') {
            foreach ($validation in $document.validations) {
                if ($validation.status -ne 'pass') {
                    $errors.Add("Completed task has non-passing validation: $($validation.validation_id)")
                }
            }
        }
    }
    'review-record' {
        Test-Rfc3339Time 'review.created_at' $document.created_at
        $scoreNames = @(
            'requirements_traceability',
            'architecture_responsibility_extensibility',
            'feasibility_exceptions_operations',
            'verification_evidence_digital_twin',
            'security_risk_schedule'
        )
        $sum = 0
        foreach ($name in $scoreNames) {
            $sum += [int]$document.rubric.$name
        }
        if ($sum -ne [int]$document.total_score) {
            $errors.Add("total_score $($document.total_score) does not equal rubric sum $sum.")
        }
        $openBlocking = @(
            $document.findings | Where-Object {
                $_.severity -eq 'blocking' -and $_.status -eq 'open'
            }
        ).Count
        if ($openBlocking -ne [int]$document.unresolved_blocking) {
            $errors.Add("unresolved_blocking does not equal open blocking finding count $openBlocking.")
        }
        if (Test-OrdinalEqual $document.actor_binding_id $document.author_binding_id) {
            $errors.Add('Reviewer/evaluator binding must differ from author binding.')
        }
        if ($document.recommendation -eq 'APPROVAL_RECOMMENDED') {
            foreach ($finding in $document.findings) {
                if ($finding.severity -eq 'blocking') {
                    $errors.Add(
                        "Passing recommendation contains blocking finding: $($finding.finding_id)"
                    )
                }
            }
            foreach ($name in $scoreNames) {
                if ([int]$document.rubric.$name -lt 18) {
                    $errors.Add("Passing recommendation has category below 18: $name")
                }
            }
            if ($document.total_score -lt 95 -or $openBlocking -ne 0) {
                $errors.Add('Passing recommendation violates score or blocking threshold.')
            }
            foreach ($property in $document.mandatory_status.PSObject.Properties) {
                if ($property.Value -ne 'pass') {
                    $errors.Add("Passing recommendation has mandatory status $($property.Name)=$($property.Value).")
                }
            }
        }
    }
    'approval-record' {
        Test-Rfc3339Time 'approval.decided_at' $document.decided_at
        Test-Rfc3339Time 'approval.expires_at' $document.expires_at
        if ($document.decision -eq 'approved') {
            if ($document.template_only) {
                $errors.Add('An approved record cannot be a template.')
            }
            if ($document.control_plane_attestation.verification_status -ne 'pass') {
                $errors.Add('An approved record requires a verified control-plane attestation.')
            }
            if ($document.approved_gates.Count -eq 0) {
                $errors.Add('An approved record must identify at least one Gate.')
            }
        }
    }
}

if ($errors.Count -gt 0) {
    $errors | ForEach-Object { Write-Error $_ }
    exit 1
}

Write-Output "Contract OK: $Kind - $Path"
