MERGE INTO dbw_medleaf.gold.medication_classifications AS target

USING (

    WITH classification AS (

        SELECT
            medicine_id,
            ai_classify(
            CONCAT(
                'Active substances: ',
                COALESCE(
                    extraction_result:response:active_substances.value::STRING,
                    'Not specified'
                ),
                '\nTherapeutic indications: ',
                COALESCE(
                    extraction_result:response:therapeutic_indications.value::STRING,
                    'Not specified'
                )
            ),

            '{
              "Digestion & Metabolism": "Medicines used for digestive system and metabolic disorders",
              "Blood & Circulation": "Medicines used for blood disorders or affecting blood coagulation.",
              "Heart & Blood Pressure": "Medicines used for diseases of the heart and circulatory system.",
              "Skin Care & Conditions": "Medicines used for skin conditions.",
              "Reproductive & Urinary Health": "Medicines used for kidney, urinary tract or reproductive system conditions.",
              "Hormones & Thyroid": "Systemic hormonal preparations, medicines used for hormonal disorders.",
              "Infections & Immune Defense": "Medicines used for immune system disorders.",
              "Cancer & Immune Conditions": "Chemotherapy and autoimmune treatments",
              "Bones, Joints & Muscles": "Medicines used for bone, joint and muscle conditions.",
              "Brain, Nerves & Mental Health": "Medicines used for neurological or psychiatric conditions.",
              "Parasites & Worms": "Medicines used for parasitic infections",
              "Lungs, Breathing & Allergies": "Medicines used for diseases of the lungs and respiratory tract.",
              "Eyes & Ears": "Medicines used for eye and ear conditions.",
              "Other": "Medicines that do not fit another therapeutic area."
            }',

            MAP(
                'version', '2.1',
                'enableConfidenceScores', 'true',
                'enableRationales', 'true',
                'multilabel', 'true',
                'instructions',
                'You are provided with medicine package leaflets. You have to classify each medicine in one therapeutic area according to the information found in the leaflet. Each medicine may be classified in one or more areas, including "Other"'
            )

        ) AS classification_result
   
        FROM dbw_medleaf.gold.medication_profiles

    )

    SELECT
        c.medicine_id,
        x.value:value::STRING AS therapeutic_area,
        x.value:confidence_score::DOUBLE AS confidence_score,
        x.value:rationale::STRING AS rationale,
        current_timestamp() AS  classification_timestamp

    FROM classification c,

    LATERAL variant_explode(
        c.classification_result:response
    ) AS x

) AS source

ON target.medicine_id = source.medicine_id
AND target.therapeutic_area = source.therapeutic_area

WHEN NOT MATCHED THEN INSERT (
    medicine_id,
    therapeutic_area,
    confidence_score,
    rationale,
    classification_timestamp
)
VALUES (
    source.medicine_id,
    source.therapeutic_area,
    source.confidence_score,
    source.rationale,
    source.classification_timestamp
);