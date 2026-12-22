-- SILVER TIER: Incremental batch ingestion

MERGE INTO dbw_medleaf.silver.parsed_leaflets AS target

USING (

    WITH txt_files AS (

        SELECT
            CAST(content AS STRING) AS content,
            _metadata AS md

        FROM READ_FILES(
            '/Volumes/dbw_medleaf/bronze/v_medleaf/texts/',
            format => 'binaryFile'
        )

    ),

    matched_documents AS (

        SELECT
            m.medicine_id,
            m.medicine_name,
            m.manufacturer,
            m.ema_pdf_url,
            t.md.file_name,
            t.md.file_path,
            t.content

        FROM dbw_medleaf.bronze.med_metadata m

        INNER JOIN txt_files t

            ON LOWER(TRIM(LEFT(m.pdf_file_name, GREATEST(LENGTH(m.pdf_file_name) - 4, 0))))
            = LOWER(TRIM(LEFT(t.md.file_name, GREATEST(LENGTH(t.md.file_name) - 4, 0))))
    )

    SELECT
        medicine_id,
        medicine_name,
        manufacturer,
        ema_pdf_url,
        content,
        current_timestamp() AS parsed_at

    FROM matched_documents

) AS source

ON target.medicine_id = source.medicine_id

WHEN NOT MATCHED THEN INSERT (
    medicine_id,
    medicine_name,
    manufacturer,
    ema_pdf_url,
    content,
    parsed_at
)
VALUES (
    source.medicine_id,
    source.medicine_name,
    source.manufacturer,
    source.ema_pdf_url,
    source.content,
    source.parsed_at
);