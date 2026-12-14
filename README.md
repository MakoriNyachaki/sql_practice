# SQL Practice

My SQL revision workspace from luxdevhq academy. I am a data science student. I write queries, check them against known answers and keep everything here.

The goal is simple: write clean, correct SQL and understand why it works.

## Dataset: Umoja SACCO

All exercises use one fictional dataset. Umoja SACCO is a savings and credit co-operative with 8 branches. The data lives in PostgreSQL, in a schema called `umoja_sacco`.

| Table | Rows | What one row is |
|---|---|---|
| `branches` | 8 | A branch |
| `staff` | 42 | An employee |
| `members` | 600 | A SACCO member |
| `loan_products` | 6 | A type of loan and its interest rate |
| `loans` | 628 | A loan taken by a member |
| `repayments` | 6,556 | One monthly instalment on a loan |
| `savings_transactions` | 15,431 | A deposit or withdrawal |

The data runs up to 30 September 2026. I treat that date as "today" in every date question.

## Progress

| Day | Focus | Status |
|---|---|---|
| Day 1 | Foundations: querying, aggregates, joins, set operators, date and string functions | Uploaded |
| Day 2 | To be added | Not started |

### Day 1 sections

- [x] **A:** SELECT, WHERE, ORDER BY, LIMIT, DISTINCT
- [x] **B:** Aggregates, GROUP BY, HAVING
- [x] **C:** Joins (inner, left, right, full, cross, self)
- [x] **D:** Set operators (UNION, INTERSECT, EXCEPT)
- [x] **E:** Date and string functions
- [x] **F:** Combined problems

## Repository structure

```
sql_practice/
├── data/
│   ├── branches.csv
│   ├── staff.csv
│   ├── members.csv
│   ├── loan_products.csv
│   ├── loans.csv
│   ├── repayments.csv
│   └── savings_transactions.csv
├── umoja_sacco_day_1.sql   # Schema setup and Day 1 solutions
└── README.md
```

The `data/` folder holds one CSV file per table. Each file has a header row and matches its table name.

More scripts will be added as I finish each day.

## How to run

1. Create a PostgreSQL database.
2. Run the setup section of `umoja_sacco_day_1.sql`. It creates the schema and the seven tables.
3. Import each CSV from the `data/` folder into the table with the same name. Use this order: `branches`, `staff`, `members`, `loan_products`, `loans`, `repayments`, `savings_transactions`. Tick the header option in your import tool.
4. Confirm the row counts: 8, 42, 600, 6, 628, 6,556 and 15,431.
5. Start each session with:

```sql
SET search_path TO umoja_sacco;
```

The order matters. Foreign keys need the parent rows to exist first.

## Skills practised so far

- Filtering, sorting and removing duplicates
- Grouping with `GROUP BY` and filtering groups with `HAVING`
- Joining across several tables, including self joins
- Keeping unmatched rows with outer joins
- Combining results with `UNION`, `INTERSECT` and `EXCEPT`
- Working with dates and text: `EXTRACT`, `TO_CHAR`, `LEFT`, `UPPER`, `INITCAP`

## Author

**Makori Nyachaki**
Data science student, luxdevhq academy
[GitHub](https://github.com/MakoriNyachaki)
