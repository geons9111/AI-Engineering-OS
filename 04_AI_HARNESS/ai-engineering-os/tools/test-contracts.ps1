#Requires -Version 7.5

[CmdletBinding()]
param(
    [string]$PackageRoot = (Split-Path -Parent $PSScriptRoot)
)

$ErrorActionPreference = 'Stop'
$convertFromJsonCommand = Get-Command ConvertFrom-Json
if ($convertFromJsonCommand.Parameters.ContainsKey('DateKind')) {
    $PSDefaultParameterValues['ConvertFrom-Json:DateKind'] = 'String'
}
$root = (Resolve-Path -LiteralPath $PackageRoot).Path
$runner = (Get-Process -Id $PID).Path
$utf8 = New-Object System.Text.UTF8Encoding($false)
$utf8Strict = New-Object System.Text.UTF8Encoding($false, $true)
$fixtureRoot = Join-Path ([System.IO.Path]::GetTempPath()) (
    "ai-engineering-os-contract-tests-$([guid]::NewGuid().ToString('N'))"
)
$externalRegistryPath = Join-Path (
    [System.IO.Path]::GetTempPath()
) "$([System.IO.Path]::GetFileName($fixtureRoot))-external-registry.csv"
$results = New-Object System.Collections.Generic.List[object]

function Write-Json {
    param(
        [string]$Path,
        $Value
    )

    $text = ($Value | ConvertTo-Json -Depth 100).Replace("`r`n", "`n") + "`n"
    [System.IO.File]::WriteAllText($Path, $text, $utf8)
}

function Write-Text {
    param(
        [string]$Path,
        [string]$Value
    )

    $directory = Split-Path -Parent $Path
    if (-not (Test-Path -LiteralPath $directory -PathType Container)) {
        [void](New-Item -ItemType Directory -Path $directory)
    }
    [System.IO.File]::WriteAllText(
        $Path,
        $Value.Replace("`r`n", "`n").Replace("`r", "`n"),
        $utf8
    )
}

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

function Add-Result {
    param(
        [string]$Name,
        [bool]$Passed,
        [string]$Expected,
        [string]$Actual
    )

    $results.Add([pscustomobject]@{
        Test = $Name
        Expected = $Expected
        Actual = $Actual
        Pass = $Passed
    })
}

function Get-AcceptanceLabel {
    param([bool]$Accepted)

    if ($Accepted) {
        return 'accepted'
    }
    return 'rejected'
}

function Test-Schema {
    param(
        [string]$Name,
        [string]$Kind,
        $Value,
        [bool]$ExpectedAcceptance,
        [string]$Package
    )

    $json = $Value | ConvertTo-Json -Depth 100
    $accepted = $json | Test-Json -SchemaFile (
        Join-Path (Join-Path $Package 'schemas') "$Kind.schema.json"
    ) -ErrorAction SilentlyContinue
    if ($ExpectedAcceptance -and -not $accepted) {
        $diagnostics = @(
            $json | Test-Json -SchemaFile (
                Join-Path (Join-Path $Package 'schemas') "$Kind.schema.json"
            ) -ErrorAction Continue 2>&1
        )
        Write-Warning "$Name diagnostics: $($diagnostics -join ' ')"
    }
    Add-Result $Name ($accepted -eq $ExpectedAcceptance) (
        Get-AcceptanceLabel $ExpectedAcceptance
    ) (Get-AcceptanceLabel $accepted)
}

function Invoke-Tool {
    param(
        [string]$Tool,
        [string[]]$Arguments
    )

    $script:LastToolOutput = @(
        & $runner -NoProfile -NonInteractive -File $Tool @Arguments 2>&1
    )
    return $LASTEXITCODE
}

function Get-ArgumentsWithOverrides {
    param(
        [object[]]$Arguments,
        [hashtable]$Overrides
    )

    $copy = @($Arguments)
    foreach ($name in $Overrides.Keys) {
        $index = [Array]::IndexOf($copy, [string]$name)
        if ($index -lt 0 -or $index + 1 -ge $copy.Count) {
            throw "Cannot override absent tool argument: $name"
        }
        $copy[$index + 1] = [string]$Overrides[$name]
    }
    return $copy
}

function Set-PassingReview {
    param(
        $Review,
        [string]$ReviewId,
        [string]$ReviewType,
        [string]$ActorBindingId,
        [AllowNull()]$PrecedingReviewId,
        [string]$ManifestSha256,
        [string]$ArtifactSetDigest
    )

    $Review.template_only = $false
    $Review.review_id = $ReviewId
    $Review.review_type = $ReviewType
    $Review.preceding_detailed_review_id = $PrecedingReviewId
    $Review.target.project_id = 'demo-project'
    $Review.target.task_id = 'DEMO-TASK-0001'
    $Review.target.revision = 'revision-0001'
    $Review.target.artifact_set_digest = $ArtifactSetDigest
    $Review.target.core_manifest_sha256 = $ManifestSha256
    $Review.actor_binding_id = $ActorBindingId
    $Review.author_binding_id = 'BINDING-AUTHOR-0001'
    $Review.separate_from_author = $true
    $Review.control_plane_attestation.attestation_id = "ATTEST-$ReviewId"
    $Review.control_plane_attestation.issuer = 'CONTROL-PLANE-0001'
    $Review.control_plane_attestation.store_uri = 'review://protected'
    $Review.control_plane_attestation.verification_status = 'pass'
    $Review.control_plane_attestation.evidence_ref = "EVIDENCE-$ReviewId"
    foreach ($property in $Review.rubric.PSObject.Properties) {
        $property.Value = 19
    }
    $Review.total_score = 95
    $Review.findings = @()
    $Review.unresolved_blocking = 0
    foreach ($property in $Review.mandatory_status.PSObject.Properties) {
        $property.Value = 'pass'
    }
    $Review.recommendation = 'APPROVAL_RECOMMENDED'
    $Review.created_at = '2026-08-03T00:00:00Z'
    return $Review
}

if (-not (Get-Command Test-Json -ErrorAction SilentlyContinue)) {
    throw 'Test-Json is required for contract tests.'
}

