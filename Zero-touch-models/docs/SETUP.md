# Installation and Setup Guide

## Prerequisites

Before setting up the Zero-Touch DBT Models project, ensure you have:

1. **Snowflake Account**
   - Admin or appropriate permissions to create schemas, tables, and stored procedures
   - Access to create databases and warehouses

2. **dbt Installation**
   - Python 3.8 or higher
   - dbt-snowflake adapter

3. **Required Tools**
   - Git for version control
   - Code editor (VS Code recommended)

## Step-by-Step Setup

### 1. Environment Setup

```bash
# Create Python virtual environment
python -m venv venv

# Activate virtual environment
# Windows:
venv\Scripts\activate
# macOS/Linux:
source venv/bin/activate

# Install dbt with Snowflake adapter
pip install dbt-snowflake
```

### 2. Snowflake Configuration

#### Create Database and Schema
```sql
-- Connect to Snowflake as SYSADMIN or equivalent
USE ROLE SYSADMIN;

-- Create databases
CREATE DATABASE IF NOT EXISTS ZERO_TOUCH_DEV;
CREATE DATABASE IF NOT EXISTS ZERO_TOUCH_PROD;

-- Create schemas
CREATE SCHEMA IF NOT EXISTS ZERO_TOUCH_DEV.RAW_DATA;
CREATE SCHEMA IF NOT EXISTS ZERO_TOUCH_DEV.STAGING;
CREATE SCHEMA IF NOT EXISTS ZERO_TOUCH_DEV.MARTS;

-- Grant permissions
GRANT USAGE ON DATABASE ZERO_TOUCH_DEV TO ROLE YOUR_ROLE;
GRANT USAGE ON SCHEMA ZERO_TOUCH_DEV.RAW_DATA TO ROLE YOUR_ROLE;
GRANT USAGE ON SCHEMA ZERO_TOUCH_DEV.STAGING TO ROLE YOUR_ROLE;
GRANT USAGE ON SCHEMA ZERO_TOUCH_DEV.MARTS TO ROLE YOUR_ROLE;

GRANT CREATE TABLE ON SCHEMA ZERO_TOUCH_DEV.RAW_DATA TO ROLE YOUR_ROLE;
GRANT CREATE TABLE ON SCHEMA ZERO_TOUCH_DEV.STAGING TO ROLE YOUR_ROLE;
GRANT CREATE TABLE ON SCHEMA ZERO_TOUCH_DEV.MARTS TO ROLE YOUR_ROLE;
```

### 3. dbt Profile Configuration

Create or update `~/.dbt/profiles.yml`:

```yaml
zero_touch_models:
  target: dev
  outputs:
    dev:
      type: snowflake
      account: YOUR_ACCOUNT.snowflakecomputing.com
      user: YOUR_USERNAME
      password: YOUR_PASSWORD
      role: YOUR_ROLE
      database: ZERO_TOUCH_DEV
      warehouse: YOUR_WAREHOUSE
      schema: public
      threads: 4
      client_session_keep_alive: False
      query_tag: dbt-zero-touch-dev
    
    prod:
      type: snowflake
      account: YOUR_ACCOUNT.snowflakecomputing.com
      user: YOUR_USERNAME
      password: YOUR_PASSWORD
      role: YOUR_ROLE
      database: ZERO_TOUCH_PROD
      warehouse: YOUR_WAREHOUSE
      schema: public
      threads: 8
      client_session_keep_alive: False
      query_tag: dbt-zero-touch-prod
```

### 4. Project Initialization

```bash
# Navigate to project directory
cd zero-touch-models

# Install dbt packages
dbt deps

# Test connection
dbt debug

# Create sample tables from seeds
dbt seed
```

### 5. Schema Tracking Setup

Execute the schema tracking stored procedures in Snowflake:

```sql
-- Run the contents of sql/schema_tracking_setup.sql
-- Run the contents of sql/schema_sync_procedures.sql
```

### 6. Initial Model Run

```bash
# Compile models (check for syntax errors)
dbt compile

# Run staging models
dbt run --select staging

# Run mart models
dbt run --select marts

# Run tests
dbt test

# Generate documentation
dbt docs generate
dbt docs serve
```

## Verification

### Check Schema Tracking
```sql
-- Verify tracking table exists
SELECT COUNT(*) FROM schema_changes_log;

-- Check recent tracking entries
SELECT * FROM schema_changes_log 
ORDER BY tracked_at DESC 
LIMIT 10;
```

### Test Dynamic Column Detection
```bash
# Run custom tests
dbt test --select test_dynamic_columns

# Check analysis
dbt run --select analyses
```

## Troubleshooting

### Common Issues

1. **Connection Errors**
   - Verify Snowflake credentials in profiles.yml
   - Check network connectivity and firewall settings
   - Ensure warehouse is running

2. **Permission Errors**
   - Verify role has necessary permissions
   - Check database and schema access rights
   - Ensure stored procedure creation permissions

3. **Compilation Errors**
   - Check macro syntax in SQL files
   - Verify source table references
   - Review dbt_project.yml configuration

4. **Schema Detection Issues**
   - Ensure source tables exist in Snowflake
   - Check table and column naming conventions
   - Verify information_schema access

### Debug Commands

```bash
# Debug connection
dbt debug

# Compile specific model
dbt compile --select stg_customers

# Run with verbose logging
dbt run --select stg_customers --log-level debug

# Check compiled SQL
cat target/compiled/zero_touch_models/models/staging/stg_customers.sql
```

## Next Steps

1. **Add Your Source Data**
   - Update `models/sources.yml` with your actual sources
   - Modify seed files or create your own data sources

2. **Customize Transformations**
   - Update transformation logic in staging models
   - Add business rules in mart models

3. **Set Up Monitoring**
   - Schedule schema change detection procedures
   - Set up alerting for schema changes
   - Monitor the schema_changes_log table

4. **Production Deployment**
   - Update profiles.yml for production environment
   - Set up CI/CD pipeline
   - Configure automated testing

## Support

If you encounter issues:
1. Check the troubleshooting section above
2. Review dbt logs in the `logs/` directory
3. Consult the main README.md for usage examples
4. Create an issue in the project repository
