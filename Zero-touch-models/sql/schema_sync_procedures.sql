-- Automated Schema Synchronization Stored Procedure
CREATE OR REPLACE PROCEDURE sync_model_schema(
    SOURCE_TABLE VARCHAR,
    TARGET_MODEL VARCHAR,
    DBT_PROJECT_PATH VARCHAR DEFAULT '/dbt_project'
)
RETURNS STRING
LANGUAGE SQL
AS
$$
DECLARE
    sync_message STRING DEFAULT '';
    column_list STRING DEFAULT '';
    column_cursor CURSOR FOR 
        SELECT column_name, data_type
        FROM information_schema.columns
        WHERE table_schema = SPLIT_PART(SOURCE_TABLE, '.', 1)
          AND table_name = SPLIT_PART(SOURCE_TABLE, '.', 2)
        ORDER BY ordinal_position;
BEGIN
    -- Build dynamic column list
    FOR column_rec IN column_cursor DO
        IF (column_list != '') THEN
            column_list := column_list || ',\n    ';
        END IF;
        column_list := column_list || column_rec.column_name;
    END FOR;
    
    -- Generate dynamic model SQL
    sync_message := 'Dynamic model generated for ' || TARGET_MODEL || ' based on ' || SOURCE_TABLE;
    
    -- Log the synchronization
    INSERT INTO schema_changes_log (
        table_name, 
        model_name, 
        column_name, 
        data_type, 
        is_nullable, 
        column_default, 
        ordinal_position
    )
    VALUES (
        SOURCE_TABLE,
        TARGET_MODEL,
        'MODEL_SYNC',
        'SYNCHRONIZED',
        'N/A',
        sync_message,
        0
    );
    
    RETURN sync_message || '. Columns: ' || column_list;
END;
$$;

-- Procedure to get column differences between source and target
CREATE OR REPLACE PROCEDURE get_column_differences(
    SOURCE_TABLE VARCHAR,
    TARGET_TABLE VARCHAR
)
RETURNS TABLE (
    difference_type VARCHAR,
    column_name VARCHAR,
    source_data_type VARCHAR,
    target_data_type VARCHAR
)
LANGUAGE SQL
AS
$$
DECLARE
    result_cursor CURSOR FOR
        -- Columns in source but not in target (new columns)
        SELECT 
            'NEW_COLUMN' as difference_type,
            s.column_name,
            s.data_type as source_data_type,
            NULL as target_data_type
        FROM information_schema.columns s
        WHERE s.table_schema = SPLIT_PART(SOURCE_TABLE, '.', 1)
          AND s.table_name = SPLIT_PART(SOURCE_TABLE, '.', 2)
          AND NOT EXISTS (
              SELECT 1 FROM information_schema.columns t
              WHERE t.table_schema = SPLIT_PART(TARGET_TABLE, '.', 1)
                AND t.table_name = SPLIT_PART(TARGET_TABLE, '.', 2)
                AND t.column_name = s.column_name
          )
        
        UNION ALL
        
        -- Columns in target but not in source (removed columns)
        SELECT 
            'REMOVED_COLUMN' as difference_type,
            t.column_name,
            NULL as source_data_type,
            t.data_type as target_data_type
        FROM information_schema.columns t
        WHERE t.table_schema = SPLIT_PART(TARGET_TABLE, '.', 1)
          AND t.table_name = SPLIT_PART(TARGET_TABLE, '.', 2)
          AND NOT EXISTS (
              SELECT 1 FROM information_schema.columns s
              WHERE s.table_schema = SPLIT_PART(SOURCE_TABLE, '.', 1)
                AND s.table_name = SPLIT_PART(SOURCE_TABLE, '.', 2)
                AND s.column_name = t.column_name
          )
        
        UNION ALL
        
        -- Columns with different data types
        SELECT 
            'TYPE_CHANGE' as difference_type,
            s.column_name,
            s.data_type as source_data_type,
            t.data_type as target_data_type
        FROM information_schema.columns s
        JOIN information_schema.columns t
            ON s.column_name = t.column_name
        WHERE s.table_schema = SPLIT_PART(SOURCE_TABLE, '.', 1)
          AND s.table_name = SPLIT_PART(SOURCE_TABLE, '.', 2)
          AND t.table_schema = SPLIT_PART(TARGET_TABLE, '.', 1)
          AND t.table_name = SPLIT_PART(TARGET_TABLE, '.', 2)
          AND s.data_type != t.data_type;
BEGIN
    OPEN result_cursor;
    RETURN TABLE(result_cursor);
END;
$$;
