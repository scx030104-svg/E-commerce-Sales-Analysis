# E-commerce-Sales-Analysis
基于 SQL 与 Power BI 的电商零售数据清洗及商业洞察看板
# 🛒 E-commerce Sales Data Cleaning & BI Dashboard (电商零售数据清洗与可视化看板)

## 📖 Project Overview (项目简介)
**[EN]** An end-to-end data analysis project based on a highly messy e-commerce dataset (12,000 records). This project demonstrates proficiency in SQL data cleaning, feature engineering, and interactive dashboard creation using Power BI.
**[中文]** 本项目基于包含大量乱码、缺失、重复的 1.2 万条电商原始数据，展示了从 SQL 数据清洗、特征工程到 Power BI 交互式可视化看板的完整端到端分析流程。

## 🛠️ Tech Stack (技术栈)
*   **Data Cleaning:** MySQL (DataGrip)
*   **Visualization:** Power BI Desktop

## 🧹 Data Cleaning Process (数据清洗流程)
**[EN/中文]** 
1. **Deduplication (去重):** Used window functions and `DELETE JOIN` to remove 100% duplicated rows.
2. **Date Standardization (日期标准化):** Repaired 4 different non-standard date formats (e.g., `17 Jun 2024`, `2026/01/29`) using `REGEXP` and `STR_TO_DATE`.
3. **Text Normalization (文本归一化):** Merged country abbreviations (e.g., `USA`, `U.S.A` -> `USA`) and payment methods (e.g., `NetBanking` -> `Net Banking`).
4. **Missing Values (缺失值处理):** Replaced `NULL` and empty strings in discount fields with `0`, and text fields with `Unknown`.
5. **Feature Engineering (特征工程):** Calculated actual revenue (`Total_Amount`) using `Quantity * Unit_Price * (1 - Discount)`.

## 📊 Business Insights (核心业务洞察)
*<img width="675" height="373" alt="5f25db40a9e2c190000d6562828ffb7" src="https://github.com/user-attachments/assets/6c6f6a76-15e9-4fbc-b0f9-4eca77a4ae5e" />
*

*   **Overall Performance (大盘表现):** Total revenue reached **$1.39M** with **12K** orders. Average Order Value (AOV) is **$116.04**.
*   **Trend Warning (趋势预警):** The monthly trend line reveals a **drastic drop in June** (over 40% decline), which remained low in H2. Recommendation: Investigate supply chain issues or promo endings in June.
*   **Category Analysis (品类结构):** **Electronics** is the cash cow, contributing **27.04%** of total revenue.
*   **Market Distribution (市场分布):** **UAE** and **UK** are the top-performing markets.

## 📂 File Structure (文件结构)
*   `/sql` : Contains all SQL cleaning scripts (`cleaning_script.sql`).
*   `/dashboard` : Contains the Power BI PDF export and screenshots.
