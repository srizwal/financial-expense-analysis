-- =====================================================================
-- Financial Expense Analysis 2025 - MySQL queries
-- Data: data/transactions_clean.csv  (SYNTHETIC data, amounts in NPR)
-- Tested on MySQL 8.0. Queries marked "MySQL 8+" use window functions.
-- =====================================================================


-- ---------------------------------------------------------------------
-- PART 1: CREATE DATABASE AND TABLE
-- ---------------------------------------------------------------------

CREATE DATABASE IF NOT EXISTS financial_analysis;
USE financial_analysis;

DROP TABLE IF EXISTS transactions;

CREATE TABLE transactions (
    transaction_id    VARCHAR(10)   NOT NULL,
    transaction_date  DATE          NOT NULL,
    month_number      TINYINT       NOT NULL,
    month_name        VARCHAR(15)   NOT NULL,
    description       VARCHAR(100),
    category          VARCHAR(50)   NOT NULL,
    transaction_type  VARCHAR(10)   NOT NULL,   -- 'Income' or 'Expense'
    amount_npr        INT           NOT NULL,
    payment_method    VARCHAR(30)   NOT NULL,
    PRIMARY KEY (transaction_id)
);


-- ---------------------------------------------------------------------
-- PART 2: LOAD THE CSV FILE
-- ---------------------------------------------------------------------
-- Option A (easiest for beginners): MySQL Workbench
--   Right-click the "transactions" table > Table Data Import Wizard >
--   choose data/transactions_clean.csv > keep the default column mapping.
--
-- Option B: LOAD DATA command. Change the file path to your own path.
--   You may need to run:  SET GLOBAL local_infile = 1;
--   and connect with the local-infile option turned on.
--
-- LOAD DATA LOCAL INFILE 'C:/path/to/financial-expense-analysis/data/transactions_clean.csv'
-- INTO TABLE transactions
-- FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
-- LINES TERMINATED BY '\n'
-- IGNORE 1 ROWS;


-- ---------------------------------------------------------------------
-- PART 3: CHECK THAT THE DATA LOADED CORRECTLY
-- ---------------------------------------------------------------------

-- 3.1 Number of rows (should be 431)
SELECT COUNT(*) AS total_rows
FROM transactions;

-- 3.2 First and last date (should be inside 2025)
SELECT MIN(transaction_date) AS first_date,
       MAX(transaction_date) AS last_date
FROM transactions;

-- 3.3 Rows per transaction type
SELECT transaction_type,
       COUNT(*) AS rows_count
FROM transactions
GROUP BY transaction_type;

-- 3.4 Any repeated transaction IDs? (should return no rows)
SELECT transaction_id, COUNT(*) AS times_found
FROM transactions
GROUP BY transaction_id
HAVING COUNT(*) > 1;


-- ---------------------------------------------------------------------
-- PART 4: OVERALL NUMBERS
-- ---------------------------------------------------------------------

-- 4.1 Total income, expenses, savings and savings rate for the year
SELECT
    SUM(CASE WHEN transaction_type = 'Income'  THEN amount_npr ELSE 0 END) AS total_income,
    SUM(CASE WHEN transaction_type = 'Expense' THEN amount_npr ELSE 0 END) AS total_expenses,
    SUM(CASE WHEN transaction_type = 'Income'  THEN amount_npr ELSE 0 END)
      - SUM(CASE WHEN transaction_type = 'Expense' THEN amount_npr ELSE 0 END) AS total_savings,
    ROUND(
        (SUM(CASE WHEN transaction_type = 'Income'  THEN amount_npr ELSE 0 END)
          - SUM(CASE WHEN transaction_type = 'Expense' THEN amount_npr ELSE 0 END))
        * 100
        / SUM(CASE WHEN transaction_type = 'Income' THEN amount_npr ELSE 0 END), 1
    ) AS savings_rate_pct
FROM transactions;


-- ---------------------------------------------------------------------
-- PART 5: MONTHLY ANALYSIS
-- ---------------------------------------------------------------------

