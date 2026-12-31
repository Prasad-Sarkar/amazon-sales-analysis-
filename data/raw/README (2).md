# Raw data

The original dataset is **not stored in this repository**. The file is 67.3 MB, so it is linked here instead of copied.

## Source

- **Dataset:** Amazon Sale Report, from the Kaggle dataset "Unlock Profits with E-Commerce Sales Data" (published by thedevastator)
- **Download link:** https://www.kaggle.com/datasets/thedevastator/unlock-profits-with-e-commerce-sales-data
- **Licence:** CHECK AND ADD THE LICENCE SHOWN ON THE DATASET PAGE

## How to reproduce the analysis

1. Download the dataset from the link above.
2. Save the CSV in this folder, keeping its original file name.
3. Run the cleaning notebook in the `python/` folder. It reads the raw file and writes the cleaned file.

## About the raw file

| Item | Value |
|---|---|
| File size | 67.3 MB |
| Rows | 128,975 |
| Distinct orders | 120,378 |
| Period | 31 March 2022 to 29 June 2022 (91 days) |

The raw file has known quality issues: blank year and month columns, an unnamed stray column, amounts stored as text with a currency symbol, blank and inconsistent state names, and repeated order IDs for orders with several line items. The data exploration report and the data cleaning log in the `docs/` folder describe each issue and how it was handled.

## Cleaned version

The cleaned file is in `data/cleaned/amazon_sales_cleaned.csv`. It has 128,969 rows after 6 exact duplicate rows were removed.
