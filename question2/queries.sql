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
