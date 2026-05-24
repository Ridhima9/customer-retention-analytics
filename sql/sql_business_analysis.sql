-- Customer Retention & Promotional Dependency Analysis

USE customer_retention_analysis;

Query-1)-- Genuinely Loyal vs Discount-Only Buyers
        -- Do high loyalty customers buy because they love the brand or because of discounts?
select final_loyalty_segment,
count(customer_id) as total_customers,
round(avg(purchase_amount_usd),2) as avg_purchase,
round(avg(promo_dependency_score),2) as avg_promo_dependent,
round(avg(previous_purchases),2) as avg_previous_purchases,
sum(case when discount_applied = 'YES' then 1 else 0 end) as discount_users,
round(100.0 * sum(case when discount_applied = 'YES'
then 1 else 0 end)/count(customer_id),2) as discount_usage_perct,
sum(case when promo_code_used = 'YES' then 1 else 0 end) as promo_users,
round(sum(case when promo_code_used = 'YES' then 1 else 0 end)/
count(customer_id),2) as promo_users_perct
from customers_data
group by final_loyalty_segment
order by avg_promo_dependent asc;

Insights-
•High Loyalty customers spend 2x more ($78.94) than Low Loyalty ($40.70) with nearly identical discount usage (~43% across all), proving loyalty is brand-driven, not deal-driven.
•Promo dependency drops as loyalty rises (49.74 to 40.09), meaning low loyalty customers need discounts to be nudged into buying.
•Discount rate is flat across all segments (~43%) — discounts don't create loyalty, they just facilitate purchases.
•Business Action: Stop over-discounting High Loyalty customers. Redirect offers to Low/Medium segments to push them up the loyalty ladder.

Query-2)-- Behavioral Patterns Predicting High Customer Value
select customer_value_tier,
count(customer_id) as total_customer,
round(avg(purchase_amount_usd),2) as avg_purchase,
round(avg(previous_purchases),2) as avg_frequent_purchase,
round(avg(frequency_score),2) as avg_frequency_score,
round(avg(loyalty_score_b),2) as avg_loyalty_score,
round(avg(promo_dependency_score),2) as avg_promo_dependency_score,
round(avg(review_rating),2) as avg_reivew,
round(100.0 * sum(case when subscription_status ='YES' then 1 else 0 end)/count(customer_id),2) AS subscription_rate_pct,
round(100.0 * sum(case when satisfaction_flag = 'satisfied' then 1 else 0 end)/count(customer_id),2) as satisfaction_rate_pct
from customers_data
group by customer_value_tier
order by avg_purchase desc;

Insights-
•High-value customers average 32 previous purchases vs 19 for Low-value — repeat buying is the strongest predictor of customer value.
•Promo dependency inversely tracks value (51.12 for Low vs 36.6 for High), high-value customers buy on brand pull, not discounts.
•Frequency score is identical across all tiers (~2.94), meaning recent activity alone does not define value — historical depth does.
•Satisfaction and ratings are flat across tiers (~3.75), so product quality is consistent but does not differentiate value segments.

Query-3)-- Geographic Organic Demand vs Promo Driven Demand
select location,
count(customer_id) as total_customers,
round(avg(purchase_amount_usd), 2) as avg_spend,
round(avg(promo_dependency_score), 2) as avg_promo_dependency,
round(100.0 * sum(case when final_loyalty_segment = 'High Loyalty' then 1 else 0 end) / 
count(customer_id), 2) as high_loyalty_pct,
case when avg(purchase_amount_usd) > 60 and avg(promo_dependency_score) < 45  then 'Organic High Value'
when avg(purchase_amount_usd) > 60 and avg(promo_dependency_score) >= 45 then 'Promo Driven High Spend'
when avg(purchase_amount_usd) <= 60 and avg(promo_dependency_score) < 45  then 'Organic Low Spend'
else 'Promo Driven Low Spend'
end as region_type
from customers_data
group by location
order by avg_spend desc;

Insights-
• The 2x2 classification (spend vs promo dependency) cleanly separates regions into actionable buckets — Organic High Value regions are the most sustainable for long-term growth.
•Regions with higher loyal customer percentages naturally fell into the organic demand category, confirming loyalty and organic demand are geographically correlated.
•Promo-driven high-spend regions are a risk — they generate revenue but would likely drop off if discounts were reduced.
•Business Action: Prioritize marketing investment in Organic High Value regions; run discount reduction experiments in Promo-Driven regions to test revenue resilience.

Query-4a)-- how brand restructure promo w/o losing volume 
select final_loyalty_segment,
customer_value_tier,    
count(customer_id) as total_customers,
round(avg(purchase_amount_usd), 2) as avg_spend,
round(avg(promo_dependency_score), 2) as avg_promo_dependency,
sum(case when at_risk_customer = 'Yes' then 1 else 0 end) as at_risk_count,
round(100.0 * sum(case when at_risk_customer = 'Yes' 
then 1 else 0 end) / count(customer_id), 2) as at_risk_pct,
case 
when avg(promo_dependency_score) <35 then 'Safe to Remove Discounts'
when avg(promo_dependency_score) between 35 and 47 then 'Gradual Reduction'
else 'High Risk Keep Discounts'
end as sunset_readiness
from customers_data
group by final_loyalty_segment, customer_value_tier
order by avg_promo_dependency asc;

