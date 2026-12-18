# Financial Expense Analysis

A beginner-friendly portfolio project demonstrating a complete personal-finance data analysis workflow using **Python, NumPy, Pandas, MySQL, Excel and Jupyter Notebook**.

> **Dataset notice:** The included transactions are synthetic sample data created for this portfolio project. Currency is Nepalese rupees (NPR). Do not present the figures as real personal financial records.

## Business objective
Analyze a year of household-style transactions to understand income, expenses, monthly savings, spending categories and practical opportunities to control discretionary spending.

## Tools
- Python 3
- NumPy and Pandas
- Jupyter Notebook
- MySQL 8+
- Microsoft Excel

## Project structure
```text
financial-expense-analysis/
├── data/
│   ├── transactions_raw.csv
│   └── transactions_clean.csv
├── notebooks/
│   └── financial_expense_analysis.ipynb
├── sql/
│   └── analysis_queries.sql
├── excel/
│   └── financial_analysis_summary.xlsx
├── outputs/
│   ├── category_summary.csv
│   ├── key_findings.csv
│   └── monthly_summary.csv
└── README.md
```

## Questions answered
1. How much income and expense was recorded each month?
2. What were monthly savings and savings rate?
3. Which categories contributed most to spending?
4. Which month had the highest expenses?
5. Which payment methods were used most?
6. Where could a person review flexible spending?

## Data cleaning
- Removed duplicate transaction IDs.
- Converted dates and amounts to appropriate data types.
- Removed rows missing essential fields.
- Filled missing payment method and notes values with `Unknown` and an empty string.
- Added month, transaction type and signed amount fields.

## Key findings from the included sample
- Total recorded income was NPR 689,458; total recorded expenses were NPR 558,742.
- Net savings across the sample period were NPR 130,716.
- Housing was the largest expense category at NPR 218,335 (39.1% of recorded expenses).
- Average monthly savings rate was 18.5% across the 12-month sample.
- The highest-spend month was 2025-08 (NPR 50,207 in expenses).

These findings are calculated from the included synthetic dataset. Re-run the notebook if you change the data.

## How to run
1. Download or clone this repository.
2. Install dependencies:
   ```bash
   pip install pandas numpy jupyter openpyxl
   ```
3. Open `notebooks/financial_expense_analysis.ipynb` in Jupyter.
4. Run all cells from top to bottom.
5. Open `excel/financial_analysis_summary.xlsx` for the Excel summary.
6. To use MySQL, create the database/table using `sql/analysis_queries.sql`, then import `data/transactions_clean.csv` into the table. Map the CSV `date` column to SQL `transaction_date`; the `transaction_type` column is already included.

## Excel workbook
The workbook includes:
- Clean transaction data formatted as an Excel table.
- Monthly income, expense, savings and savings-rate summary.
- Category and payment-method summaries.
- Key findings.
- Monthly income-vs-expense and savings charts.

The summary sheets are **PivotTable-ready**. To create a native Excel PivotTable, select the `Clean Transactions` table, choose **Insert → PivotTable**, and use `month` or `category` as Rows and `amount` as Values. Filter `transaction_type` to compare income and expenses.

## SQL analysis
`sql/analysis_queries.sql` includes queries for:
- Monthly income, expenses and savings.
- Highest-spending categories and percentage share.
- Highest-expense month.
- Payment-method breakdown.
- Average transaction amount by category.
- Discretionary spending review.

## Suggested portfolio talking points
- Explain why duplicate IDs were removed and why missing amounts were excluded rather than guessed.
- Explain how `groupby`, `pivot_table`, `np.where` and conditional aggregation work.
- Discuss the difference between savings amount and savings rate.
- Describe recommendations as opportunities to investigate, not guaranteed outcomes.

## Limitations and next steps
This is a small synthetic one-year dataset. It does not model transfers, credit-card repayments, debt, taxes, inflation or investment returns. A next iteration could add a budget-vs-actual table, recurring-payment detection, and a larger multi-year dataset.

## Author
Add your name, LinkedIn profile and GitHub username here before publishing.
