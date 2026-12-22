MERGE INTO dbw_medleaf.gold.medication_profiles AS target

USING (
    SELECT
        s.medicine_id,
        s.medicine_name,
        s.manufacturer,
        s.ema_pdf_url,
        ai_extract(
            content,

            '{
            "active_substances": {
                "type": "string",
                "description": "Active substance or substances."
            },
            "strength": {
                "type": "string",
                "description": "Strength and unit of the active substance or substances."
            },
            "pharmaceutical_form": {
                "type": "string",
                "description": "Pharmaceutical form, such as tablet, capsule, oral solution or injection."
            },
            "route_of_administration": {
                "type": "string",
                "description": "Route of administration explicitly stated in the leaflet, such as oral."
            },
            "therapeutic_indications": {
                "type": "string",
                "description": "Conditions or symptoms for which the medicine is authorised."
            },
            "contraindications": {
                "type": "string",
                "description": "Situations in which the medicine must not be used."
            },
            "warnings_and_precautions": {
                "type": "string",
                "description": "Warnings and precautions patients should know before or during use."
            },
            "side_effects": {
                "type": "array",
                "description": "Reported undesirable effects, including their frequency when stated.",
                "items": {
                "type": "object",
                "properties": {
                    "side_effect": {"type": "string"},
                    "frequency": {"type": "string"}
                }
                }
            },
            "interactions": {
                "type": "string",
                "description": "Interactions with other medicines, foods or substances."
            },
            "storage_conditions": {
                "type": "string",
                "description": "Storage instructions and any temperature or expiry-related conditions."
            }
            }',

            options => map(
                'version', '2.1',
                'enableCitations', 'true',
                'enableConfidenceScores', 'true',
                'instructions',
                'You are provided with medicine package leaflets. Your output will include only the information found in the document. You are not allowed to invent anything. If you don\t find relevant information for an extraction, let the field empty.'
            )

        ) AS extraction_result,

        current_timestamp() AS extraction_timestamp

    FROM dbw_medleaf.silver.parsed_leaflets s

    WHERE s.content IS NOT NULL
      AND NOT EXISTS (
          SELECT 1
          FROM dbw_medleaf.gold.medication_profiles p
          WHERE p.medicine_id = s.medicine_id
      )
) AS source

ON target.medicine_id = source.medicine_id

WHEN NOT MATCHED THEN INSERT (
    medicine_id,
    extraction_result,
    extraction_timestamp
)
VALUES (
    source.medicine_id,
    source.extraction_result,
    source.extraction_timestamp
);