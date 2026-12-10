with sessions_info as (
  select user_pseudo_id,
    (select value.int_value
    from unnest(event_params)
    where key = 'ga_session_id') as session_id,
    concat(
      user_pseudo_id ,'_', 
      cast(
        (select value.int_value
        from unnest(event_params)
        where key = 'ga_session_id') as string
      )) as user_session_id,
      timestamp_micros(event_timestamp) as session_start_timestamp,
      coalesce(
        nullif(regexp_extract(
          (select value.string_value
          from unnest(event_params)
          where key = 'page_location'),
          r'^https?://[^/]+/?([^?#]*)'),''),
      'homepage') as landing_page_location,
    geo.country as country,
    traffic_source.source as source,
    traffic_source.medium as medium,
    traffic_source.name as campaign,
    device.category as device_category,
    device.language as device_language,
    device.operating_system as device_os 
  from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*` as e
  where event_name = 'session_start'
), 
events as (select
  event_name,
  concat(
      user_pseudo_id ,'_', 
      cast(
        (select value.int_value
        from unnest(event_params)
        where key = 'ga_session_id') as string
      )) as user_session_id,
      timestamp_micros(event_timestamp) as event_timestamp,
      ecommerce.transaction_id as transaction_id, 
      ecommerce.purchase_revenue_in_usd as purchase_revenue_in_usd
from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*` as e
where event_name in ('session_start', 'view_item', 'add_to_cart', 
                      'begin_checkout', 'add_shipping_info', 
                      'add_payment_info', 'purchase'))
select 
  s.user_pseudo_id, s.session_id, s.user_session_id, s.session_start_timestamp, 
  e.event_name, e.event_timestamp,
  coalesce(lower(trim(s.landing_page_location)),'not set') as landing_page_location,
  regexp_extract(lower(trim(s.landing_page_location)), r'^(?:google\+redesign/)?([^/]+)') as landing_page_group,
  coalesce(s.country,'not set') as country,
  coalesce(s.source,'not set') as source,
  coalesce(s.medium,'not set') as medium,
  coalesce(s.campaign,'not set') as campaign,
  coalesce(s.device_category,'not set') as device_category,
  coalesce(s.device_language,'not set') as device_language,
  coalesce(s.device_os,'not set') as device_os,
  e.transaction_id, e.purchase_revenue_in_usd
from sessions_info as s
left join events as e using (user_session_id);
