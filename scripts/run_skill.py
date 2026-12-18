#!/usr/bin/env python3
"""Python runner and input validator for sal-customer-health-score-model."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "365",
  "slug": "sal-customer-health-score-model",
  "title": "Predictive Customer Health Scoring Using Usage, Support, and NPS",
  "description": "Builds a weighted, predictive Customer Health Score combining product adoption, support friction, relationship breadth, and sentiment to trigger proactive CS interventions.",
  "category": "Sales, CRM & Customer Success",
  "language": "en",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Product Usage Telemetry",
      "detail": "DAU/MAU ratios, license utilization %, and adoption of sticky core workflows."
    },
    {
      "field": "Support & Incident History",
      "detail": "Open P1/P2 tickets, SLA breaches, bug aging, and CSAT scores."
    },
    {
      "field": "Relationship & Sentiment Data",
      "detail": "Executive sponsor engagement, NPS/CSAT responses, and Champion turnover."
    },
    {
      "field": "Historical Churn Backtest",
      "detail": "12 months of churned vs. retained accounts to validate signal weights."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Select 4-6 Predictive Signal Dimensions",
      "actions": [
        "Choose objective metrics across Product Adoption (e.g., 40%), Value Realization (20%), Support Health (20%), and Relationship/Sentiment (20%).",
        "Ensure every metric is available reliably via automated CRM/product sync without manual rep entry."
      ]
    },
    {
      "stepTitle": "Calibrate Scoring Thresholds Against Historical Churn",
      "actions": [
        "Backtest candidate weights against accounts that churned or contracted in the past 12 months.",
        "Adjust thresholds so Red (<50) and Yellow (50-74) flags fire at least 60-90 days before typical churn."
      ]
    },
    {
      "stepTitle": "Define Segment-Specific Baselines",
      "actions": [
        "Normalize usage expectations by customer tier or use case (e.g., monthly vs. daily workflow products).",
        "Exclude accounts in their first 30 days of onboarding from standard steady-state usage penalties."
      ]
    },
    {
      "stepTitle": "Attach Actionable Playbooks to Each Health Band",
      "actions": [
        "Assign mandatory 48-hour CSM outreach and root-cause diagnosis whenever an account drops into Red or loses >= 15 points.",
        "Use high-Green (>= 85) scores to trigger expansion discovery or customer advocacy requests."
      ]
    },
    {
      "stepTitle": "Review Predictive Accuracy Quarterly",
      "actions": [
        "Measure precision and recall: what percentage of churned accounts were flagged Red/Yellow 60 days prior?",
        "Prune noisy metrics and refine weights based on newly observed churn drivers."
      ]
    }
  ],
  "rules": [
    "Health Score (0-100) = (0.40 * Product Adoption) + (0.20 * Value/Outcome Progress) + (0.20 * Support Health) + (0.20 * Relationship/NPS).",
    "Health Bands: Green (75-100: Healthy/Expand), Yellow (50-74: Watch/Intervene), Red (0-49: Escalate/Save Plan).",
    "Champion Departure Override: Any account losing its primary Champion or Executive Sponsor automatically drops to Yellow/Red until re-threaded."
  ],
  "pitfalls": [
    "Overweighting vanity logins while ignoring whether customers actually complete core value-creating workflows.",
    "Allowing CSMs to manually mark Red accounts as Green based on friendly relationships.",
    "Building a complex 20-variable score that nobody understands or trusts enough to act on."
  ],
  "checklist": [
    "Weighted 100-point Customer Health Score specification with segment baselines.",
    "Historical churn backtest report validating 60-90 day early warning accuracy.",
    "Automated Red/Yellow/Green alert rules and corresponding CSM playbooks.",
    "Quarterly health-model calibration review."
  ]
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
