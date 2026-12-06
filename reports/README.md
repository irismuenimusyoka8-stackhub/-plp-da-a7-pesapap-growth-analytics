# PesaPap Growth Analytics (`plp-da-a7-pesapap-growth-analytics`)

## Project Summary
This repository contains the growth analytics workflow for **PesaPap**, a Kenyan digital-payments start-up. It covers reproducible synthetic data generation (`seed = 77`), SQLite database construction (`pesapap.db`), signup-date validation (`txn_date >= signup_date`), SQL growth queries (`sql/queries.sql`), a full Python analysis notebook (`pesapap_analysis.ipynb`) with KPIs, RFM segments, cohort retention, and onboarding experiment testing, and an executive memo (`reports/growth_memo.md`).

## Headline Recommendation
**Roll out the simplified sign-up screen (Group B) to new sign-up traffic** after validating that the conversion lift holds with statistical significance and positive confidence bounds, while monitoring post-signup transaction activation/retention and fixing pre-signup transaction date logging at the source.

## Tables, Primary Keys, and Foreign Keys
* **`users`**: Stores registered users (`3,000` rows).
  * **Primary Key:** `user_id`
  * **Columns:** `user_id`, `signup_date`, `county`, `acquisition_channel`
* **`transactions`**: Stores payment transactions (`12,000` rows).
  * **Primary Key:** `txn_id`
  * **Foreign Key:** `user_id` references `users(user_id)`
  * **Columns:** `txn_id`, `user_id`, `txn_date`, `product`, `amount`
* **`experiment`**: Stores onboarding A/B experiment assignment and conversion outcomes (`3,000` rows).
  * **Primary Key:** `user_id`
  * **Foreign Key:** `user_id` references `users(user_id)`
  * **Columns:** `user_id`, `group`, `converted`

## How to Run
1. Install dependencies listed in `requirements.txt`:
   `pip install -r requirements.txt`
2. Generate the CSV datasets (`users.csv`, `transactions.csv`, `experiment.csv`):
   `python generate_data.py`
3. Open `pesapap_analysis.ipynb` in Google Colab or Jupyter, **restart the kernel/session and run all cells from top to bottom** so `pesapap.db` is built, every query in `sql/queries.sql` runs via `pd.read_sql`, and all outputs remain visible.
4. Review the executive summary in `reports/growth_memo.md`.