-- 5.1 Monthly income, expenses, savings and savings rate
SELECT
    month_number,
    month_name,
    SUM(CASE WHEN transaction_type = 'Income'  THEN amount_npr ELSE 0 END) AS total_income,
    SUM(CASE WHEN transaction_type = 'Expense' THEN amount_npr ELSE 0 END) AS total_expenses,
    SUM(CASE WHEN transaction_type = 'Income'  THEN amount_npr ELSE 0 END)
      - SUM(CASE WHEN transaction_type = 'Expense' THEN amount_npr ELSE 0 END) AS savings,
    ROUND(
        (SUM(CASE WHEN transaction_type = 'Income'  THEN amount_npr ELSE 0 END)
          - SUM(CASE WHEN transaction_type = 'Expense' THEN amount_npr ELSE 0 END))
        * 100
        / SUM(CASE WHEN transaction_type = 'Income' THEN amount_npr ELSE 0 END), 1
    ) AS savings_rate_pct
FROM transactions
GROUP BY month_number, month_name
ORDER BY month_number;

-- 5.2 Save the monthly query as a view so it can be reused below
CREATE OR REPLACE VIEW monthly_summary AS
SELECT
    month_number,
    month_name,
    SUM(CASE WHEN transaction_type = 'Income'  THEN amount_npr ELSE 0 END) AS total_income,
    SUM(CASE WHEN transaction_type = 'Expense' THEN amount_npr ELSE 0 END) AS total_expenses,
    SUM(CASE WHEN transaction_type = 'Income'  THEN amount_npr ELSE 0 END)
      - SUM(CASE WHEN transaction_type = 'Expense' THEN amount_npr ELSE 0 END) AS savings,
    ROUND(
        (SUM(CASE WHEN transaction_type = 'Income'  THEN amount_npr ELSE 0 END)
          - SUM(CASE WHEN transaction_type = 'Expense' THEN amount_npr ELSE 0 END))
        * 100
        / SUM(CASE WHEN transaction_type = 'Income' THEN amount_npr ELSE 0 END), 1
    ) AS savings_rate_pct
FROM transactions
GROUP BY month_number, month_name;

-- 5.3 Month with the highest expenses
SELECT month_name, total_expenses
FROM monthly_summary
ORDER BY total_expenses DESC
LIMIT 1;

-- 5.4 Month with the lowest savings rate
SELECT month_name, savings_rate_pct
FROM monthly_summary
ORDER BY savings_rate_pct ASC
LIMIT 1;

-- 5.5 Months where the savings rate was below 10%
SELECT month_name, total_income, total_expenses, savings_rate_pct
FROM monthly_summary
WHERE savings_rate_pct < 10
ORDER BY month_number;

-- 5.6 Months where expenses were higher than income (empty result = none)
SELECT month_name, total_income, total_expenses
FROM monthly_summary
WHERE total_expenses > total_income;

-- 5.7 Running total of savings through the year (MySQL 8+)
SELECT
    month_number,
    month_name,
    savings,
    SUM(savings) OVER (ORDER BY month_number) AS cumulative_savings
FROM monthly_summary
ORDER BY month_number;


-- ---------------------------------------------------------------------
-- PART 6: SPENDING BY CATEGORY (expenses only)
-- ---------------------------------------------------------------------

-- 6.1 Total spent in each category, with share of all expenses
SELECT
    category,
    SUM(amount_npr)          AS total_spent,
    COUNT(*)                 AS transactions,
    ROUND(AVG(amount_npr))   AS avg_per_transaction,
    ROUND(
        SUM(amount_npr) * 100
        / (SELECT SUM(amount_npr) FROM transactions WHERE transaction_type = 'Expense'), 1
    ) AS pct_of_expenses
FROM transactions
WHERE transaction_type = 'Expense'
GROUP BY category
ORDER BY total_spent DESC;

-- 6.2 Top 5 categories
SELECT category, SUM(amount_npr) AS total_spent
FROM transactions
WHERE transaction_type = 'Expense'
GROUP BY category
ORDER BY total_spent DESC
LIMIT 5;

