{% test assert_satellite_change_logic(model, hash_diff_column, hk_column, load_ts_column) %}

with validation as (

    SELECT *,
       LAG( {{ hash_diff_column }} ) OVER (
            PARTITION BY {{ hk_column }}
            ORDER BY {{ load_ts_column }} DESC
        ) AS prev_hash_diff
    FROM {{ model }}

)

SELECT *
FROM validation
WHERE prev_hash_diff = {{ hash_diff_column }}


{% endtest %}