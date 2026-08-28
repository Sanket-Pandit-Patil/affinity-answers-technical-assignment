-- =============================================================================
-- Affinity Answers Technical Assignment - Question 2: SQL & Database Queries
-- Author: Sanket Patil
-- Target Database: Rfam Public MySQL Database (mysql-rfam-public.ebi.ac.uk:4497)
-- Database Name: Rfam
-- =============================================================================

USE Rfam;

-- -----------------------------------------------------------------------------
-- Question 2.A: Determine how many types of Acacia plants are present in the
--               taxonomy table. Return the result as a clearly named column.
-- -----------------------------------------------------------------------------
-- Explanation:
-- In biological taxonomy, Acacia is a genus of flowering plants. In the Rfam
-- taxonomy table, the 'species' column contains species names starting with
-- the genus name (e.g., 'Acacia pycnantha', 'Acacia dealbata').
-- Filtering by `species LIKE 'Acacia%'` counts all distinct Acacia species entries.

SELECT 
    COUNT(*) AS acacia_plant_types
FROM 
    taxonomy
WHERE 
    species LIKE 'Acacia%';


-- -----------------------------------------------------------------------------
-- Question 2.B: Determine which type of wheat has the longest DNA sequence.
--               Use information from the rfamseq and taxonomy tables.
--               Return the relevant wheat type and its DNA sequence length.
-- -----------------------------------------------------------------------------
-- Explanation:
-- Wheat species belong to the genus Triticum and common names containing 'wheat'
-- (such as 'Triticum durum (durum wheat)'). We join 'rfamseq' (which records length)
-- with 'taxonomy' on 'ncbi_id'. We filter species containing '%wheat%', aggregate
-- by species to compute the maximum sequence length, and order descending to
-- retrieve the single record with the longest sequence length.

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


-- -----------------------------------------------------------------------------
-- Question 2.C: Generate a paginated list containing:
--               - Family name (family.rfam_id)
--               - Family accession (family.rfam_acc)
--               - Maximum DNA sequence length (MAX(rfamseq.length))
--               Only include families where DNA sequence length > 1,000,000.
--               Sorted by maximum DNA sequence length descending.
--               Page size = 15 results. Return the 9th page of results.
-- -----------------------------------------------------------------------------
-- Pagination Logic:
-- Page 1  -> rows 1-15   (OFFSET 0,  LIMIT 15)
-- Page 2  -> rows 16-30  (OFFSET 15, LIMIT 15)
-- ...
-- Page 9  -> rows 121-135 (OFFSET (9 - 1) * 15 = 120, LIMIT 15)
--
-- Explanation:
-- We join 'family' with 'full_region' (which links family accession 'rfam_acc'
-- to sequence accession 'rfamseq_acc') and 'rfamseq' (which contains sequence 'length').
-- We filter sequence length > 1,000,000, group by family accession and name, sort
-- descending by the maximum sequence length, and apply pagination offset 120 with limit 15.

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
