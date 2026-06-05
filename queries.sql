### Query Set 1 — Age Group Risk

-- Q1: Disease rate by age group
SELECT
    age_group,
    COUNT(*) AS total_patients,
    SUM(has_disease) AS disease_count,
    ROUND(AVG(has_disease) * 100, 1) AS disease_rate_pct
FROM heart_disease
GROUP BY age_group
ORDER BY
    CASE age_group
        WHEN 'Under 40' THEN 1
        WHEN '40-49'    THEN 2
        WHEN '50-59'    THEN 3
        WHEN '60-69'    THEN 4
        WHEN '70+'      THEN 5
    END;



-- Q2: Average age of patients with vs without disease
SELECT
    CASE WHEN has_disease = 1 THEN 'Has disease' ELSE 'No disease' END AS group_label,
    ROUND(AVG(age), 1) AS avg_age,
    MIN(age) AS youngest,
    MAX(age) AS oldest,
    COUNT(*) AS total
FROM heart_disease
GROUP BY has_disease;


-- Q3: Distribution of disease severity (num 0-4) by age group
SELECT
    age_group,
    num AS severity,
    COUNT(*) AS patient_count
FROM heart_disease
GROUP BY age_group, num
ORDER BY age_group, num;

---

### Query Set 2 — Gender Risk


-- Q1: Disease rate by gender
SELECT
    sex,
    COUNT(*) AS total_patients,
    SUM(has_disease) AS disease_count,
    ROUND(AVG(has_disease) * 100, 1) AS disease_rate_pct
FROM heart_disease
GROUP BY sex
ORDER BY disease_rate_pct DESC;




-- Q2: Gender + age group cross-analysis 
SELECT
    sex,
    age_group,
    COUNT(*) AS total,
    SUM(has_disease) AS with_disease,
    ROUND(AVG(has_disease) * 100, 1) AS disease_rate_pct
FROM heart_disease
GROUP BY sex, age_group
ORDER BY sex,
    CASE age_group
        WHEN 'Under 40' THEN 1
        WHEN '40-49'    THEN 2
        WHEN '50-59'    THEN 3
        WHEN '60-69'    THEN 4
        WHEN '70+'      THEN 5
    END;


-- Q3: Average age at diagnosis, by gender
SELECT
    sex,
    ROUND(AVG(age) FILTER (WHERE has_disease = 1), 1) AS avg_age_with_disease,
    ROUND(AVG(age) FILTER (WHERE has_disease = 0), 1) AS avg_age_without_disease
FROM heart_disease
GROUP BY sex;


-- Q4: Chest pain type breakdown by gender (key clinical insight)
SELECT
    sex,
    cp AS chest_pain_type,
    COUNT(*) AS total,
    ROUND(AVG(has_disease) * 100, 1) AS disease_rate_pct
FROM heart_disease
GROUP BY sex, cp
ORDER BY sex, disease_rate_pct DESC;


---

### Query Set 3 — Cholesterol Analysis

-- Q1: Disease rate by cholesterol tier
SELECT
    chol_tier,
    COUNT(*) AS total_patients,
    SUM(has_disease) AS disease_count,
    ROUND(AVG(has_disease) * 100, 1) AS disease_rate_pct,
    ROUND(AVG(chol), 1) AS avg_cholesterol
FROM heart_disease
WHERE chol_tier != 'Unknown'
GROUP BY chol_tier
ORDER BY avg_cholesterol;




-- Q2: Average cholesterol in people with vs without disease
SELECT
    CASE WHEN has_disease = 1 THEN 'Has disease' ELSE 'No disease' END AS group_label,
    ROUND(AVG(chol), 1) AS avg_chol,
    ROUND(MIN(chol), 1) AS min_chol,
    ROUND(MAX(chol), 1) AS max_chol,
    COUNT(*) AS total
FROM heart_disease
WHERE chol IS NOT NULL
GROUP BY has_disease;


-- Q3: Cholesterol tier risk broken down by gender
SELECT
    sex,
    chol_tier,
    COUNT(*) AS total,
    ROUND(AVG(has_disease) * 100, 1) AS disease_rate_pct
FROM heart_disease
WHERE chol_tier != 'Unknown'
GROUP BY sex, chol_tier
ORDER BY sex, disease_rate_pct DESC;


-- Q4: Cholesterol tier risk broken down by age group
SELECT
    age_group,
    chol_tier,
    COUNT(*) AS total,
    ROUND(AVG(has_disease) * 100, 1) AS disease_rate_pct
FROM heart_disease
WHERE chol_tier != 'Unknown'
GROUP BY age_group, chol_tier
ORDER BY age_group, disease_rate_pct DESC;


-- Q5: High cholesterol + older age — is it the highest risk combination?
SELECT
    age_group,
    chol_tier,
    sex,
    COUNT(*) AS total,
    ROUND(AVG(has_disease) * 100, 1) AS disease_rate_pct
FROM heart_disease
WHERE chol_tier = 'High (240+)'
GROUP BY age_group, chol_tier, sex
HAVING COUNT(*) >= 5         -- only groups with meaningful sample size
ORDER BY disease_rate_pct DESC
LIMIT 10;


---

### Query Set 4 — Combined High-Risk Profiles


-- Q1: Top 10 highest-risk patient profiles (age group + gender + chol tier)
SELECT
    age_group,
    sex,
    chol_tier,
    COUNT(*) AS total_patients,
    ROUND(AVG(has_disease) * 100, 1) AS disease_rate_pct
FROM heart_disease
WHERE chol_tier != 'Unknown'
GROUP BY age_group, sex, chol_tier
HAVING COUNT(*) >= 5
ORDER BY disease_rate_pct DESC
LIMIT 10;


-- Q2: Risk score summary — who is safest vs most at risk?
SELECT
    age_group,
    sex,
    COUNT(*) AS patients,
    ROUND(AVG(has_disease) * 100, 1) AS risk_pct,
    ROUND(AVG(chol), 1) AS avg_chol,
    ROUND(AVG(age), 1) AS avg_age
FROM heart_disease
GROUP BY age_group, sex
ORDER BY risk_pct DESC;


-- Q3: Dataset source comparison (are certain hospitals higher risk?)
SELECT
    dataset,
    COUNT(*) AS total,
    ROUND(AVG(has_disease) * 100, 1) AS disease_rate_pct,
    ROUND(AVG(age), 1) AS avg_age,
    ROUND(AVG(chol), 1) AS avg_chol
FROM heart_disease
GROUP BY dataset
ORDER BY disease_rate_pct DESC;


-- Q4: Full summary view 
SELECT
    'Age 60-69 males with high cholesterol' AS profile,
    COUNT(*) AS total,
    ROUND(AVG(has_disease) * 100, 1) AS disease_rate_pct
FROM heart_disease
WHERE age_group = '60-69' AND sex = 'Male' AND chol_tier = 'High (240+)'

UNION ALL

SELECT
    'Under 40 females with optimal cholesterol',
    COUNT(*),
    ROUND(AVG(has_disease) * 100, 1)
FROM heart_disease
WHERE age_group = 'Under 40' AND sex = 'Female' AND chol_tier = 'Optimal (<200)'

UNION ALL

SELECT
    'All patients overall',
    COUNT(*),
    ROUND(AVG(has_disease) * 100, 1)
FROM heart_disease;