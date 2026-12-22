MERGE INTO dbw_medleaf.bronze.med_metadata AS target

USING (
    SELECT
        medicine_id,
        medicine_name,
        manufacturer,
        ema_pdf_url,
        pdf_file_name,
        :batch_id AS ingestion_batch_id,
        _metadata AS md,
        current_timestamp() AS ingestion_timestamp

    FROM read_files(
        CONCAT(
            '/Volumes/dbw_medleaf/bronze/v_medleaf/metadata_files/metadata_',
            :batch_id,
            '.csv'
        ),
        format => 'csv',
        header => true
    )
) AS source

ON target.medicine_id = source.medicine_id

WHEN NOT MATCHED THEN INSERT (
    medicine_id,
    medicine_name,
    manufacturer,
    ema_pdf_url,
    pdf_file_name,
    ingestion_batch_id,
    ingestion_timestamp,
    source_file
)
VALUES (
    source.medicine_id,
    source.medicine_name,
    source.manufacturer,
    source.ema_pdf_url,
    source.pdf_file_name,
    source.ingestion_batch_id,
    source.ingestion_timestamp,
    source.md.file_name
);