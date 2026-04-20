{{ config(materialized='incremental', unique_key='surrogate_key') }}

with raw_data as (
    -- 先把資料拿進來
    select * from {{ ref('stg_transactions') }}
    
    {% if is_incremental() %}
    -- 增量過濾：只拿比目前現有資料更新的
    where date(created_at) >= (select max(revenue_date) from {{ this }})
    {% endif %}
),

processed as (
    select
        -- 使用 dbt_utils 比較保險，如果沒裝好就用你原本的 md5 寫法
        -- 但請確保裡面的欄位名稱與 stg_transactions.sql 最終 select 的一模一樣
        to_hex(md5(concat(cast(date(created_at) as string), id))) as surrogate_key,
        date(created_at) as revenue_date,
        plan_id,
        amount,
        transaction_type
    from raw_data
),

daily_summary as (
    select
        surrogate_key,
        revenue_date,
        plan_id,
        sum(amount) as total_amount
    from processed
    where transaction_type in ('purchase', 'renewal')
    -- 使用欄位名稱 group by 比較不容易亂掉
    group by surrogate_key, revenue_date, plan_id
)

select * from daily_summary