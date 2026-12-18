#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="365"
SKILL_SLUG="sal-customer-health-score-model"
REPO_URL="https://github.com/vbc-official/sal-customer-health-score-model.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Product Usage Telemetry" "DAU/MAU ratios, license utilization %, and adoption of sticky core workflows."
  printf '  - %s: %s\n' "Support & Incident History" "Open P1/P2 tickets, SLA breaches, bug aging, and CSAT scores."
  printf '  - %s: %s\n' "Relationship & Sentiment Data" "Executive sponsor engagement, NPS/CSAT responses, and Champion turnover."
  printf '  - %s: %s\n' "Historical Churn Backtest" "12 months of churned vs. retained accounts to validate signal weights."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Weighted 100-point Customer Health Score specification with segment baselines."
  printf '%s\n' "2. [ ] Historical churn backtest report validating 60-90 day early warning accuracy."
  printf '%s\n' "3. [ ] Automated Red/Yellow/Green alert rules and corresponding CSM playbooks."
  printf '%s\n' "4. [ ] Quarterly health-model calibration review."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
