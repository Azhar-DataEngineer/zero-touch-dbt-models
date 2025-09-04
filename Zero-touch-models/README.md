# Zero-Touch DBT Models

A comprehensive implementation of zero-touch dbt models that automatically handle schema changes in Snowflake data warehouses without manual intervention.

## 🎯 Overview

This project demonstrates how to build dbt models that automatically adapt to schema changes in source tables, eliminating the need for manual model updates when columns are added, removed, or modified in upstream systems.

## ✨ Key Features

- **Dynamic Column Detection**: Automatically discovers and includes new columns from source tables
- **Schema Change Tracking**: Monitors and logs all schema changes with Snowflake stored procedures
- **Flexible Column Ordering**: Maintains consistent column order while adapting to schema changes
- **Column Transformations**: Applies data type conversions and cleaning automatically
- **Zero Maintenance**: Models continue to work without manual updates when schemas change

## 🏗️ Architecture

### Core Components

1. **Dynamic Macros** (`macros/`)
   - `get_dynamic_columns.sql`: Discovers columns from source tables
   - `generate_dynamic_select.sql`: Creates dynamic SELECT statements
   - `track_schema_changes.sql`: Logs schema changes for monitoring

2. **Stored Procedures** (`sql/`)
   - `schema_tracking_setup.sql`: Creates tracking infrastructure
   - `schema_sync_procedures.sql`: Automates schema synchronization

3. **Sample Models** (`models/`)
   - `staging/`: Zero-touch staging models for raw data
   - `marts/`: Business logic models that adapt automatically

4. **Monitoring** (`analyses/`)
   - Schema change impact reports
   - Column tracking analytics

## 🚀 Quick Start

### Prerequisites

- Snowflake account with appropriate permissions
- dbt installed and configured
- Python 3.8+ (for dbt)

### Installation

1. **Clone and Setup**
   ```bash
   git clone <your-repo>
   cd zero-touch-models
   ```

2. **Configure Snowflake Connection**
   
   Update `profiles.yml` with your Snowflake credentials:
   ```yaml
   zero_touch_models:
     target: dev
     outputs:
       dev:
         type: snowflake
         account: YOUR_SNOWFLAKE_ACCOUNT
         user: YOUR_USERNAME
         password: YOUR_PASSWORD
         role: YOUR_ROLE
         database: ZERO_TOUCH_DEV
         warehouse: YOUR_WAREHOUSE
         schema: public
   ```

3. **Install Dependencies**
   ```bash
   dbt deps
   ```

4. **Setup Schema Tracking Infrastructure**
   
   Run the Snowflake setup scripts:
   ```sql
   -- Execute in Snowflake
   -- File: sql/schema_tracking_setup.sql
   -- File: sql/schema_sync_procedures.sql
   ```

5. **Load Sample Data**
   ```bash
   dbt seed
   ```

6. **Run Models**
   ```bash
   dbt run
   ```

## 📋 Usage Examples

### Basic Zero-Touch Model

```sql
{{
  config(
    materialized='view',
    pre_hook="{{ track_schema_changes('raw_data.customers', 'stg_customers') }}"
  )
}}

{% set source_table = source('raw_data', 'customers') %}
{% set col_order = ['customer_id', 'created_at', 'updated_at'] %}

{% set transformations = {
    'email': 'lower(trim(email))',
    'created_at': 'created_at::timestamp_ntz'
} %}

{{ generate_dynamic_select(
    source_table=source_table,
    column_order=col_order,
    transformations=transformations
) }}
```

### Advanced Configuration

```sql
-- Exclude specific columns
{% set exclude_cols = ['internal_notes', 'temp_field'] %}

-- Include only specific columns
{% set include_cols = ['customer_id', 'name', 'email'] %}

-- Apply transformations
{% set transformations = {
    'email': 'lower(trim(email))',
    'phone': 'regexp_replace(phone, "[^0-9]", "")',
    'created_at': 'created_at::timestamp_ntz'
} %}
```

## 🔧 Configuration

### Project Variables

Configure in `dbt_project.yml`:

