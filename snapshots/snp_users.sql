{% snapshot snp_users %}
{{
    config(
      target_schema='snapshots',
      strategy='check',
      unique_key='id',
      check_cols=['current_sign_in_at', 'sign_in_count'],
    )
}}
select * from {{ source('rp_postgresql', 'users') }}
{% endsnapshot %}