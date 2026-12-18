<#
.SYNOPSIS
PowerShell runner for standalone skill repository sal-customer-health-score-model.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal', 'Playbook')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/sal-customer-health-score-model'
)

$ErrorActionPreference = 'Stop'
$SkillId = '365'
$SkillSlug = 'sal-customer-health-score-model'
$RepoUrl = 'https://github.com/vbc-official/sal-customer-health-score-model.git'

$RequiredInputs = @(
    @{ Field = 'Product Usage Telemetry'; Detail = 'DAU/MAU ratios, license utilization %, and adoption of sticky core workflows.' },
    @{ Field = 'Support & Incident History'; Detail = 'Open P1/P2 tickets, SLA breaches, bug aging, and CSAT scores.' },
    @{ Field = 'Relationship & Sentiment Data'; Detail = 'Executive sponsor engagement, NPS/CSAT responses, and Champion turnover.' },
    @{ Field = 'Historical Churn Backtest'; Detail = '12 months of churned vs. retained accounts to validate signal weights.' }
)
$Checklist = @(
    'Weighted 100-point Customer Health Score specification with segment baselines.',
    'Historical churn backtest report validating 60-90 day early warning accuracy.',
    'Automated Red/Yellow/Green alert rules and corresponding CSM playbooks.',
    'Quarterly health-model calibration review.'
)

$WorkflowSteps = @(
    @{ Step = 'Select 4-6 Predictive Signal Dimensions'; Actions = @('Choose objective metrics across Product Adoption (e.g., 40%), Value Realization (20%), Support Health (20%), and Relationship/Sentiment (20%).', 'Ensure every metric is available reliably via automated CRM/product sync without manual rep entry.') },
    @{ Step = 'Calibrate Scoring Thresholds Against Historical Churn'; Actions = @('Backtest candidate weights against accounts that churned or contracted in the past 12 months.', 'Adjust thresholds so Red (<50) and Yellow (50-74) flags fire at least 60-90 days before typical churn.') },
    @{ Step = 'Define Segment-Specific Baselines'; Actions = @('Normalize usage expectations by customer tier or use case (e.g., monthly vs. daily workflow products).', 'Exclude accounts in their first 30 days of onboarding from standard steady-state usage penalties.') },
    @{ Step = 'Attach Actionable Playbooks to Each Health Band'; Actions = @('Assign mandatory 48-hour CSM outreach and root-cause diagnosis whenever an account drops into Red or loses >= 15 points.', 'Use high-Green (>= 85) scores to trigger expansion discovery or customer advocacy requests.') },
    @{ Step = 'Review Predictive Accuracy Quarterly'; Actions = @('Measure precision and recall: what percentage of churned accounts were flagged Red/Yellow 60 days prior?', 'Prune noisy metrics and refine weights based on newly observed churn drivers.') }
)
$Rules = @(
    'Health Score (0-100) = (0.40 * Product Adoption) + (0.20 * Value/Outcome Progress) + (0.20 * Support Health) + (0.20 * Relationship/NPS).',
    'Health Bands: Green (75-100: Healthy/Expand), Yellow (50-74: Watch/Intervene), Red (0-49: Escalate/Save Plan).',
    'Champion Departure Override: Any account losing its primary Champion or Executive Sponsor automatically drops to Yellow/Red until re-threaded.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Predictive Customer Health Scoring Using Usage, Support, and NPS'
            Category = 'Sales, CRM & Customer Success'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Playbook' {
        Write-Output "Playbook for $SkillSlug ($SkillId)"
        for ($i = 0; $i -lt $WorkflowSteps.Count; $i++) {
            Write-Output ("{0}. {1}" -f ($i + 1), $WorkflowSteps[$i].Step)
            foreach ($act in $WorkflowSteps[$i].Actions) { Write-Output "   - $act" }
        }
        Write-Output "Rules:"
        foreach ($r in $Rules) { Write-Output "  * $r" }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
