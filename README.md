[English](README.md) | [Українська](README.uk.md)

# Account & Email Activity Analysis

SQL • Google BigQuery • Looker Studio • Data Aggregation • CTE • JOINs • UNION ALL • Window Functions • Data Analysis • Data Visualization

## 📌 Project Overview

This project focuses on analyzing account creation and user activity related to email campaigns. The goal is to explore account registration trends, user engagement with email communications, and differences across countries and account segments.

An analytical dataset combining account and email activity metrics was created using SQL in Google BigQuery. The resulting data was used to build a dashboard in Looker Studio.

## 📌 Dashboard Preview

**[View Dashboard in Looker Studio](https://datastudio.google.com/reporting/2b2fd49d-303d-4274-8c47-b5de00de36a4)**

![Account & Email Activity Dashboard](screenshots/account_email_activity_dashboard.png)

## 📌 Data Source

The analysis uses seven tables from the e-commerce database:

| Table | Description |
|---|---|
| `account` | Account information and account attributes |
| `account_session` | Relationships between accounts and sessions |
| `session` | Session dates and identifiers |
| `session_params` | Session parameters, including country |
| `email_sent` | Sent email records |
| `email_open` | Email opening events |
| `email_visit` | Click-through events from emails |

## 📌 SQL Analysis

SQL in Google BigQuery was used for data preparation and metric calculation.

The main data processing steps included:

- **Table Joins:** Used `JOIN` operations to combine account, session, country, and email event data.
- **CTEs:** Structured the query into separate Common Table Expressions to organize the data processing logic.
- **Metric Calculation:** Separately calculated account creation metrics (`account_cnt`) and email activity metrics (`sent_msg`, `open_msg`, `visit_msg`).
- **Data Combination:** Used `UNION ALL` to combine account and email metrics, followed by aggregation across shared categorical dimensions.
- **Window Functions:** Used `SUM() OVER()` to calculate country-level totals and `DENSE_RANK()` to rank countries by account and email activity volumes.
- **Filtering:** Retained countries ranked in the top 10 in at least one of the two ranking categories.

Metrics were calculated across the following dimensions: date, country, send interval, account verification status, and subscription status.

**SQL Query:** [account_email_activity.sql](sql/account_email_activity.sql)

## 📌 Dashboard Analysis

The Looker Studio dashboard contains two main visualizations.

### Account & Email Metrics by Country

A table comparing countries across the following metrics:

- `account_cnt` — number of created accounts;
- `total_country_sent_cnt` — total number of emails sent in each country;
- `rank_total_country_account_cnt` — country ranking by number of created accounts;
- `rank_total_country_sent_cnt` — country ranking by number of sent emails.

This visualization helps identify leading countries by account volume and email activity, as well as compare their positions across both rankings.

### Sent Messages Over Time

A line chart showing the daily trend in sent emails (`sent_msg`).

The visualization helps:

- track changes in email sending activity;
- identify peak sending days;
- detect periods of increasing and decreasing activity.

## 📌 Key Insights & Business Recommendations

**Key Insights:**

- **The United States** ranks first in both created accounts (12,384) and sent emails (233,503).
- **India** and **Canada** rank second and third, respectively, in both metrics.
- The highest daily number of sent emails was recorded on **December 18, 2020**, reaching **5,413 emails**.
- Following this peak, the daily number of sent emails showed a downward trend.

**Business Recommendations:**

1. **Focus on Key Markets.** Further investigate audiences in the United States, India, and Canada, which demonstrate the highest account volumes and email activity, and evaluate opportunities to expand email communication in these markets.

2. **Optimize Email Sending Times.** Investigate seasonality, campaign schedules, and the effectiveness of different sending periods, taking into account the observed activity peak and subsequent decline in email volume.

3. **Improve Email Engagement.** Use email open and click data to evaluate user engagement and identify segments with lower activity.

4. **Audience Segmentation.** Compare user activity based on send intervals, account verification status, and subscription status to identify behavioral differences between segments and improve email communication strategies.

The analysis provides insights into the geographical distribution of accounts and email activity, helps track email campaign trends, and identifies opportunities for further email marketing optimization.
