-- Validation Query: Find and quantify transactions occurring before the user's signup_date (invalid pre-signup dates)
SELECT
    COUNT(*) AS total_transactions,
    SUM(CASE WHEN t.txn_date < u.signup_date THEN 1 ELSE 0 END) AS invalid_pre_signup_txns,
    ROUND(
        100.0 * SUM(CASE WHEN t.txn_date < u.signup_date THEN 1 ELSE 0 END) / COUNT(*),
        2
    ) AS invalid_txn_share_pct,
    ROUND(
        SUM(CASE WHEN t.txn_date < u.signup_date THEN t.amount ELSE 0 END),
        2
    ) AS invalid_pre_signup_volume,
    ROUND(
        100.0 * SUM(CASE WHEN t.txn_date < u.signup_date THEN t.amount ELSE 0 END) / SUM(t.amount),
        2
    ) AS invalid_volume_share_pct
FROM transactions AS t
JOIN users AS u
    ON t.user_id = u.user_id;

-- Question a: How many total users, active transacting users, valid transactions, and total transaction volume exist by county?
SELECT
    u.county,
    COUNT(DISTINCT u.user_id) AS total_users,
    COUNT(DISTINCT t.user_id) AS active_users,
    COUNT(t.txn_id) AS valid_transactions,
    ROUND(COALESCE(SUM(t.amount), 0), 2) AS total_volume
FROM users AS u
LEFT JOIN transactions AS t
    ON u.user_id = t.user_id
    AND t.txn_date >= u.signup_date
GROUP BY u.county
ORDER BY total_volume DESC;

-- Question b: How do acquisition channels compare on registered users, active users, valid transaction count, and total volume?
SELECT
    u.acquisition_channel,
    COUNT(DISTINCT u.user_id) AS registered_users,
    COUNT(DISTINCT t.user_id) AS active_users,
    COUNT(t.txn_id) AS valid_transactions,
    ROUND(COALESCE(SUM(t.amount), 0), 2) AS total_volume,
    ROUND(COALESCE(AVG(t.amount), 0), 2) AS avg_transaction_amount
FROM users AS u
LEFT JOIN transactions AS t
    ON u.user_id = t.user_id
    AND t.txn_date >= u.signup_date
GROUP BY u.acquisition_channel
ORDER BY total_volume DESC;

-- Question c: How does valid transaction activity and spend volume break down across products?
SELECT
    t.product,
    COUNT(*) AS valid_transactions,
    COUNT(DISTINCT t.user_id) AS unique_users,
    ROUND(SUM(t.amount), 2) AS total_volume,
    ROUND(AVG(t.amount), 2) AS avg_transaction_amount,
    ROUND(100.0 * SUM(t.amount) / SUM(SUM(t.amount)) OVER (), 2) AS volume_share_pct
FROM transactions AS t
JOIN users AS u
    ON t.user_id = u.user_id
WHERE t.txn_date >= u.signup_date
GROUP BY t.product
ORDER BY total_volume DESC;

-- Question d: What are the average transactions and total valid spend per active user across counties and channels?
SELECT
    u.county,
    u.acquisition_channel,
    COUNT(DISTINCT t.user_id) AS active_users,
    COUNT(t.txn_id) AS valid_transactions,
    ROUND(COALESCE(SUM(t.amount), 0), 2) AS total_volume,
    ROUND(
        CASE
            WHEN COUNT(DISTINCT t.user_id) > 0
            THEN 1.0 * COUNT(t.txn_id) / COUNT(DISTINCT t.user_id)
            ELSE 0
        END,
        2
    ) AS txns_per_active_user,
    ROUND(
        CASE
            WHEN COUNT(DISTINCT t.user_id) > 0
            THEN SUM(t.amount) / COUNT(DISTINCT t.user_id)
            ELSE 0
        END,
        2
    ) AS spend_per_active_user
FROM users AS u
LEFT JOIN transactions AS t
    ON u.user_id = t.user_id
    AND t.txn_date >= u.signup_date
GROUP BY u.county, u.acquisition_channel
ORDER BY total_volume DESC;

-- Question e: How do monthly signup cohorts perform in user count, activation rate, and valid transaction volume?
SELECT
    STRFTIME('%Y-%m', u.signup_date) AS signup_cohort,
    COUNT(DISTINCT u.user_id) AS cohort_users,
    COUNT(DISTINCT t.user_id) AS activated_users,
    ROUND(
        100.0 * COUNT(DISTINCT t.user_id) / COUNT(DISTINCT u.user_id),
        2
    ) AS activation_rate_pct,
    COUNT(t.txn_id) AS valid_transactions,
    ROUND(COALESCE(SUM(t.amount), 0), 2) AS total_volume
