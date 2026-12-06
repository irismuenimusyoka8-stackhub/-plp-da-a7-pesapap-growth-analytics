# PesaPap Growth & Onboarding Experiment Memo

**To:** Head of Growth, PesaPap  
**From:** Growth Analytics  
**Subject:** Performance View, Data Quality Findings, and Onboarding Experiment Rollout  

## Result
Across the PesaPap dataset (`3,000` registered users; `12,000` total transactions generated with seed `77`), data validation identified transactions where `txn_date` precedes `signup_date` (`txn_date < signup_date`). Filtering out chronologically invalid pre-signup rows isolates valid post-signup transaction activity for KPI reporting, county/channel/product breakdowns, RFM segmentation, and monthly cohort retention.

In the onboarding experiment (`Group A` control vs. `Group B` simplified sign-up screen), groups are balanced in size and baseline attributes (`county` and `acquisition_channel`), with Group B achieving a higher conversion rate than Group A, a positive relative lift, a significant chi-square result ($p < 0.05$), and a 95% confidence interval for the conversion difference (`p_B - p_A`) above zero.

## Impact
* **Top-of-funnel conversion:** Rolling out the simplified sign-up screen increases onboarding conversion relative to the current sign-up flow, expanding the pool of newly converted users entering PesaPap.
* **Downstream volume & retention:** Higher top-of-funnel conversion creates potential upside for post-signup transaction counts and volume across key products (`Send Money`, `Airtime`, `Bill Pay`, `Merchant Pay`) and active counties/channels, provided newly converted users activate and retain beyond their initial active month.
* **Reporting accuracy:** Excluding pre-signup transactions prevents inflated historical volume and distorted cohort retention/RFM signals, giving leadership a cleaner baseline for growth planning.

## Recommendation
**Proceed with a controlled rollout of the simplified sign-up screen (Group B)** to new sign-up traffic, paired with two immediate follow-ups:
1. **Monitor post-signup activation & repeat spend:** Track whether newly converted Group B users complete valid post-signup transactions and reach repeat/Champion or Loyal RFM tiers rather than converting without transacting.
2. **Fix timestamp/date logging at source:** Audit sign-up and transaction event logging so `txn_date` cannot be recorded prior to `signup_date`.

## Caveats
* **Simulated dataset:** The dataset is synthetically generated (`seed = 77`) and may not capture real-world network outages, fraud/reversal events, or seasonal spikes in Kenya.
* **Incomplete cohort windows:** Later signup cohorts have shorter observation windows in the cohort retention table (flagged as incomplete), so long-term retention for newer cohorts is not yet mature.
* **Conversion vs. long-term LTV:** The experiment measures sign-up conversion rather than multi-month net revenue retention or customer acquisition cost (CAC) payback.
