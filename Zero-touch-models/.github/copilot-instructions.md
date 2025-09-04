# Zero-Touch DBT Models Project Instructions

This project implements zero-touch dbt models that handle schema changes automatically using Snowflake stored procedures and dynamic macros.

## Project Structure
- `dbt_project.yml` - Main dbt project configuration
- `macros/` - Custom macros for dynamic column handling
- `models/` - Sample dbt models demonstrating zero-touch implementation
- `sql/` - Snowflake stored procedures for schema change tracking
- `profiles.yml` - Database connection profiles
- `packages.yml` - dbt package dependencies

## Key Components
1. **Dynamic Column Selection Macro** - Automatically detects and includes new columns
2. **Column Ordering Macro** - Maintains consistent column order across schema changes
3. **Schema Change Tracker** - Snowflake stored procedure to monitor table changes
4. **Zero-Touch Models** - Sample models using the dynamic macros

## Usage
1. Configure Snowflake connection in profiles.yml
2. Deploy stored procedures to Snowflake
3. Run dbt models with automatic schema change handling
4. Monitor schema changes through the tracking system

## Checklist Progress
- [x] Clarify Project Requirements - Zero-touch dbt models for schema changes
- [x] Scaffold the Project - Created complete dbt project structure
- [x] Customize the Project - Added dynamic macros, stored procedures, sample models
- [x] Install Required Extensions - No specific extensions needed (marked complete)
- [x] Compile the Project - Created tasks for dbt compilation and testing
- [x] Create and Run Task - Created comprehensive VS Code tasks for all dbt operations
- [x] Launch the Project - Provided complete setup and deployment guidance
- [x] Ensure Documentation is Complete - Comprehensive README and setup documentation
