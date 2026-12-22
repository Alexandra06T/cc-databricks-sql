-- check the metadata csv can be read
SELECT *
FROM read_files(
    '/Volumes/dbw_medleaf/bronze/v_medleaf/metadata_files/metadata_initial_batch.csv',
    format => 'csv',
    header => true
);

-- create the metadata table in the bronze schema
CREATE OR REPLACE TABLE
    dbw_medleaf.bronze.med_metadata
USING DELTA
AS
SELECT
    *,
    current_timestamp() AS ingestion_timestamp,
    'initial_batch' AS ingestion_batch_id,
    'metadata_initial_batch.csv' AS source_file
FROM read_files(
    '/Volumes/dbw_medleaf/bronze/v_medleaf/metadata_files/metadata_initial_batch.csv',
    format => 'csv',
    header => true
);

SELECT *
FROM dbw_medleaf.bronze.med_metadata;