select
    distinct on (product_category_name, product_category_name_english)
    product_category_name as category_name,
    product_category_name_english as category_english_name
from {{ source('raw','product_category_name_translation')}}