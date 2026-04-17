{% snapshot snp_sub %}
{{
    config(
      target_schema='snapshots',
      strategy='check',
      unique_key='id',
      check_cols=['plan_id', 'future_plan_id'],
    )
}}
select * from {{ source('rp_postgresql', 'subscriptions') }}
{% endsnapshot %}