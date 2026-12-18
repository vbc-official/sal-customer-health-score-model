---
name: sal-customer-health-score-model
description: >-
  Use when: Scaling a Customer Success team beyond manual spreadsheet tracking to manage 30+ accounts per CSM. Builds a weighted, predictive Customer Health Score combining product adoption, support friction, relationship breadth, and sentiment to trigger proactive CS interventions. Produces: Weighted 100-point Customer Health Score specification with segment baselines. | Kích hoạt khi cần: Mô hình chấm điểm sức khỏe khách hàng dự báo từ mức độ dùng, hỗ trợ và NPS - Xây dựng chỉ số Customer Health Score có trọng số kết hợp mức độ sử dụng sản phẩm, trở ngại hỗ trợ, độ phủ quan hệ và mức độ hài lòng để kích hoạt can thiệp CS chủ động..
---

# Predictive Customer Health Scoring Using Usage, Support, and NPS (Mô hình chấm điểm sức khỏe khách hàng dự báo từ mức độ dùng, hỗ trợ và NPS)

> **Language Rule / Quy tắc ngôn ngữ:** Respond in the user's language (English or Vietnamese) or bilingually when requested.
> **Category / Danh mục:** Sales, CRM & Customer Success | **Repository:** `vbc-official/sal-customer-health-score-model`
> **VI Summary:** Xây dựng chỉ số Customer Health Score có trọng số kết hợp mức độ sử dụng sản phẩm, trở ngại hỗ trợ, độ phủ quan hệ và mức độ hài lòng để kích hoạt can thiệp CS chủ động.

## 1. When to Use / Khi nào kích hoạt
- Scaling a Customer Success team beyond manual spreadsheet tracking to manage 30+ accounts per CSM.
- Experiencing surprise churn from accounts that appeared 'quiet and happy' until renewal.
- Prioritizing CSM weekly outreach toward accounts showing early leading indicators of risk.

## 2. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn
- Combine leading behavioral signals (login frequency, core feature adoption) with lagging relationship signals (NPS, support escalations).
- Never let a single 'CSM Gut Feel' override override objective usage drops; display both data score and sentiment separately.
- Every health band (Red, Yellow, Green) must trigger a specific playbook, not just a dashboard color.

## 3. Required Inputs / Dữ liệu đầu vào
| Input Field | Requirement & Format |
| :--- | :--- |
| **Product Usage Telemetry** | DAU/MAU ratios, license utilization %, and adoption of sticky core workflows. |
| **Support & Incident History** | Open P1/P2 tickets, SLA breaches, bug aging, and CSAT scores. |
| **Relationship & Sentiment Data** | Executive sponsor engagement, NPS/CSAT responses, and Champion turnover. |
| **Historical Churn Backtest** | 12 months of churned vs. retained accounts to validate signal weights. |

## 4. Step-by-Step Workflow / Quy trình thực hiện
### Step 1: Select 4-6 Predictive Signal Dimensions
  - Choose objective metrics across Product Adoption (e.g., 40%), Value Realization (20%), Support Health (20%), and Relationship/Sentiment (20%).
  - Ensure every metric is available reliably via automated CRM/product sync without manual rep entry.

### Step 2: Calibrate Scoring Thresholds Against Historical Churn
  - Backtest candidate weights against accounts that churned or contracted in the past 12 months.
  - Adjust thresholds so Red (<50) and Yellow (50-74) flags fire at least 60-90 days before typical churn.

### Step 3: Define Segment-Specific Baselines
  - Normalize usage expectations by customer tier or use case (e.g., monthly vs. daily workflow products).
  - Exclude accounts in their first 30 days of onboarding from standard steady-state usage penalties.

### Step 4: Attach Actionable Playbooks to Each Health Band
  - Assign mandatory 48-hour CSM outreach and root-cause diagnosis whenever an account drops into Red or loses >= 15 points.
  - Use high-Green (>= 85) scores to trigger expansion discovery or customer advocacy requests.

### Step 5: Review Predictive Accuracy Quarterly
  - Measure precision and recall: what percentage of churned accounts were flagged Red/Yellow 60 days prior?
  - Prune noisy metrics and refine weights based on newly observed churn drivers.

## 5. Rules, Formulas & Guardrails / Quy tắc kiểm soát
- Health Score (0-100) = (0.40 * Product Adoption) + (0.20 * Value/Outcome Progress) + (0.20 * Support Health) + (0.20 * Relationship/NPS).
- Health Bands: Green (75-100: Healthy/Expand), Yellow (50-74: Watch/Intervene), Red (0-49: Escalate/Save Plan).
- Champion Departure Override: Any account losing its primary Champion or Executive Sponsor automatically drops to Yellow/Red until re-threaded.

## 6. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu
### Common Pitfalls to Avoid
- [!] Overweighting vanity logins while ignoring whether customers actually complete core value-creating workflows.
- [!] Allowing CSMs to manually mark Red accounts as Green based on friendly relationships.
- [!] Building a complex 20-variable score that nobody understands or trusts enough to act on.

### Verification Checklist
- [ ] Weighted 100-point Customer Health Score specification with segment baselines.
- [ ] Historical churn backtest report validating 60-90 day early warning accuracy.
- [ ] Automated Red/Yellow/Green alert rules and corresponding CSM playbooks.
- [ ] Quarterly health-model calibration review.