```yaml
vars:
  schema_change_tracking_enabled: true
  schema_change_log_table: "schema_changes_log"
  default_column_order: ["id", "created_at", "updated_at"]
```

### Model Configuration

Each model can be configured with:
- Column exclusions/inclusions
- Custom transformations
- Column ordering preferences
- Schema change tracking

## 📊 Monitoring Schema Changes

### View Schema Change Log
```sql
select * from schema_changes_log 
order by tracked_at desc;
```

### Check for Recent Changes
```sql
call detect_schema_changes('RAW_DATA', 'CUSTOMERS');
```

### Compare Schemas
```sql
call get_column_differences('raw_data.customers', 'staging.stg_customers');
```

## 🧪 Testing

Run tests to verify functionality:

```bash
# Test dynamic column detection
dbt test --select test_dynamic_columns

# Test all models
dbt test

# Run schema change analysis
dbt run --select analyses
```

## 📁 Project Structure

```
zero-touch-models/
├── analyses/                          # Analysis queries
│   └── schema_change_impact_report.sql
├── macros/                           # Custom macros
│   ├── get_dynamic_columns.sql
│   ├── generate_dynamic_select.sql
│   └── track_schema_changes.sql
├── models/                           # dbt models
│   ├── sources.yml                  # Source definitions
│   ├── staging/                     # Staging models
│   │   ├── stg_customers.sql
│   │   ├── stg_orders.sql
│   │   └── stg_products.sql
│   └── marts/                       # Business logic models
│       ├── dim_customers.sql
│       └── fact_orders.sql
├── seeds/                           # Sample data
│   ├── sample_customers.csv
│   ├── sample_orders.csv
│   └── sample_products.csv
├── sql/                            # Snowflake procedures
│   ├── schema_tracking_setup.sql
│   └── schema_sync_procedures.sql
├── tests/                          # Custom tests
│   └── test_dynamic_columns.sql
├── dbt_project.yml                 # Project configuration
├── packages.yml                    # Dependencies
├── profiles.yml                    # Connection profiles
└── README.md                      # This file
```

## 🔄 How It Works

1. **Column Discovery**: Macros query `information_schema` to find current table columns
2. **Dynamic SQL Generation**: SELECT statements are built dynamically based on discovered columns
3. **Schema Tracking**: Pre-hooks log current schema state before each model run
4. **Change Detection**: Stored procedures compare current vs. previous schema states
5. **Automatic Adaptation**: Models automatically include new columns on next run

## 🛠️ Advanced Features

### Custom Column Transformations
```sql
{% set transformations = {
    'email': 'lower(trim(email))',
    'phone': 'regexp_replace(phone, "[^0-9]", "")',
    'amount': 'amount::decimal(10,2)',
    'created_at': 'created_at::timestamp_ntz'
} %}
```

### Conditional Column Inclusion
```sql
{% if target.name == 'prod' %}
  {% set exclude_cols = ['test_field', 'debug_info'] %}
{% else %}
  {% set exclude_cols = [] %}
{% endif %}
```

### Schema Change Alerts
Integrate with monitoring systems to alert on schema changes:
```sql
-- Custom alerting logic in stored procedures
-- Send notifications when schema changes detected
```

## 📈 Benefits

- **Reduced Maintenance**: No manual model updates needed
- **Faster Time-to-Value**: New columns available immediately
- **Consistent Data Pipeline**: Automated handling of schema evolution
- **Audit Trail**: Complete history of schema changes
- **Error Prevention**: Eliminates manual update errors

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Add your enhancements
4. Submit a pull request

## 📝 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🆘 Support

For questions and support:
- Create an issue in this repository
- Review the documentation in `/docs`
- Check the analysis reports for troubleshooting

## 📚 Resources

- [Original Blog Post](https://cloudyard.in/2025/05/zero-touch-dbt-models-handle-schema-changes-without-effort/)
- [dbt Documentation](https://docs.getdbt.com/)
- [Snowflake Information Schema](https://docs.snowflake.com/en/sql-reference/info-schema.html)

---

**Built with ❤️ for the modern data stack**
