-- Schema Change Tracking Table
CREATE OR REPLACE TABLE schema_changes_log (
    id NUMBER AUTOINCREMENT PRIMARY KEY,
    table_name VARCHAR(255) NOT NULL,
    model_name VARCHAR(255) NOT NULL,
    column_name VARCHAR(255) NOT NULL,
    data_type VARCHAR(255) NOT NULL,
    is_nullable VARCHAR(10),
    column_default VARCHAR(1000),
    ordinal_position NUMBER,
    tracked_at TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    created_at TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
);

-- Create indexes for better performance
CREATE INDEX IF NOT EXISTS idx_schema_changes_table_name ON schema_changes_log(table_name);
CREATE INDEX IF NOT EXISTS idx_schema_changes_model_name ON schema_changes_log(model_name);
CREATE INDEX IF NOT EXISTS idx_schema_changes_tracked_at ON schema_changes_log(tracked_at);

-- Schema Change Detection Stored Procedure
CREATE OR REPLACE PROCEDURE detect_schema_changes(
    SOURCE_SCHEMA VARCHAR,
    TABLE_NAME VARCHAR
)
RETURNS STRING
LANGUAGE SQL
AS
$$
DECLARE
    result_message STRING DEFAULT '';
    column_cursor CURSOR FOR 
        SELECT 
            column_name,
            data_type,
            is_nullable,
            column_default,
            ordinal_position
        FROM information_schema.columns
        WHERE table_schema = SOURCE_SCHEMA
          AND table_name = TABLE_NAME
        ORDER BY ordinal_position;
    
    prev_column_count NUMBER;
    current_column_count NUMBER;
BEGIN
    -- Get previous column count
    SELECT COUNT(DISTINCT column_name) 
    INTO prev_column_count
    FROM schema_changes_log 
    WHERE table_name = SOURCE_SCHEMA || '.' || TABLE_NAME
      AND DATE(tracked_at) = DATEADD(day, -1, CURRENT_DATE());
    
    -- Get current column count
    SELECT COUNT(*)
    INTO current_column_count
    FROM information_schema.columns
    WHERE table_schema = SOURCE_SCHEMA
      AND table_name = TABLE_NAME;
    
    -- Check for schema changes
    IF (prev_column_count IS NOT NULL AND prev_column_count != current_column_count) THEN
        result_message := 'Schema change detected for table ' || SOURCE_SCHEMA || '.' || TABLE_NAME || 
                         '. Previous columns: ' || prev_column_count || 
                         ', Current columns: ' || current_column_count;
        
        -- Log the change
        INSERT INTO schema_changes_log (
            table_name, 
            model_name, 
            column_name, 
            data_type, 
            is_nullable, 
            column_default, 
            ordinal_position
        )
        SELECT 
            SOURCE_SCHEMA || '.' || TABLE_NAME,
            'SCHEMA_CHANGE_DETECTION',
            'SCHEMA_CHANGE',
            'DETECTED',
            'N/A',
            result_message,
            0;
    ELSE
        result_message := 'No schema changes detected for table ' || SOURCE_SCHEMA || '.' || TABLE_NAME;
    END IF;
    
    RETURN result_message;
END;
$$;
