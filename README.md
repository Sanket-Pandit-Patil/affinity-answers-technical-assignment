# Affinity Answers - Technical Assignment Solution

**Author:** Sanket Patil  
**Email:** kabaddi1424@gmail.com  
**Repository:** [affinity-answers-technical-assignment](https://github.com/Sanket-Pandit-Patil/affinity-answers-technical-assignment)  
**Topics:** Python Web Scraping • SQL & Relational Databases • Unix Shell Scripting

---

## Overview

This repository contains complete, tested, and maintainable solutions for the **Affinity Answers Full Stack Engineering Take-Home Assignment**. It covers three core questions:

1. **Question 1 (Python Web Scraping):** Dynamic web scraper to extract product names and selling prices from MDComputers for any search query.
2. **Question 2 (SQL & Database):** SQL queries executed against the public Rfam MySQL database (`mysql-rfam-public.ebi.ac.uk:4497`) analyzing species taxonomy and DNA sequence lengths.
3. **Question 3 (Unix Shell Scripting):** Bash shell script processing S&P 500 constituents CSV data, handling quoted CSV fields, extracting founding years, sorting numerically, and rendering tabular output.

---

## Repository Structure

```
technical-assignment/
├── README.md
├── question1/
│   └── scraper.py
├── question2/
│   └── queries.sql
└── question3/
    └── companies.sh
```

---

## Prerequisites

- **Python:** Python 3.8 or higher with `beautifulsoup4` installed.
- **MySQL Client / Python Driver:** MySQL CLI or Python `pymysql` (for running SQL queries against remote database).
- **Unix Shell / Terminal:** Bash shell environment with standard utilities (`curl` or `wget`, `awk`, `sort`, `mktemp`). Works natively on Linux, macOS, WSL, or Git Bash on Windows.

---

## Setup & Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/Sanket-Pandit-Patil/affinity-answers-technical-assignment.git
   cd affinity-answers-technical-assignment
   ```

2. **Install Python dependencies:**
   ```bash
   pip install beautifulsoup4
   ```

---

## Question 1 — Python Web Scraping

### Overview
`question1/scraper.py` accepts a search term, constructs the search URL for MDComputers (`https://mdcomputers.in/index.php?route=product/search&search=<term>`), fetches the HTML with appropriate User-Agent headers to avoid bot blocks, parses product cards using BeautifulSoup, extracts product names and selling prices, and prints formatted output.

### Features
- Accepts search term via CLI arguments or interactive user prompt fallback.
- Uses custom `User-Agent` headers to handle HTTP anti-bot filters.
- Differentiates discounted selling price (`ins`) from strikethrough MRP (`del`).
- Gracefully handles zero search results and network/HTTP failures.
- UTF-8 terminal output support (including `₹` Rupee symbol).

### How to Run

**Command-line argument mode:**
```bash
python question1/scraper.py "external hard drive"
```

**Interactive mode:**
```bash
python question1/scraper.py
# Prompt: Enter search term: external hard drive
```

### Example Output
```text
Fetching product details for: 'external hard drive'...

 Search Results for: 'external hard drive'
================================================================================
Total Products Found: 20

S.No   | Product Name                                         | Selling Price 
--------------------------------------------------------------------------------
1      | Seagate Expansion 1TB External Hard Drive            | ₹9,140        
2      | WD Elements 1TB External Hard Drive                  | ₹9,290        
3      | WD My Passport 1TB External Hard Drive               | ₹9,740        
4      | Seagate One Touch 1TB External Hard Drive            | ₹9,770        
5      | WD Elements 2TB Portable Hard Drive                  | ₹10,990       
...
================================================================================
```

---

## Question 2 — SQL and Database Queries

### Overview
`question2/queries.sql` contains solutions for queries targeting the public **Rfam MySQL Database**:
- **Host:** `mysql-rfam-public.ebi.ac.uk`
- **Port:** `4497`
- **User:** `rfamro` (No password)
- **Database:** `Rfam`

### Summary of Queries

#### A. Count of Acacia Plant Types
```sql
SELECT 
    COUNT(*) AS acacia_plant_types
FROM 
    taxonomy
WHERE 
    species LIKE 'Acacia%';
```
*Result:* Returns `326` distinct Acacia plant species present in the taxonomy table.

#### B. Wheat Type with Longest DNA Sequence
```sql
SELECT 
    t.species AS wheat_type,
    MAX(r.length) AS max_dna_sequence_length
FROM 
    rfamseq r
JOIN 
    taxonomy t ON r.ncbi_id = t.ncbi_id
WHERE 
    t.species LIKE '%wheat%'
GROUP BY 
    t.species
ORDER BY 
    max_dna_sequence_length DESC
LIMIT 1;
```
*Result:* Returns `Triticum durum (durum wheat)` with maximum sequence length of `836,514,780` bp.

#### C. Paginated Family Sequence Lengths (> 1,000,000 bp)
```sql
SELECT 
    f.rfam_id AS family_name,
    f.rfam_acc AS family_accession,
    MAX(r.length) AS max_dna_sequence_length
FROM 
    family f
JOIN 
    full_region fr ON f.rfam_acc = fr.rfam_acc
JOIN 
    rfamseq r ON fr.rfamseq_acc = r.rfamseq_acc
WHERE 
    r.length > 1000000
GROUP BY 
    f.rfam_acc, f.rfam_id
ORDER BY 
    max_dna_sequence_length DESC
LIMIT 15 OFFSET 120;
```
*Result:* Returns Page 9 (results 121–135) of RNA families sorted by maximum sequence length descending.

### How to Run SQL Queries
You can run the script via MySQL command-line client:
```bash
mysql --user rfamro --host mysql-rfam-public.ebi.ac.uk --port 4497 --database Rfam < question2/queries.sql
```

---

## Question 3 — Unix Shell Scripting

### Overview
`question3/companies.sh` is a Unix shell script that accepts a CSV dataset URL as a command-line argument, retrieves the CSV content, parses fields (handling quoted strings containing commas), extracts company name, location, and founding year, sorts by founding year in ascending numeric order, and formats tabular console output.

### Features
- Argument validation: returns exit code `1` if dataset URL argument is missing.
- Download fallback: supports `curl` or `wget`.
- Robust CSV parsing: uses `awk` with `FPAT = "([^,]+)|(\"[^\"]+\")"` to prevent splitting inside quoted fields like `"Saint Paul, Minnesota"`.
- Year extraction: regex matches 4-digit founding year (`[0-9]{4}`).
- Sorting: `sort -t $'\t' -k1,1n` performs numeric sorting on founding year.

### How to Run
Make the script executable and pass the CSV dataset URL:
```bash
chmod +x question3/companies.sh
./question3/companies.sh "https://raw.githubusercontent.com/datasets/s-and-p-500-companies/main/data/constituents.csv"
```

### Example Output
```text
Downloading dataset from: https://raw.githubusercontent.com/datasets/s-and-p-500-companies/main/data/constituents.csv...

FOUNDING YEAR   | COMPANY NAME                                  | HEADQUARTERS LOCATION              
----------------+-----------------------------------------------+------------------------------------
1784            | BNY Mellon                                    | New York City, New York            
1806            | Colgate-Palmolive                             | New York City, New York            
1818            | Bunge Global                                  | Chesterfield, Missouri             
1823            | Consolidated Edison                           | New York City, New York            
...
2024            | GE Vernova                                    | Cambridge, Massachusetts           
2025            | Paramount Skydance Corporation                | Los Angeles, California            
----------------+-----------------------------------------------+------------------------------------
```

---

## Technical Discussion & Design Choices

1. **Python Web Scraper:**
   - **Why `BeautifulSoup`?** Lightweight, reliable HTML parser requiring minimal external dependencies.
   - **Handling 403 Forbidden:** MDComputers checks HTTP request headers; setting a standard browser `User-Agent` allows reliable HTML retrieval.
   - **Handling fallback pages:** When MDComputers encounters zero matches, it returns a homepage layout with "HOT SELLING ITEM". The scraper validates page title/headings before parsing cards.

2. **SQL Optimization:**
   - **Filtering vs HAVING:** Filtering `r.length > 1000000` in the `WHERE` clause reduces intermediate join rows before performing `GROUP BY`.
   - **Pagination Offset Math:** Page 9 with 15 records per page equates to skipping `(9 - 1) * 15 = 120` rows (`OFFSET 120 LIMIT 15`).

3. **Unix Shell Scripting:**
   - **Handling CSV Quotes:** Naïve comma splitting fails on fields like `"City, State"`. AWK's `FPAT` pattern ensures correct multi-word location parsing without third-party CSV libraries.
   - **Robust Year Extraction:** S&P 500 data includes founding notes like `2013 (1888)`. Regex matching extracts the 4-digit numeric year for proper sorting.

---

## Dependencies & Requirements

- `python3`
- `beautifulsoup4`
- `curl` or `wget`
- `awk`, `sort`, `grep`
