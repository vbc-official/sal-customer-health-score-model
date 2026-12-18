import fs from "node:fs";
import path from "node:path";

export interface SkillInputSpec {
  field: string;
  detail: string;
}

export interface WorkflowStepSpec {
  stepTitle: string;
  actions: string[];
}

export interface SkillSpecification {
  id: string;
  slug: string;
  title: string;
  description: string;
  category: string;
  language: string;
  inputsRequired: SkillInputSpec[];
  workflowSteps: WorkflowStepSpec[];
  rules: string[];
  pitfalls: string[];
  checklist: string[];
}

export interface ValidationSummary {
  slug: string;
  ready: boolean;
  readinessPercent: number;
  presentFields: string[];
  missingFields: string[];
}

export const SKILL_SPEC: SkillSpecification = {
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
};

export function createInputTemplate(): Record<string, string> {
  const template: Record<string, string> = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    template[item.field] = "";
  }
  return template;
}

export function validateSkillInput(payload: Record<string, unknown>): ValidationSummary {
  const presentFields: string[] = [];
  const missingFields: string[] = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const raw = payload[item.field];
    const hasValue = raw !== undefined && raw !== null && String(raw).trim().length > 0;
    if (hasValue) presentFields.push(item.field);
    else missingFields.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const readinessPercent = total > 0 ? Math.round((presentFields.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missingFields.length === 0, readinessPercent, presentFields, missingFields };
}

function runCli(): void {
  const args = process.argv.slice(2);
  if (args.includes("--checklist")) {
    console.log(SKILL_SPEC.checklist.map((item, idx) => `${idx + 1}. [ ] ${item}`).join("\n"));
    return;
  }
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const outPath = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(outPath, JSON.stringify(createInputTemplate(), null, 2) + "\n", "utf8");
    console.log("Wrote template:", outPath);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const parsed = JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")) as Record<string, unknown>;
    const result = validateSkillInput(parsed);
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    inputs: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (process.argv[1] && process.argv[1].endsWith("skill_runner.ts")) {
  runCli();
}
