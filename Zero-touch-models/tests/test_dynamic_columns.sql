-- Test to verify dynamic column functionality
-- This test ensures that our dynamic column macros work correctly

{% set test_table = 'sample_customers' %}
{% set expected_columns = ['customer_id', 'first_name', 'last_name', 'email', 'created_at', 'updated_at'] %}

{% set actual_columns = get_dynamic_columns(
    source_table=test_table,
    exclude_columns=[],
    include_columns=[],
    column_order=['customer_id', 'created_at', 'updated_at']
) %}

select 
  '{{ test_table }}' as tested_table,
  '{{ expected_columns | join(", ") }}' as expected_columns,
  '{{ actual_columns | join(", ") }}' as actual_columns,
  case 
    when '{{ actual_columns | length }}' = '{{ expected_columns | length }}' then 'PASS'
    else 'FAIL'
  end as test_result,
  'Dynamic column detection test' as test_description