Insights-
• No segment qualified as "Safe to Remove Discounts" — all groups fall into Gradual Reduction or High Risk, meaning the brand cannot aggressively cut promos across the board.
•High Loyalty + High Value customers (avg spend $88.37, promo dependency 37.31) are the closest to discount-independent — best candidates to test promo removal first.
•Medium Loyalty + High Value (promo dependency 35.97, 0 at-risk customers) is the safest segment to begin reducing discounts with zero churn risk.
•Low Loyalty segments across all value tiers fall into High Risk — cutting discounts here would directly hurt volume.
•Business Action: Roll back discounts gradually starting from Medium Loyalty + High Value, then High Loyalty + High Value, while keeping discounts intact for all Low Loyalty segments.

Query-4b)-- which customer likely to churn or show unstable loyalty
select
at_risk_type_1,
at_risk_type_2,
at_risk_customer,
count(customer_id) as total_customers,
round(avg(purchase_amount_usd), 2) as avg_spend, 
round(avg(promo_dependency_score), 2) as avg_promo_dependency,
round(avg(loyalty_score_b), 2) as avg_loyalty_score
from customers_data
group by at_risk_type_1, at_risk_type_2, at_risk_customer
order by total_customers desc;

Insights-
•The majority (3,309 customers) are not at risk, spend $59.25 avg, and have low promo dependency (36.44) — this is the stable core base.
•Type 2 at-risk customers are the most dangerous — they spend high ($77.84) but have extreme promo dependency (85.54) and very high loyalty score (89.29), classic false loyalty profile.
•Type 1 at-risk customers spend the least ($40.07) with near-total promo dependency (94.98) and very low loyalty (34) — these are discount chasers with no brand attachment.
•Business Action: For Type 2, gradually introduce non-discount value (early access, rewards) to convert false loyalty into real loyalty. Type 1 customers may not be worth retaining at full discount cost.

Query-4c)-- risk customers by category
select category,
count(customer_id) as total_customers,
sum(case when at_risk_customer = 'Yes' then 1 else 0 end) as at_risk_count,
round(100.0 * sum(case when at_risk_customer = 'Yes' 
then 1 else 0 end) / count(customer_id), 2) as at_risk_pct,
round(avg(purchase_amount_usd), 2) as avg_spend,
round(avg(promo_dependency_score), 2) as avg_promo_dependency
from customers_data
group by category
order by at_risk_pct desc;

Insights-
• Outerwear has the highest at-risk rate (19.14%) despite decent avg spend ($57.17), suggesting seasonal purchase behavior that does not convert into loyalty.
•Clothing has the lowest at-risk rate (13.87%) with the highest customer count (1,737) — the most stable and reliable category.
•Promo dependency is fairly consistent across categories (43–46%), meaning category-level risk is not driven by discounts alone but likely by product seasonality or repurchase nature.
•Business Action: Investigate Outerwear for seasonality effects; consider loyalty programs specific to Outerwear to improve repeat purchase rates.

Query-4d)-- risk customers by location
select location,
count(customer_id) as total_customers,
sum(case when at_risk_customer = 'Yes' then 1 else 0 end) as at_risk_count,
round(100.0 * sum(case when at_risk_customer = 'Yes' 
then 1 else 0 end) / count(customer_id), 2) as at_risk_pct,
round(avg(purchase_amount_usd), 2) as avg_spend,
round(avg(promo_dependency_score), 2) as avg_promo_dependency
from customers_data
group by location
order by at_risk_pct desc
limit 15;

Insights-
•Hawaii (24.62%) and Pennsylvania (24.32%) lead in at-risk customers, making them the highest priority for retention intervention.
•Indiana stands out — high at-risk rate (21.52%) combined with the highest promo dependency in the list (55.84), suggesting discount-driven demand with weak brand attachment.
•Pennsylvania bucks the trend — high at-risk rate (24.32%) but relatively low promo dependency (44.03), meaning churn risk here may be driven by factors other than discount removal, such as satisfaction or competition.
•At-risk rate and promo dependency do not always move together across locations, meaning a single uniform retention strategy will not work geographically.
•Business Action: Prioritize Hawaii and Indiana for immediate retention campaigns; investigate Pennsylvania separately as its churn driver appears non-promo related.

Query-5)-- ideal customer profile
select gender, category,
round(avg(age), 1) as avg_age,
count(customer_id) as total_customers,
round(avg(purchase_amount_usd), 2) as avg_spend,
round(avg(previous_purchases), 2) as avg_previous_purchases,
round(avg(promo_dependency_score), 2) as avg_promo_dependency,
round(avg(loyalty_score_b), 2) as avg_loyalty_score,
round(avg(frequency_score), 2) as avg_frequency,
round(avg(review_rating), 2) as avg_review_rating,
payment_method
from customers_data
where customer_value_tier = 'High Value' and
final_loyalty_segment in ('High Loyalty', 'Medium Loyalty')  and
promo_dependency_score < 50
group by gender, category, payment_method
order by avg_spend desc
limit 15;

Insights-
•Promo dependency across all top 15 profiles is 1.5 to 2.56 — these customers are virtually discount-independent, buying purely on brand pull.
•Outerwear buyers top the spend chart ($92.5–$94) but in very small groups (3–7 customers); Clothing buyers cluster at $89–$91 with much larger groups (14–21), making Clothing the more scalable high-value segment.
•No dominant age or gender pattern — ideal customer identity is behavioral (high loyalty, low promo dependency, high previous purchases) not demographic.
•PayPal and Debit Card appear most frequently across top profiles, suggesting a payment preference worth noting in checkout optimization.
•Business Action: Scale acquisition around Clothing category buyers with 25+ previous purchases and promo dependency below 2.5 — this is the most replicable high-value profile.