try {
    [void](New-Item -ItemType Directory -Path $fixtureRoot)
    $fixturePackage = Join-Path $fixtureRoot 'package'
    Copy-Item -LiteralPath $root -Destination $fixturePackage -Recurse

    $templatePairs = @(
        @('project-profile', 'templates/project-profile.template.json'),
        @('task-contract', 'templates/task-contract.template.json'),
        @('review-record', 'templates/review-record.template.json'),
        @('approval-record', 'templates/approval-record.template.json')
    )
    foreach ($pair in $templatePairs) {
        $template = Get-Content -LiteralPath (
            Join-Path $fixturePackage $pair[1]
        ) -Raw | ConvertFrom-Json
        Test-Schema "draft template: $($pair[0])" $pair[0] $template $true $fixturePackage
        $exitCode = Invoke-Tool (
            Join-Path $fixturePackage 'tools/verify-contract.ps1'
        ) @(
            '-Kind', $pair[0],
            '-Path', (Join-Path $fixturePackage $pair[1]),
            '-PackageRoot', $fixturePackage
        )
        Add-Result "semantic template: $($pair[0])" ($exitCode -eq 0) 'accepted' (
            Get-AcceptanceLabel ($exitCode -eq 0)
        )
    }

    $manifestPath = Join-Path $fixturePackage 'manifest.json'
    $manifest = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json
    $manifest.package_version = '0.2.0'
    $manifest.status = 'approved-not-deployed'
    $manifest.approval_ref = 'PACKAGE-APPROVAL-0001'
    Write-Json $manifestPath $manifest
    $manifestSha256 = Get-CanonicalTextSha256 $manifestPath
    Write-Text (Join-Path $fixturePackage 'manifest.sha256') (
        "$manifestSha256  manifest.json`n"
    )

    $registryPath = Join-Path $fixtureRoot 'registries/capability-registry.csv'
    $registryText = @(
        'binding_id,actor_kind,capability,provider,model_id,deployment_id,tool_profile,approved_use,policy_ref,approval_authority_ref,approved_at,expires_at,status,independent_from_json'
        'BINDING-AUTHOR-0001,ai,AUTHOR,provider-a,model-a,deployment-a,author,governed-authoring,POLICY-0001,BINDING-HUMAN-APPROVER-0001,2026-01-01T00:00:00Z,2027-01-01T00:00:00Z,approved,[]'
        'BINDING-REVIEWER-0001,ai,INDEPENDENT_REVIEWER,provider-b,model-b,deployment-b,read-only-review,independent-review,POLICY-0001,BINDING-HUMAN-APPROVER-0001,2026-01-01T00:00:00Z,2027-01-01T00:00:00Z,approved,"[""BINDING-AUTHOR-0001""]"'
        'BINDING-EVALUATOR-0001,ai,FINAL_EVALUATOR,provider-c,model-c,deployment-c,read-only-evaluation,final-evaluation,POLICY-0001,BINDING-HUMAN-APPROVER-0001,2026-01-01T00:00:00Z,2027-01-01T00:00:00Z,approved,"[""BINDING-AUTHOR-0001"",""BINDING-REVIEWER-0001""]"'
        'BINDING-HUMAN-APPROVER-0001,human,HUMAN_APPROVER,human,,,protected-approval,human-approval,POLICY-0001,POLICY-0001,2026-01-01T00:00:00Z,2027-01-01T00:00:00Z,approved,"[""BINDING-AUTHOR-0001"",""BINDING-REVIEWER-0001"",""BINDING-EVALUATOR-0001""]"'
    ) -join "`n"
    Write-Text $registryPath ($registryText + "`n")
    $registrySha256 = Get-CanonicalTextSha256 $registryPath

    $nonzeroSha256 = "sha256:$('1' * 64)"
    $artifactSetDigest = "sha256:$('2' * 64)"
    $portableContractPath = Join-Path $fixtureRoot 'AGENTS.md'
    Write-Text $portableContractPath "approved portable contract`n"
    $portableContractSha256 = Get-CanonicalTextSha256 $portableContractPath
    $projectAgentPath = Join-Path $fixtureRoot '.github/agents/demo-engineering.agent.md'
    Write-Text $projectAgentPath "approved project agent`n"
    $projectAgentSha256 = Get-CanonicalTextSha256 $projectAgentPath
    $policySourcePath = Join-Path $fixtureRoot 'policies/governance.md'
    Write-Text $policySourcePath "approved governance policy`n"
    $policySourceSha256 = Get-CanonicalTextSha256 $policySourcePath
    $canonicalSourcePath = Join-Path $fixtureRoot 'docs/requirements.md'
    Write-Text $canonicalSourcePath "approved requirements`n"
    $canonicalSourceSha256 = Get-CanonicalTextSha256 $canonicalSourcePath
    $profilePath = Join-Path $fixtureRoot 'profile.json'
    $profile = Get-Content -LiteralPath (
        Join-Path $fixturePackage 'templates/project-profile.template.json'
    ) -Raw | ConvertFrom-Json
    $profile.template_only = $false
    $profile.project_id = 'demo-project'
    $profile.profile_version = '1.0.0'
    $profile.status = 'approved'
    $profile.core.version = '0.2.0'
    $profile.core.manifest_sha256 = $manifestSha256
    $profile.portable_contract.path = 'AGENTS.md'
    $profile.portable_contract.version = '1.0.0'
    $profile.portable_contract.sha256 = $portableContractSha256
    $profile.project_agent.id = 'demo-engineering'
    $profile.project_agent.profile_path = '.github/agents/demo-engineering.agent.md'
    $profile.project_agent.profile_version = '1.0.0'
    $profile.project_agent.sha256 = $projectAgentSha256
    $profile.project_agent.runtime_bindings[0].invocation_evidence_ref = 'EVIDENCE-INLINE-0001'
    $profile.project_agent.runtime_bindings[0].status = 'approved'
    $profile.authority.policy_sources[0].id = 'POLICY-0001'
    $profile.authority.policy_sources[0].kind = 'governance'
    $profile.authority.policy_sources[0].path = 'policies/governance.md'
    $profile.authority.policy_sources[0].priority = 1000
    $profile.authority.policy_sources[0].revision = 'policy-v1'
    $profile.authority.policy_sources[0].sha256 = $policySourceSha256
    $profile.authority.policy_sources[0].status = 'approved'
    $profile.authority.canonical_sources[0].id = 'SOURCE-REQUIREMENTS-0001'
    $profile.authority.canonical_sources[0].path = 'docs/requirements.md'
    $profile.authority.canonical_sources[0].revision = 'requirements-v1'
    $profile.authority.canonical_sources[0].sha256 = $canonicalSourceSha256
    $profile.authority.canonical_sources[0].status = 'approved'
    $profile.control_plane.review_store_uri = 'review://protected'
    $profile.control_plane.approval_store_uri = 'approval://protected'
    $profile.control_plane.enforcement_kind = 'separate-service'
    $profile.control_plane.enforcement_evidence_ref = 'EVIDENCE-CONTROL-0001'
    $profile.control_plane.attestation_verification_ref = 'POLICY-0001'
    $profile.required_evidence.retention_policy_ref = 'POLICY-0001'
    $profile.capability_registry.path = 'registries/capability-registry.csv'
    $profile.capability_registry.sha256 = $registrySha256
    $profile.capability_registry.status = 'approved'
    $profile.capability_registry.human_approver_authority_source_id = 'POLICY-0001'
    $profile.capability_bindings.author = 'BINDING-AUTHOR-0001'
    $profile.capability_bindings.independent_reviewer = 'BINDING-REVIEWER-0001'
    $profile.capability_bindings.final_evaluator = 'BINDING-EVALUATOR-0001'
    $profile.capability_bindings.human_approver = 'BINDING-HUMAN-APPROVER-0001'
    $profile.approval_ref = 'PROFILE-APPROVAL-0001'
    Write-Json $profilePath $profile
    $profileSha256 = Get-CanonicalTextSha256 $profilePath

    $taskPath = Join-Path $fixtureRoot 'task.json'
    $task = Get-Content -LiteralPath (
        Join-Path $fixturePackage 'templates/task-contract.template.json'
    ) -Raw | ConvertFrom-Json
    $task.template_only = $false
    $task.task_id = 'DEMO-TASK-0001'
    $task.status = 'completed'
    $task.project.project_id = 'demo-project'
    $task.project.profile_version = '1.0.0'
    $task.project.profile_sha256 = $profileSha256
    $task.project.core_version = '0.2.0'
    $task.project.core_manifest_sha256 = $manifestSha256
    $task.task_kind = 'baseline-change'
    $task.scope.included = @('update governed baseline')
    $task.requirement_ids = @('DEMO-REQ-0001')
    $task.trace_ids = @('DEMO-REQ-0001')
    $task.authority_snapshot[0].source_id = 'SOURCE-REQUIREMENTS-0001'
    $task.authority_snapshot[0].revision = 'requirements-v1'
    $task.authority_snapshot[0].sha256 = $canonicalSourceSha256
    $task.expected_artifacts[0].artifact_id = 'ARTIFACT-0001'
    $task.expected_artifacts[0].path = 'docs/output.md'
    $task.expected_artifacts[0].acceptance_criteria[0].ac_id = 'DEMO-AC-0001'
    $task.expected_artifacts[0].acceptance_criteria[0].verification_ref = 'VAL-0001'
    $task.validations[0].validation_id = 'VAL-0001'
    $task.validations[0].acceptance_criterion_ids = @('DEMO-AC-0001')
    $task.validations[0].status = 'pass'
    $task.validations[0].execution_id = 'EXEC-0001'
    $task.validations[0].evidence_refs = @('EVIDENCE-0001')
    $task.author_binding_id = 'BINDING-AUTHOR-0001'
    $task.completion = [pscustomobject]@{
        target_revision = 'revision-0001'
        artifact_set_digest = $artifactSetDigest
        completed_at = '2026-08-03T00:00:00Z'
    }
    Write-Json $taskPath $task
    $taskSha256 = Get-CanonicalTextSha256 $taskPath

    $detailedPath = Join-Path $fixtureRoot 'detailed.json'
    $detailed = Get-Content -LiteralPath (
        Join-Path $fixturePackage 'templates/review-record.template.json'
    ) -Raw | ConvertFrom-Json
    $detailed = Set-PassingReview $detailed 'REVIEW-0001' 'detailed_review' (
        'BINDING-REVIEWER-0001'
    ) $null $manifestSha256 $artifactSetDigest
    Write-Json $detailedPath $detailed
    Test-Schema 'passing detailed review' 'review-record' $detailed $true $fixturePackage

    $finalPath = Join-Path $fixtureRoot 'final.json'
    $final = Get-Content -LiteralPath (
        Join-Path $fixturePackage 'templates/review-record.template.json'
    ) -Raw | ConvertFrom-Json
    $final = Set-PassingReview $final 'EVALUATION-0001' 'final_evaluation' (
        'BINDING-EVALUATOR-0001'
    ) 'REVIEW-0001' $manifestSha256 $artifactSetDigest
    Write-Json $finalPath $final
    Test-Schema 'passing final evaluation' 'review-record' $final $true $fixturePackage

    $failingFinal = Get-Content -LiteralPath $finalPath -Raw | ConvertFrom-Json
    $failingFinal.recommendation = 'RETURN_RECOMMENDED'
    $failingFinal.findings = @(
        [pscustomobject]@{
            finding_id = 'FINAL-FINDING-0001'
            severity = 'blocking'
            evidence_path = 'evidence/final'
            affected_ids = @('DEMO-AC-0001')
            impact = 'approval cannot proceed'
            closure_condition = 'remediate and run a new evaluation'
            status = 'open'
        }
    )
    $failingFinal.unresolved_blocking = 1
    $failingFinal.mandatory_status.tests = 'fail'
    Test-Schema 'failing final evaluation with finding' 'review-record' (
        $failingFinal
    ) $true $fixturePackage

    $findinglessFinal = Get-Content -LiteralPath $finalPath -Raw | ConvertFrom-Json
    $findinglessFinal.recommendation = 'RETURN_RECOMMENDED'
    $findinglessFinal.findings = @()
    Test-Schema 'failing final evaluation without finding' 'review-record' (
        $findinglessFinal
    ) $false $fixturePackage

    $approvalPath = Join-Path $fixtureRoot 'approval.json'
    $approval = Get-Content -LiteralPath (
        Join-Path $fixturePackage 'templates/approval-record.template.json'
    ) -Raw | ConvertFrom-Json
    $approval.template_only = $false
    $approval.approval_id = 'TASK-APPROVAL-0001'
    $approval.decision = 'approved'
    $approval.approver_binding_id = 'BINDING-HUMAN-APPROVER-0001'
    $approval.detailed_review_id = 'REVIEW-0001'
    $approval.final_evaluation_id = 'EVALUATION-0001'
    $approval.control_plane_attestation.attestation_id = 'ATTEST-APPROVAL-0001'
    $approval.control_plane_attestation.issuer = 'CONTROL-PLANE-0001'
    $approval.control_plane_attestation.store_uri = 'approval://protected'
    $approval.control_plane_attestation.verification_status = 'pass'
    $approval.control_plane_attestation.evidence_ref = 'EVIDENCE-APPROVAL-0001'
    $approval.target.project_id = 'demo-project'
    $approval.target.task_id = 'DEMO-TASK-0001'
    $approval.target.revision = 'revision-0001'
    $approval.target.artifact_set_digest = $artifactSetDigest
    $approval.target.core_manifest_sha256 = $manifestSha256
    $approval.scope = @('update governed baseline')
    $approval.approved_gates = @('G0_PLAN')
    $approval.approved_operations = @('baseline_change')
    $approval.decided_at = '2026-08-03T00:00:00Z'
    Write-Json $approvalPath $approval

    $detailedSha256 = Get-CanonicalTextSha256 $detailedPath
    $finalSha256 = Get-CanonicalTextSha256 $finalPath
    $approvalSha256 = Get-CanonicalTextSha256 $approvalPath
    $chainArguments = @(
        '-ProjectProfile', $profilePath,
        '-TaskContract', $taskPath,
        '-DetailedReview', $detailedPath,
        '-FinalEvaluation', $finalPath,
        '-ApprovalRecord', $approvalPath,
        '-ExpectedManifestSha256', $manifestSha256,
        '-ExpectedProjectProfileSha256', $profileSha256,
        '-ExpectedTaskContractSha256', $taskSha256,
        '-ExpectedDetailedReviewSha256', $detailedSha256,
        '-ExpectedFinalEvaluationSha256', $finalSha256,
        '-ExpectedApprovalRecordSha256', $approvalSha256,
        '-ExpectedHumanAuthoritySourceSha256', $policySourceSha256,
        '-ExpectedAttestationPolicySourceSha256', $policySourceSha256,
        '-AttestationVerificationRef', 'POLICY-0001',
        '-PackageRoot', $fixturePackage,
        '-EvaluationTime', '2026-08-03T00:00:00Z'
    )
    $chainTool = Join-Path $fixturePackage 'tools/verify-approval-chain.ps1'
    $exitCode = Invoke-Tool $chainTool $chainArguments
    if ($exitCode -ne 0) {
        Write-Warning (
            "Positive approval-chain diagnostics: $($script:LastToolOutput -join ' ')"
        )
    }
    Add-Result 'complete approval chain' ($exitCode -eq 0) 'accepted' (
        Get-AcceptanceLabel ($exitCode -eq 0)
    )

    $placeholderReview = $detailed.PSObject.Copy()
    $placeholderReview.review_id = 'REVIEW-TEMPLATE-0001'
    Test-Schema 'template identifier in passing review' 'review-record' (
        $placeholderReview
    ) $false $fixturePackage

    $casePlaceholderReview = $detailed.PSObject.Copy()
    $casePlaceholderReview.actor_binding_id = 'Unverified'
    Test-Schema 'mixed-case placeholder in passing review' 'review-record' (
        $casePlaceholderReview
    ) $false $fixturePackage

    $placeholderProfile = Get-Content -LiteralPath $profilePath -Raw | ConvertFrom-Json
    $placeholderProfile.capability_bindings.author = 'BINDING-AUTHOR-TEMPLATE'
    Test-Schema 'template binding in approved profile' 'project-profile' (
        $placeholderProfile
    ) $false $fixturePackage

    $placeholderTask = Get-Content -LiteralPath $taskPath -Raw | ConvertFrom-Json
    $placeholderTask.task_id = 'TASK-TEMPLATE-0001'
    Test-Schema 'template ID in completed task' 'task-contract' (
        $placeholderTask
    ) $false $fixturePackage

    $placeholderApproval = Get-Content -LiteralPath $approvalPath -Raw | ConvertFrom-Json
    $placeholderApproval.approval_id = 'APPROVAL-TEMPLATE-0001'
    Test-Schema 'template ID in approved record' 'approval-record' (
        $placeholderApproval
    ) $false $fixturePackage

    $placeholderManifest = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json
    $placeholderManifest.approval_ref = 'PACKAGE-APPROVAL-TEMPLATE'
    Test-Schema 'template approval in approved manifest' 'package-manifest' (
        $placeholderManifest
    ) $false $fixturePackage

    $waivedBlocking = $detailed.PSObject.Copy()
    $waivedBlocking.findings = @(
        [pscustomobject]@{
            finding_id = 'BLOCK-0001'
            severity = 'blocking'
            evidence_path = 'evidence/path'
            affected_ids = @('DEMO-AC-0001')
            impact = 'false success'
            closure_condition = 'remediate and re-review'
            status = 'accepted_by_human'
        }
    )
    Test-Schema 'blocking waiver status' 'review-record' $waivedBlocking $false $fixturePackage

    $resolvedBlocking = $detailed.PSObject.Copy()
    $resolvedBlocking.findings = @(
        [pscustomobject]@{
            finding_id = 'BLOCK-0002'
            severity = 'blocking'
            evidence_path = 'evidence/path'
            affected_ids = @('DEMO-AC-0001')
            impact = 'stale blocker'
            closure_condition = 'review the corrected target'
            status = 'resolved'
        }
    )
    Test-Schema 'blocking finding in passing review' 'review-record' (
        $resolvedBlocking
    ) $false $fixturePackage

    $missingFloor = Get-Content -LiteralPath $profilePath -Raw | ConvertFrom-Json
    $missingFloor.protected_operations = @(
        $missingFloor.protected_operations |
            Where-Object { $_ -ne 'production_data_write' }
    )
    Test-Schema 'missing protected-operation floor' 'project-profile' (
        $missingFloor
    ) $false $fixturePackage

    $uriRegistry = Get-Content -LiteralPath $profilePath -Raw | ConvertFrom-Json
    $uriRegistry.capability_registry.path = 'file:/etc/capability.csv'
    Test-Schema 'URI in relative registry path' 'project-profile' (
        $uriRegistry
    ) $false $fixturePackage

    $weakInvalidation = Get-Content -LiteralPath $approvalPath -Raw | ConvertFrom-Json
    $weakInvalidation.invalidated_by = @('expiry')
    Test-Schema 'approval without mandatory invalidation triggers' 'approval-record' (
        $weakInvalidation
    ) $false $fixturePackage

    $overlapTaskPath = Join-Path $fixtureRoot 'overlap-task.json'
    $overlapTask = Get-Content -LiteralPath $taskPath -Raw | ConvertFrom-Json
    $overlapTask.operations.allowed += 'baseline_change'
    Write-Json $overlapTaskPath $overlapTask
    $exitCode = Invoke-Tool (
        Join-Path $fixturePackage 'tools/verify-contract.ps1'
    ) @(
        '-Kind', 'task-contract',
        '-Path', $overlapTaskPath,
        '-PackageRoot', $fixturePackage
    )
    Add-Result 'allowed/protected overlap' ($exitCode -ne 0) 'rejected' (
        Get-AcceptanceLabel ($exitCode -eq 0)
    )

    $ordinalTaskPath = Join-Path $fixtureRoot 'ordinal-mismatch-task.json'
    $ordinalTask = Get-Content -LiteralPath $taskPath -Raw | ConvertFrom-Json
    $ordinalTask.validations[0].acceptance_criterion_ids = @('demo-ac-0001')
    Write-Json $ordinalTaskPath $ordinalTask
    $exitCode = Invoke-Tool (
        Join-Path $fixturePackage 'tools/verify-contract.ps1'
    ) @(
        '-Kind', 'task-contract',
        '-Path', $ordinalTaskPath,
        '-PackageRoot', $fixturePackage
    )
    Add-Result 'ordinal acceptance-criterion link mismatch' (
        $exitCode -ne 0
    ) 'rejected' (Get-AcceptanceLabel ($exitCode -eq 0))

    $invalidDateTask = Get-Content -LiteralPath $taskPath -Raw | ConvertFrom-Json
    $invalidDateTask.created_at = '12:00'
    Test-Schema 'non-RFC3339 task timestamp' 'task-contract' (
        $invalidDateTask
    ) $false $fixturePackage

    $unanchoredProfile = Get-Content -LiteralPath $profilePath -Raw | ConvertFrom-Json
    $unanchoredProfile.requirement_id_pattern = '[A-Z]+-REQ-[0-9]{4}'
    Test-Schema 'unanchored requirement pattern' 'project-profile' (
        $unanchoredProfile
    ) $false $fixturePackage

    $emptyRestrictionProfile = Get-Content -LiteralPath $profilePath -Raw |
        ConvertFrom-Json
    $emptyRestrictionProfile.skill_refs = @(
        [pscustomobject]@{
            id = 'SKILL-0001'
            version = '1.0.0'
            path = 'skills/skill.md'
            sha256 = $nonzeroSha256
            status = 'approved'
            task_triggers = @('requirements')
            data_classification = 'internal'
            usage_restrictions = @()
            policy_ref = 'POLICY-0001'
            approver_binding_id = 'BINDING-HUMAN-APPROVER-0001'
            approved_at = '2026-01-01T00:00:00Z'
            expires_at = '2027-01-01T00:00:00Z'
        }
    )
    Test-Schema 'approved skill without usage restriction' 'project-profile' (
        $emptyRestrictionProfile
    ) $false $fixturePackage

    $profileFloorTaskPath = Join-Path $fixtureRoot 'profile-floor-task.json'
    $profileFloorTask = Get-Content -LiteralPath $taskPath -Raw | ConvertFrom-Json
    $profileFloorTask.operations.protected = @(
        $profileFloorTask.operations.protected |
            Where-Object { $_ -ne 'production_data_write' }
    )
    $profileFloorTask.operations.allowed += 'production_data_write'
    Write-Json $profileFloorTaskPath $profileFloorTask
    $profileFloorTaskSha256 = Get-CanonicalTextSha256 $profileFloorTaskPath
    $floorArguments = @(
        '-ProjectProfile', $profilePath,
        '-TaskContract', $profileFloorTaskPath,
        '-DetailedReview', $detailedPath,
        '-FinalEvaluation', $finalPath,
        '-ApprovalRecord', $approvalPath,
        '-ExpectedManifestSha256', $manifestSha256,
        '-ExpectedProjectProfileSha256', $profileSha256,
        '-ExpectedTaskContractSha256', $profileFloorTaskSha256,
        '-ExpectedDetailedReviewSha256', $detailedSha256,
        '-ExpectedFinalEvaluationSha256', $finalSha256,
        '-ExpectedApprovalRecordSha256', $approvalSha256,
        '-ExpectedHumanAuthoritySourceSha256', $policySourceSha256,
        '-ExpectedAttestationPolicySourceSha256', $policySourceSha256,
        '-AttestationVerificationRef', 'POLICY-0001',
        '-PackageRoot', $fixturePackage,
        '-EvaluationTime', '2026-08-03T00:00:00Z'
    )
    $exitCode = Invoke-Tool $chainTool $floorArguments
    Add-Result 'allowed/project-protected overlap' ($exitCode -ne 0) 'rejected' (
        Get-AcceptanceLabel ($exitCode -eq 0)
    )

    $badRequirementPath = Join-Path $fixtureRoot 'bad-requirement-task.json'
    $badRequirementTask = Get-Content -LiteralPath $taskPath -Raw | ConvertFrom-Json
    $badRequirementTask.requirement_ids = @('invalid-requirement')
    Write-Json $badRequirementPath $badRequirementTask
    $badRequirementSha256 = Get-CanonicalTextSha256 $badRequirementPath
    $requirementArguments = @(
        '-ProjectProfile', $profilePath,
        '-TaskContract', $badRequirementPath,
        '-DetailedReview', $detailedPath,
        '-FinalEvaluation', $finalPath,
        '-ApprovalRecord', $approvalPath,
        '-ExpectedManifestSha256', $manifestSha256,
        '-ExpectedProjectProfileSha256', $profileSha256,
        '-ExpectedTaskContractSha256', $badRequirementSha256,
        '-ExpectedDetailedReviewSha256', $detailedSha256,
        '-ExpectedFinalEvaluationSha256', $finalSha256,
        '-ExpectedApprovalRecordSha256', $approvalSha256,
        '-ExpectedHumanAuthoritySourceSha256', $policySourceSha256,
        '-ExpectedAttestationPolicySourceSha256', $policySourceSha256,
        '-AttestationVerificationRef', 'POLICY-0001',
        '-PackageRoot', $fixturePackage,
        '-EvaluationTime', '2026-08-03T00:00:00Z'
    )
    $exitCode = Invoke-Tool $chainTool $requirementArguments
    Add-Result 'requirement ID pattern mismatch' ($exitCode -ne 0) 'rejected' (
        Get-AcceptanceLabel ($exitCode -eq 0)
    )

    $badAuthorityPath = Join-Path $fixtureRoot 'bad-authority-task.json'
    $badAuthorityTask = Get-Content -LiteralPath $taskPath -Raw | ConvertFrom-Json
    $badAuthorityTask.authority_snapshot[0].revision = 'different-revision'
    Write-Json $badAuthorityPath $badAuthorityTask
    $badAuthoritySha256 = Get-CanonicalTextSha256 $badAuthorityPath
    $authorityArguments = @(
        '-ProjectProfile', $profilePath,
        '-TaskContract', $badAuthorityPath,
        '-DetailedReview', $detailedPath,
        '-FinalEvaluation', $finalPath,
        '-ApprovalRecord', $approvalPath,
        '-ExpectedManifestSha256', $manifestSha256,
        '-ExpectedProjectProfileSha256', $profileSha256,
        '-ExpectedTaskContractSha256', $badAuthoritySha256,
        '-ExpectedDetailedReviewSha256', $detailedSha256,
        '-ExpectedFinalEvaluationSha256', $finalSha256,
        '-ExpectedApprovalRecordSha256', $approvalSha256,
        '-ExpectedHumanAuthoritySourceSha256', $policySourceSha256,
        '-ExpectedAttestationPolicySourceSha256', $policySourceSha256,
        '-AttestationVerificationRef', 'POLICY-0001',
        '-PackageRoot', $fixturePackage,
        '-EvaluationTime', '2026-08-03T00:00:00Z'
    )
    $exitCode = Invoke-Tool $chainTool $authorityArguments
    Add-Result 'authority snapshot mismatch' ($exitCode -ne 0) 'rejected' (
        Get-AcceptanceLabel ($exitCode -eq 0)
    )

    $wrongAttestationPinArguments = Get-ArgumentsWithOverrides $chainArguments @{
        '-ExpectedDetailedReviewSha256' = "sha256:$('e' * 64)"
    }
    $exitCode = Invoke-Tool $chainTool $wrongAttestationPinArguments
    Add-Result 'wrong external review pin' ($exitCode -ne 0) 'rejected' (
        Get-AcceptanceLabel ($exitCode -eq 0)
    )

    $selfRegistryPath = Join-Path $fixtureRoot (
        'variants/self-authority/capability-registry.csv'
    )
    $selfRegistryText = $registryText.Replace(
        'POLICY-0001,POLICY-0001,2026-01-01T00:00:00Z',
        'POLICY-0001,BINDING-HUMAN-APPROVER-0001,2026-01-01T00:00:00Z'
    )
    Write-Text $selfRegistryPath ($selfRegistryText + "`n")
    $selfProfilePath = Join-Path $fixtureRoot 'self-authority-profile.json'
    $selfProfile = Get-Content -LiteralPath $profilePath -Raw | ConvertFrom-Json
    $selfProfile.capability_registry.path = (
        'variants/self-authority/capability-registry.csv'
    )
    $selfProfile.capability_registry.sha256 = Get-CanonicalTextSha256 $selfRegistryPath
    Write-Json $selfProfilePath $selfProfile
    $selfProfileSha256 = Get-CanonicalTextSha256 $selfProfilePath
    $selfTaskPath = Join-Path $fixtureRoot 'self-authority-task.json'
    $selfTask = Get-Content -LiteralPath $taskPath -Raw | ConvertFrom-Json
    $selfTask.project.profile_sha256 = $selfProfileSha256
    Write-Json $selfTaskPath $selfTask
    $selfTaskSha256 = Get-CanonicalTextSha256 $selfTaskPath
    $selfAuthorityArguments = Get-ArgumentsWithOverrides $chainArguments @{
        '-ProjectProfile' = $selfProfilePath
        '-TaskContract' = $selfTaskPath
        '-ExpectedProjectProfileSha256' = $selfProfileSha256
        '-ExpectedTaskContractSha256' = $selfTaskSha256
    }
    $exitCode = Invoke-Tool $chainTool $selfAuthorityArguments
    Add-Result 'human approver self-authority' ($exitCode -ne 0) 'rejected' (
        Get-AcceptanceLabel ($exitCode -eq 0)
    )

    $collisionRegistryPath = Join-Path $fixtureRoot (
        'variants/id-collision/capability-registry.csv'
    )
    $collisionId = 'BINDING-HUMAN-APPROVER-0001'
    $collisionRegistryText = $registryText.Replace('POLICY-0001', $collisionId)
    Write-Text $collisionRegistryPath ($collisionRegistryText + "`n")
    $collisionProfilePath = Join-Path $fixtureRoot 'id-collision-profile.json'
    $collisionProfile = Get-Content -LiteralPath $profilePath -Raw | ConvertFrom-Json
    $collisionProfile.authority.policy_sources[0].id = $collisionId
    $collisionProfile.control_plane.attestation_verification_ref = $collisionId
    $collisionProfile.required_evidence.retention_policy_ref = $collisionId
    $collisionProfile.capability_registry.path = (
        'variants/id-collision/capability-registry.csv'
    )
    $collisionProfile.capability_registry.sha256 = (
        Get-CanonicalTextSha256 $collisionRegistryPath
    )
    $collisionProfile.capability_registry.human_approver_authority_source_id = (
        $collisionId
    )
    Write-Json $collisionProfilePath $collisionProfile
    $collisionProfileSha256 = Get-CanonicalTextSha256 $collisionProfilePath
    $collisionTaskPath = Join-Path $fixtureRoot 'id-collision-task.json'
    $collisionTask = Get-Content -LiteralPath $taskPath -Raw | ConvertFrom-Json
    $collisionTask.project.profile_sha256 = $collisionProfileSha256
    Write-Json $collisionTaskPath $collisionTask
    $collisionTaskSha256 = Get-CanonicalTextSha256 $collisionTaskPath
    $collisionArguments = Get-ArgumentsWithOverrides $chainArguments @{
        '-ProjectProfile' = $collisionProfilePath
        '-TaskContract' = $collisionTaskPath
        '-ExpectedProjectProfileSha256' = $collisionProfileSha256
        '-ExpectedTaskContractSha256' = $collisionTaskSha256
        '-AttestationVerificationRef' = $collisionId
    }
    $exitCode = Invoke-Tool $chainTool $collisionArguments
    Add-Result 'authority and binding ID collision' ($exitCode -ne 0) 'rejected' (
        Get-AcceptanceLabel ($exitCode -eq 0)
    )

    $extraPolicyRegistryPath = Join-Path $fixtureRoot (
        'variants/extra-policy/capability-registry.csv'
    )
    $extraPolicyRegistryText = $registryText + "`n" + (
        'BINDING-EXTRA-0001,ai,OPTIONAL_ANALYZER,provider-d,model-d,' +
        'deployment-d,read-only-analysis,optional-analysis,POLICY-UNDECLARED,' +
        'BINDING-HUMAN-APPROVER-0001,2026-01-01T00:00:00Z,' +
        '2027-01-01T00:00:00Z,approved,[]'
    )
    Write-Text $extraPolicyRegistryPath ($extraPolicyRegistryText + "`n")
    $extraPolicyProfilePath = Join-Path $fixtureRoot 'extra-policy-profile.json'
    $extraPolicyProfile = Get-Content -LiteralPath $profilePath -Raw | ConvertFrom-Json
    $extraPolicyProfile.capability_registry.path = (
        'variants/extra-policy/capability-registry.csv'
    )
    $extraPolicyProfile.capability_registry.sha256 = (
        Get-CanonicalTextSha256 $extraPolicyRegistryPath
    )
    Write-Json $extraPolicyProfilePath $extraPolicyProfile
    $extraPolicyProfileSha256 = Get-CanonicalTextSha256 $extraPolicyProfilePath
    $extraPolicyTaskPath = Join-Path $fixtureRoot 'extra-policy-task.json'
    $extraPolicyTask = Get-Content -LiteralPath $taskPath -Raw | ConvertFrom-Json
    $extraPolicyTask.project.profile_sha256 = $extraPolicyProfileSha256
    Write-Json $extraPolicyTaskPath $extraPolicyTask
    $extraPolicyTaskSha256 = Get-CanonicalTextSha256 $extraPolicyTaskPath
    $extraPolicyArguments = Get-ArgumentsWithOverrides $chainArguments @{
        '-ProjectProfile' = $extraPolicyProfilePath
        '-TaskContract' = $extraPolicyTaskPath
        '-ExpectedProjectProfileSha256' = $extraPolicyProfileSha256
        '-ExpectedTaskContractSha256' = $extraPolicyTaskSha256
    }
    $exitCode = Invoke-Tool $chainTool $extraPolicyArguments
    Add-Result 'undeclared policy on unbound capability' (
        $exitCode -ne 0
    ) 'rejected' (Get-AcceptanceLabel ($exitCode -eq 0))

    $fuzzyRegistryPath = Join-Path $fixtureRoot (
        'variants/fuzzy-time/capability-registry.csv'
    )
    $fuzzyRegistryText = $registryText.Replace(
        '2026-01-01T00:00:00Z,2027-01-01T00:00:00Z',
        '12:00,2027-01-01T00:00:00Z'
    )
    Write-Text $fuzzyRegistryPath ($fuzzyRegistryText + "`n")
    $fuzzyProfilePath = Join-Path $fixtureRoot 'fuzzy-time-profile.json'
    $fuzzyProfile = Get-Content -LiteralPath $profilePath -Raw | ConvertFrom-Json
    $fuzzyProfile.capability_registry.path = (
        'variants/fuzzy-time/capability-registry.csv'
    )
    $fuzzyProfile.capability_registry.sha256 = Get-CanonicalTextSha256 $fuzzyRegistryPath
    Write-Json $fuzzyProfilePath $fuzzyProfile
    $fuzzyProfileSha256 = Get-CanonicalTextSha256 $fuzzyProfilePath
    $fuzzyTaskPath = Join-Path $fixtureRoot 'fuzzy-time-task.json'
    $fuzzyTask = Get-Content -LiteralPath $taskPath -Raw | ConvertFrom-Json
    $fuzzyTask.project.profile_sha256 = $fuzzyProfileSha256
    Write-Json $fuzzyTaskPath $fuzzyTask
    $fuzzyTaskSha256 = Get-CanonicalTextSha256 $fuzzyTaskPath
    $fuzzyTimeArguments = Get-ArgumentsWithOverrides $chainArguments @{
        '-ProjectProfile' = $fuzzyProfilePath
        '-TaskContract' = $fuzzyTaskPath
        '-ExpectedProjectProfileSha256' = $fuzzyProfileSha256
        '-ExpectedTaskContractSha256' = $fuzzyTaskSha256
    }
    $exitCode = Invoke-Tool $chainTool $fuzzyTimeArguments
    Add-Result 'non-RFC3339 capability timestamp' ($exitCode -ne 0) 'rejected' (
        Get-AcceptanceLabel ($exitCode -eq 0)
    )

    $badDigestProfilePath = Join-Path $fixtureRoot 'bad-reference-profile.json'
    $badDigestProfile = Get-Content -LiteralPath $profilePath -Raw | ConvertFrom-Json
    $badDigestProfile.project_agent.sha256 = "sha256:$('d' * 64)"
    Write-Json $badDigestProfilePath $badDigestProfile
    $badDigestProfileSha256 = Get-CanonicalTextSha256 $badDigestProfilePath
    $badDigestTaskPath = Join-Path $fixtureRoot 'bad-reference-task.json'
    $badDigestTask = Get-Content -LiteralPath $taskPath -Raw | ConvertFrom-Json
    $badDigestTask.project.profile_sha256 = $badDigestProfileSha256
    Write-Json $badDigestTaskPath $badDigestTask
    $badDigestTaskSha256 = Get-CanonicalTextSha256 $badDigestTaskPath
    $badDigestArguments = Get-ArgumentsWithOverrides $chainArguments @{
        '-ProjectProfile' = $badDigestProfilePath
        '-TaskContract' = $badDigestTaskPath
        '-ExpectedProjectProfileSha256' = $badDigestProfileSha256
        '-ExpectedTaskContractSha256' = $badDigestTaskSha256
    }
    $exitCode = Invoke-Tool $chainTool $badDigestArguments
    Add-Result 'project-agent digest mismatch' ($exitCode -ne 0) 'rejected' (
        Get-AcceptanceLabel ($exitCode -eq 0)
    )

    Write-Text $externalRegistryPath ($registryText + "`n")
    $linkedRegistryPath = Join-Path $fixtureRoot (
        'variants/reparse/capability-registry.csv'
    )
    $linkedRegistryDirectory = Split-Path -Parent $linkedRegistryPath
    [void](New-Item -ItemType Directory -Path $linkedRegistryDirectory -Force)
    [void](New-Item -ItemType SymbolicLink -Path $linkedRegistryPath -Target (
        $externalRegistryPath
    ))
    $linkedProfilePath = Join-Path $fixtureRoot 'reparse-profile.json'
    $linkedProfile = Get-Content -LiteralPath $profilePath -Raw | ConvertFrom-Json
    $linkedProfile.capability_registry.path = (
        'variants/reparse/capability-registry.csv'
    )
    $linkedProfile.capability_registry.sha256 = (
        Get-CanonicalTextSha256 $externalRegistryPath
    )
    Write-Json $linkedProfilePath $linkedProfile
    $linkedProfileSha256 = Get-CanonicalTextSha256 $linkedProfilePath
    $linkedTaskPath = Join-Path $fixtureRoot 'reparse-task.json'
    $linkedTask = Get-Content -LiteralPath $taskPath -Raw | ConvertFrom-Json
    $linkedTask.project.profile_sha256 = $linkedProfileSha256
    Write-Json $linkedTaskPath $linkedTask
    $linkedTaskSha256 = Get-CanonicalTextSha256 $linkedTaskPath
    $linkedArguments = Get-ArgumentsWithOverrides $chainArguments @{
        '-ProjectProfile' = $linkedProfilePath
        '-TaskContract' = $linkedTaskPath
        '-ExpectedProjectProfileSha256' = $linkedProfileSha256
        '-ExpectedTaskContractSha256' = $linkedTaskSha256
    }
    $exitCode = Invoke-Tool $chainTool $linkedArguments
    Add-Result 'reparse-point profile artifact' ($exitCode -ne 0) 'rejected' (
        Get-AcceptanceLabel ($exitCode -eq 0)
    )

    $expiredArguments = @($chainArguments)
    $evaluationTimeIndex = [Array]::IndexOf(
        $expiredArguments, '-EvaluationTime'
    )
    $expiredArguments[$evaluationTimeIndex + 1] = '2028-01-01T00:00:00Z'
    $exitCode = Invoke-Tool $chainTool $expiredArguments
    Add-Result 'expired capability binding' ($exitCode -ne 0) 'rejected' (
        Get-AcceptanceLabel ($exitCode -eq 0)
    )

    $wrongPinArguments = @(
        '-PackageRoot', $fixturePackage,
        '-ExpectedManifestSha256', "sha256:$('f' * 64)",
        '-RequireExternalPin'
    )
    $exitCode = Invoke-Tool (
        Join-Path $fixturePackage 'tools/verify-package.ps1'
    ) $wrongPinArguments
    Add-Result 'wrong external manifest pin' ($exitCode -ne 0) 'rejected' (
        Get-AcceptanceLabel ($exitCode -eq 0)
    )

    $validManifestText = Get-Content -LiteralPath $manifestPath -Raw
    $validSidecarText = Get-Content -LiteralPath (
        Join-Path $fixturePackage 'manifest.sha256'
    ) -Raw
    $badNormativeManifest = $validManifestText | ConvertFrom-Json
    $badNormativeManifest.normative_documents += 'core/MISSING.md'
    Write-Json $manifestPath $badNormativeManifest
    $badNormativeManifestSha256 = Get-CanonicalTextSha256 $manifestPath
    Write-Text (Join-Path $fixturePackage 'manifest.sha256') (
        "$badNormativeManifestSha256  manifest.json`n"
    )
    $exitCode = Invoke-Tool (
        Join-Path $fixturePackage 'tools/verify-package.ps1'
    ) @(
        '-PackageRoot', $fixturePackage,
        '-ExpectedManifestSha256', $badNormativeManifestSha256,
        '-RequireExternalPin'
    )
    Add-Result 'unlisted normative document' ($exitCode -ne 0) 'rejected' (
        Get-AcceptanceLabel ($exitCode -eq 0)
    )

    $badDistributionManifest = $validManifestText | ConvertFrom-Json
    $badDistributionManifest.distributions[0].path = 'distributions/missing'
    Write-Json $manifestPath $badDistributionManifest
    $badDistributionManifestSha256 = Get-CanonicalTextSha256 $manifestPath
    Write-Text (Join-Path $fixturePackage 'manifest.sha256') (
        "$badDistributionManifestSha256  manifest.json`n"
    )
    $exitCode = Invoke-Tool (
        Join-Path $fixturePackage 'tools/verify-package.ps1'
    ) @(
        '-PackageRoot', $fixturePackage,
        '-ExpectedManifestSha256', $badDistributionManifestSha256,
        '-RequireExternalPin'
    )
    Add-Result 'distribution without payload' ($exitCode -ne 0) 'rejected' (
        Get-AcceptanceLabel ($exitCode -eq 0)
    )
    Write-Text $manifestPath $validManifestText
    Write-Text (Join-Path $fixturePackage 'manifest.sha256') $validSidecarText

    $targetMismatchPath = Join-Path $fixtureRoot 'target-mismatch-approval.json'
    $targetMismatch = Get-Content -LiteralPath $approvalPath -Raw | ConvertFrom-Json
    $targetMismatch.target.artifact_set_digest = "sha256:$('3' * 64)"
    Write-Json $targetMismatchPath $targetMismatch
    $targetMismatchSha256 = Get-CanonicalTextSha256 $targetMismatchPath
    $mismatchArguments = @(
        '-ProjectProfile', $profilePath,
        '-TaskContract', $taskPath,
        '-DetailedReview', $detailedPath,
        '-FinalEvaluation', $finalPath,
        '-ApprovalRecord', $targetMismatchPath,
        '-ExpectedManifestSha256', $manifestSha256,
        '-ExpectedProjectProfileSha256', $profileSha256,
        '-ExpectedTaskContractSha256', $taskSha256,
        '-ExpectedDetailedReviewSha256', $detailedSha256,
        '-ExpectedFinalEvaluationSha256', $finalSha256,
        '-ExpectedApprovalRecordSha256', $targetMismatchSha256,
        '-ExpectedHumanAuthoritySourceSha256', $policySourceSha256,
        '-ExpectedAttestationPolicySourceSha256', $policySourceSha256,
        '-AttestationVerificationRef', 'POLICY-0001',
        '-PackageRoot', $fixturePackage,
        '-EvaluationTime', '2026-08-03T00:00:00Z'
    )
    $exitCode = Invoke-Tool $chainTool $mismatchArguments
    Add-Result 'approval target mismatch' ($exitCode -ne 0) 'rejected' (
        Get-AcceptanceLabel ($exitCode -eq 0)
    )
}
finally {
    if (Test-Path -LiteralPath $fixtureRoot -PathType Container) {
        Remove-Item -LiteralPath $fixtureRoot -Recurse -Force
    }
    if (Test-Path -LiteralPath $externalRegistryPath -PathType Leaf) {
        Remove-Item -LiteralPath $externalRegistryPath -Force
    }
}

$results | Format-Table -AutoSize
$failures = @($results | Where-Object { -not $_.Pass })
if ($failures.Count -gt 0) {
    Write-Error "$($failures.Count) contract test(s) failed."
    exit 1
}

Write-Output "Contract tests OK: $($results.Count)"
