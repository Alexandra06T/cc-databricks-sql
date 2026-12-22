MERGE INTO dbw_medleaf.gold.simplified_leaflets AS target

USING (

    WITH simplified AS (

        SELECT
            s.medicine_id,
            ai_query(
            'system.ai.gpt-oss-20b',

            CONCAT(
                'You are provided with medicine package leaflets. They are dificult to read, with complex language. Your task is to make the leaflet simple and comprehensible, even to people with limited health literacy skills. You will have to include the information regarding what the medicine is, what it is used for, how it works, how to take it, use in children and adolescents, use during pregnancy and breast-feeding, effects on driving and using machines. You are allowed to use only the information provided in the leaflet. Do not invent anything. If you don\'t find relevant information for some topic, don\'t write anything for it. Your answer should be clear and concise.\n\nSOURCE LEAFLET:\n',
                content
            ),
            modelParameters => named_struct(
                'max_tokens', 4000
            )

        ) AS simplification_result

        FROM dbw_medleaf.silver.parsed_leaflets s

        WHERE s.content IS NOT NULL
          AND NOT EXISTS (
              SELECT 1
              FROM dbw_medleaf.gold.simplified_leaflets g
              WHERE g.medicine_id = s.medicine_id
          )
    )

    SELECT
        medicine_id,
        simplification_result,
        current_timestamp() AS simplification_timestamp
    FROM simplified


) AS source

ON target.medicine_id = source.medicine_id

WHEN NOT MATCHED THEN INSERT (
    medicine_id,
    simplification_result,
    simplification_timestamp
)
VALUES (
    source.medicine_id,
    source.simplification_result,
    current_timestamp()
);