FROM users AS u
LEFT JOIN transactions AS t
    ON u.user_id = t.user_id
    AND t.txn_date >= u.signup_date
GROUP BY STRFTIME('%Y-%m', u.signup_date)
ORDER BY signup_cohort;

-- Question f: How do experiment Group A and Group B compare on conversion rate and post-signup transaction volume?
SELECT
    e.group,
    COUNT(DISTINCT e.user_id) AS total_users,
    SUM(e.converted) AS converted_users,
    ROUND(100.0 * AVG(e.converted), 2) AS conversion_rate_pct,
    COUNT(t.txn_id) AS valid_transactions,
    ROUND(COALESCE(SUM(t.amount), 0), 2) AS total_volume
FROM experiment AS e
JOIN users AS u
    ON e.user_id = u.user_id
LEFT JOIN transactions AS t
    ON e.user_id = t.user_id
    AND t.txn_date >= u.signup_date
GROUP BY e.group
ORDER BY e.group;

-- Question g: How does monthly valid transaction volume change month-over-month and classify growth tiers using a CTE, CASE WHEN, and LAG?
WITH monthly_metrics AS (
    SELECT
        STRFTIME('%Y-%m', t.txn_date) AS txn_month,
        COUNT(*) AS valid_transactions,
        ROUND(SUM(t.amount), 2) AS monthly_volume
    FROM transactions AS t
    JOIN users AS u
        ON t.user_id = u.user_id
    WHERE t.txn_date >= u.signup_date
    GROUP BY STRFTIME('%Y-%m', t.txn_date)
),
monthly_with_lag AS (
    SELECT
        txn_month,
        valid_transactions,
        monthly_volume,
        LAG(monthly_volume) OVER (ORDER BY txn_month) AS prev_month_volume
    FROM monthly_metrics
)
SELECT
    txn_month,
    valid_transactions,
    monthly_volume,
    prev_month_volume,
    ROUND(monthly_volume - prev_month_volume, 2) AS mom_volume_change,
    ROUND(
        100.0 * (monthly_volume - prev_month_volume) / NULLIF(prev_month_volume, 0),
        2
    ) AS mom_growth_pct,
    CASE
        WHEN prev_month_volume IS NULL THEN 'Baseline Month'
        WHEN monthly_volume > prev_month_volume * 1.05 THEN 'Strong Growth (>5%)'
        WHEN monthly_volume >= prev_month_volume THEN 'Modest Growth (0-5%)'
        ELSE 'Contraction (<0%)'
    END AS growth_status
FROM monthly_with_lag
ORDER BY txn_month;

-- Question h: How does each signup cohort's valid transaction volume change from one transaction month to the next using a CTE, CASE WHEN, and LAG?
WITH cohort_monthly_spend AS (
    SELECT
        STRFTIME('%Y-%m', u.signup_date) AS signup_cohort,
        STRFTIME('%Y-%m', t.txn_date) AS txn_month,
        COUNT(*) AS valid_transactions,
        ROUND(SUM(t.amount), 2) AS cohort_month_volume
    FROM transactions AS t
    JOIN users AS u
        ON t.user_id = u.user_id
    WHERE t.txn_date >= u.signup_date
    GROUP BY STRFTIME('%Y-%m', u.signup_date), STRFTIME('%Y-%m', t.txn_date)
),
cohort_lagged AS (
    SELECT
        signup_cohort,
        txn_month,
        valid_transactions,
        cohort_month_volume,
        LAG(cohort_month_volume) OVER (
            PARTITION BY signup_cohort
            ORDER BY txn_month
        ) AS prev_month_volume
    FROM cohort_monthly_spend
)
SELECT
    signup_cohort,
    txn_month,
    valid_transactions,
    cohort_month_volume,
    prev_month_volume,
    ROUND(cohort_month_volume - prev_month_volume, 2) AS volume_change_vs_prev_month,
    CASE
        WHEN prev_month_volume IS NULL THEN 'Initial Active Month'
        WHEN cohort_month_volume > prev_month_volume THEN 'Expanding'
        WHEN cohort_month_volume = prev_month_volume THEN 'Flat'
        ELSE 'Contracting'
    END AS spend_trend
FROM cohort_lagged
ORDER BY signup_cohort, txn_month;