-- 6.3 Spending by category for each month (a few main categories)
SELECT
    month_number,
    month_name,
    SUM(CASE WHEN category = 'Rent'          THEN amount_npr ELSE 0 END) AS rent,
    SUM(CASE WHEN category = 'Groceries'     THEN amount_npr ELSE 0 END) AS groceries,
    SUM(CASE WHEN category = 'Transport'     THEN amount_npr ELSE 0 END) AS transport,
    SUM(CASE WHEN category = 'Dining Out'    THEN amount_npr ELSE 0 END) AS dining_out,
    SUM(CASE WHEN category = 'Shopping'      THEN amount_npr ELSE 0 END) AS shopping,
    SUM(CASE WHEN category = 'Festival & Gifts' THEN amount_npr ELSE 0 END) AS festival_gifts
FROM transactions
WHERE transaction_type = 'Expense'
GROUP BY month_number, month_name
ORDER BY month_number;

-- 6.4 The 10 biggest single expenses
SELECT transaction_date, description, category, amount_npr, payment_method
FROM transactions
WHERE transaction_type = 'Expense'
ORDER BY amount_npr DESC
LIMIT 10;

-- 6.5 Categories where the average purchase is above NPR 3,000
SELECT category, ROUND(AVG(amount_npr)) AS avg_per_transaction, COUNT(*) AS transactions
FROM transactions
WHERE transaction_type = 'Expense'
GROUP BY category
HAVING AVG(amount_npr) > 3000
ORDER BY avg_per_transaction DESC;


-- ---------------------------------------------------------------------
-- PART 7: SPENDING BY PAYMENT METHOD (expenses only)
-- ---------------------------------------------------------------------

-- 7.1 Total, count and share for each payment method
SELECT
    payment_method,
    SUM(amount_npr)          AS total_spent,
    COUNT(*)                 AS transactions,
    ROUND(AVG(amount_npr))   AS avg_per_transaction,
    ROUND(
        SUM(amount_npr) * 100
        / (SELECT SUM(amount_npr) FROM transactions WHERE transaction_type = 'Expense'), 1
    ) AS pct_of_expenses
FROM transactions
WHERE transaction_type = 'Expense'
GROUP BY payment_method
ORDER BY total_spent DESC;

-- 7.2 Which payment methods are used for Groceries?
SELECT payment_method, COUNT(*) AS transactions, SUM(amount_npr) AS total_spent
FROM transactions
WHERE transaction_type = 'Expense' AND category = 'Groceries'
GROUP BY payment_method
ORDER BY total_spent DESC;

-- 7.3 Cash versus non-cash spending
SELECT
    CASE WHEN payment_method = 'Cash' THEN 'Cash' ELSE 'Not cash' END AS cash_or_not,
    SUM(amount_npr) AS total_spent,
    COUNT(*)        AS transactions
FROM transactions
WHERE transaction_type = 'Expense'
GROUP BY cash_or_not;


-- ---------------------------------------------------------------------
-- PART 8: INCOME ANALYSIS
-- ---------------------------------------------------------------------

-- 8.1 Income by source
SELECT category AS income_source,
       SUM(amount_npr) AS total_income,
       COUNT(*)        AS payments
FROM transactions
WHERE transaction_type = 'Income'
GROUP BY category
ORDER BY total_income DESC;


-- ---------------------------------------------------------------------
-- PART 9: EXTRA CHECKS
-- ---------------------------------------------------------------------

-- 9.1 Spending by day of the week
SELECT
    DAYNAME(transaction_date)  AS day_name,
    COUNT(*)                   AS transactions,
    SUM(amount_npr)            AS total_spent
FROM transactions
WHERE transaction_type = 'Expense'
GROUP BY DAYNAME(transaction_date), DAYOFWEEK(transaction_date)
ORDER BY DAYOFWEEK(transaction_date);

-- 9.2 Transactions that were missing a category or payment method in the raw file
SELECT transaction_id, transaction_date, description, category, payment_method, amount_npr
FROM transactions
WHERE category = 'Uncategorized' OR payment_method = 'Unknown'
ORDER BY transaction_date;
