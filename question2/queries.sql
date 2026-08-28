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
