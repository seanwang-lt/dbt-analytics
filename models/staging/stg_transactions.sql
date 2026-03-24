-- 這邊我們不再寫死 FROM lt-data-warehouse...
-- 而是使用 source 函數
-- models/staging/stg_transactions.sql

with source as (
    select * from {{ source('rp_postgresql', 'transactions') }}
),

renamed as (
    select
        id as transaction_id,  -- 這邊可以順便把欄位名稱改成你喜歡的格式
        transaction_type,
        data.plan_id,
        (data.amount_in_cents)/100 amount,
        description,
        created_at
        -- 未來如果 database 增加欄位，你只要回來這裡補上就好
    from source
)

select * from renamed