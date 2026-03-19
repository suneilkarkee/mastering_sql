SELECT
    pol.id                                           AS sales_line_id,
    po.id                                            AS order_id,
    'POS'                                            AS sales_channel,
    rc.name                                          AS company_name,
    pp.default_code                                  AS product_sku,
    ru_partner.name                                  AS sales_user,
    pc.name                                          AS sales_location,
    pol.full_product_name                            AS product_name,
    pcat.complete_name                               AS product_category,
    pol.qty                                          AS quantity,
    pol.price_subtotal_incl                          AS sales_value_including_tax_with_disc,
    pol.discount                                     AS discount_percent,
    po.state                                         AS order_state,
    ((pol.write_date AT TIME zone 'UTC') at TIME zone 'NPT') AS write_date,
    (pol.price_unit * pol.qty * pol.discount / 100.0) AS discount_amount,

    -- Week format: 2024-1, 2024-2 ...
    EXTRACT(YEAR FROM pol.write_date)::int || '-' ||
    EXTRACT(WEEK FROM pol.write_date)::int            AS week_label,

    -- Month format: 2024-1, 2024-12, 2025-1 ...
    EXTRACT(YEAR FROM pol.write_date)::int || '-' ||
    EXTRACT(MONTH FROM pol.write_date)::int           AS month_label,

    pb.name                                          AS brand_name,
    customer_partner.name                            AS customer_name,

    -- Added fields
    MAX(CASE WHEN pa.name ->> 'en_US' = 'Size'
        THEN pav.name ->> 'en_US' END)                AS size,

    MAX(CASE WHEN pa.name ->> 'en_US' = 'Color'
        THEN pav.name ->> 'en_US' END)                AS color

FROM pos_order_line pol
JOIN pos_order po
    ON pol.order_id = po.id
LEFT JOIN res_company rc
    ON pol.company_id = rc.id
LEFT JOIN product_product pp
    ON pol.product_id = pp.id
LEFT JOIN product_template pt
    ON pp.product_tmpl_id = pt.id
LEFT JOIN product_category pcat
    ON pt.categ_id = pcat.id
LEFT JOIN product_brand pb
    ON pt.brand_id = pb.id
LEFT JOIN pos_config pc
    ON po.config_id = pc.id
LEFT JOIN res_users ru
    ON pol.write_uid = ru.id
LEFT JOIN res_partner ru_partner
    ON ru.partner_id = ru_partner.id
LEFT JOIN res_partner customer_partner
    ON po.partner_id = customer_partner.id

-- joins for size and color
LEFT JOIN product_variant_combination pvc
    ON pvc.product_product_id = pp.id
LEFT JOIN product_template_attribute_value ptav
    ON ptav.id = pvc.product_template_attribute_value_id
LEFT JOIN product_attribute_value pav
    ON pav.id = ptav.product_attribute_value_id
LEFT JOIN product_attribute pa
    ON pa.id = pav.attribute_id

GROUP BY
    pol.id,
    po.id,
    rc.name,
    pp.default_code,
    ru_partner.name,
    pc.name,
    pol.full_product_name,
    pcat.complete_name,
    pol.qty,
    pol.price_subtotal_incl,
    pol.discount,
    po.state,
    pol.write_date,
    pol.price_unit,
    pb.name,
    customer_partner.name