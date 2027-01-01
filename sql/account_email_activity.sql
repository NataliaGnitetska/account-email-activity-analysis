-- Get account information and account creation date.
WITH
  date_country AS (
    SELECT
      s.date,
      sp.country,
      acs.account_id,
      a.send_interval,
      a.is_verified,
      a.is_unsubscribed
    FROM `data-analytics-mate.DA.account_session` AS acs
    JOIN `data-analytics-mate.DA.session` AS s
      ON acs.ga_session_id = s.ga_session_id
    JOIN `data-analytics-mate.DA.session_params` AS sp
      ON acs.ga_session_id = sp.ga_session_id
    JOIN `data-analytics-mate.DA.account` AS a
      ON a.id = acs.account_id
  ),


  -- Calculate account and email metrics separately.
  totals AS (


    -- Account metrics:
    -- count unique accounts for each combination of dimensions.
    SELECT
      date,
      country,
      send_interval,
      is_verified,
      is_unsubscribed,
      0 AS sent_msg,
      0 AS open_msg,
      0 AS visit_msg,
      COUNT(DISTINCT account_id) AS account_cnt
    FROM date_country
    GROUP BY
      date,
      country,
      send_interval,
      is_verified,
      is_unsubscribed


    UNION ALL


    -- Email metrics:
    -- calculate sent, opened and visited messages.
    SELECT
      DATE_ADD(dc.date, INTERVAL es.sent_date DAY) AS date,
      dc.country,
      dc.send_interval,
      dc.is_verified,
      dc.is_unsubscribed,
      COUNT(DISTINCT es.id_message) AS sent_msg,
      COUNT(DISTINCT eo.id_message) AS open_msg,
      COUNT(DISTINCT ev.id_message) AS visit_msg,
      0 AS account_cnt
    FROM `data-analytics-mate.DA.email_sent` AS es


    -- Match sent messages with opened messages.
    LEFT JOIN `data-analytics-mate.DA.email_open` AS eo
      ON es.id_message = eo.id_message


    -- Match sent messages with visited messages.
    LEFT JOIN `data-analytics-mate.DA.email_visit` AS ev
      ON es.id_message = ev.id_message


    -- Add account characteristics to email metrics.
    JOIN date_country AS dc
      ON es.id_account = dc.account_id


    GROUP BY
      DATE_ADD(dc.date, INTERVAL es.sent_date DAY),
      dc.country,
      dc.send_interval,
      dc.is_verified,
      dc.is_unsubscribed
  ),


  -- Re-aggregate the data after UNION ALL.
  -- This combines account and email metrics that have
  -- the same date and dimension values into one row.
  aggregated AS (
    SELECT
      date,
      country,
      send_interval,
      is_verified,
      is_unsubscribed,
      SUM(account_cnt) AS account_cnt,
      SUM(sent_msg) AS sent_msg,
      SUM(open_msg) AS open_msg,
      SUM(visit_msg) AS visit_msg
    FROM totals
    GROUP BY
      date,
      country,
      send_interval,
      is_verified,
      is_unsubscribed
  ),


  -- Calculate total account and email metrics for each country.
  country_totals AS (
    SELECT
      date,
      country,
      send_interval,
      is_verified,
      is_unsubscribed,
      account_cnt,
      sent_msg,
      open_msg,
      visit_msg,


      -- Total number of accounts for each country.
      SUM(account_cnt) OVER (
        PARTITION BY country
      ) AS total_country_account_cnt,


      -- Total number of sent messages for each country.
      SUM(sent_msg) OVER (
        PARTITION BY country
      ) AS total_country_sent_cnt


    FROM aggregated
  ),


  -- Rank countries by total accounts and total sent messages.
  ranks AS (
    SELECT
      date,
      country,
      send_interval,
      is_verified,
      is_unsubscribed,
      account_cnt,
      sent_msg,
      open_msg,
      visit_msg,
      total_country_account_cnt,
      total_country_sent_cnt,


      -- Rank countries by total number of accounts.
      DENSE_RANK() OVER (
        ORDER BY total_country_account_cnt DESC
      ) AS rank_total_country_account_cnt,


      -- Rank countries by total number of sent messages.
      DENSE_RANK() OVER (
        ORDER BY total_country_sent_cnt DESC
      ) AS rank_total_country_sent_cnt


    FROM country_totals
  )


-- Return the required fields.
-- Keep countries that are in the top 10 by accounts
-- OR in the top 10 by sent messages.
SELECT
  date,
  country,
  send_interval,
  is_verified,
  is_unsubscribed,
  account_cnt,
  sent_msg,
  open_msg,
  visit_msg,
  total_country_account_cnt,
  total_country_sent_cnt,
  rank_total_country_account_cnt,
  rank_total_country_sent_cnt
FROM ranks
WHERE
  rank_total_country_account_cnt <= 10
  OR rank_total_country_sent_cnt <= 10;
