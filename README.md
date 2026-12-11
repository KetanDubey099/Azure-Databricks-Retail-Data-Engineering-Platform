# Metadata-Driven Retail Data Engineering Platform using Azure & Databricks

## Project Overview

This project implements an end-to-end retail data engineering platform using Azure Data Factory (ADF), Azure Data Lake Storage Gen2, Databricks, PySpark, and Delta Lake.

The platform is designed to ingest data from multiple sources using metadata-driven orchestration, process data through Bronze, Silver, and Gold layers, handle incremental loads, manage late-arriving records, and prepare analytical datasets for business reporting through SQL views and queries.

## Architecture

![Architecture](architecture/architecture.png)

### Architecture Workflow

1. Multiple source systems provide retail data.
2. Azure Data Factory orchestrates full and incremental data ingestion.
3. Raw data is stored in Azure Data Lake Storage Gen2.
4. Databricks processes data through Bronze, Silver, and Gold layers.
5. SQL views and business queries provide analytical access to curated Gold data.
6. Logic Apps sends Gmail notifications for pipeline failures.

## Technology Stack

| Component                | Technology                             |
| ------------------------ | -------------------------------------- |
| Orchestration            | Azure Data Factory                     |
| Data Storage             | Azure Data Lake Storage Gen2           |
| Data Processing          | Databricks, PySpark                    |
| Storage Format           | Delta Lake                             |
| Data Modeling            | Star Schema                            |
| Querying                 | SQL                                    |
| Notifications            | Azure Logic Apps                       |
| Version Control          | GitHub                                 |
| On-Premises Connectivity | Self-Hosted Integration Runtime (SHIR) |

## Data Sources

The platform integrates data from multiple source systems:

- GitHub
- Airtable API (offset pagination)
- On-Premises SQL Database
- Azure Different Blob Storage

## Azure Data Factory – Metadata-Driven Ingestion

A master metadata-driven pipeline controls ingestion across different sources.

### Master Pipeline Workflow

- Lookup activity retrieves ingestion configuration.
- ForEach iterates through configured sources.
- Switch activity selects the appropriate ingestion workflow.
- Web activities handle success and failure execution paths.

### Supported Ingestion Approaches

- Full Load
- Watermark-Based Incremental Load
- File-Based Incremental Load

### On-Premises Incremental Pipeline

The On-Premises incremental workflow uses:

1. Lookup – Retrieves the last processed watermark.
2. Lookup – Retrieves the current watermark.
3. Copy Data – Transfers incremental records to the raw layer.
4. Stored Procedure – Updates the watermark.

Self-Hosted Integration Runtime (SHIR) is used for on-premises connectivity.

### Blob File Incremental Child Pipeline

The file-based incremental pipeline uses:

1. Get Metadata – Retrieves file information.
2. Lookup – Retrieves the last processed file watermark.
3. ForEach – Iterates through available files.
4. If Condition – Checks file processing conditions.
5. Copy Data – Copies new files into the raw layer.
6. Stored Procedure – Updates the file watermark.

Full-load workflows are also implemented for Blob Storage and Airtable.

## Databricks – Medallion Architecture

Data processing is organized into three layers using PySpark and Delta Lake.

### 1. Bronze Layer

- Ingests raw data from the landing zone.
- Uses metadata-driven notebooks.
- Supports idempotent processing.
- Maintains ingestion audit information.

### 2. Silver Layer

- Cleans and transforms Bronze data.
- Performs data quality checks and deduplication.
- Handles rejected and quarantined records.
- Implements SCD Type 2.
- Handles late-arriving data.
- Uses Delta MERGE for upsert operations.
- Maintains watermark information.
- Supports metadata-driven and idempotent processing.

### 3. Gold Layer

- Builds analytical datasets using a Star Schema.
- Contains four dimension tables and four fact tables.
- Provides curated data for downstream SQL analytics.

## PySpark Performance Optimization

Performance optimization techniques are applied across Silver and Gold processing:

- DataFrame caching using `.cache()`
- Broadcast Joins
- Delta Lake `OPTIMIZE`
- `ZORDER` for data skipping
- `VACUUM` for obsolete file cleanup

A separate maintenance notebook performs optimization and vacuum operations on Gold layer and silver layer.

## Analytics Layer

The Gold layer is exposed through SQL views and business queries.

### Analytical SQL Views

1. `vw_order_details`
2. `vw_sales_analysis`
3. `vw_payment_analysis`
4. `vw_delivery_analysis`
5. `vw_review_analysis`

These views support analytical queries related to orders, sales, payments, deliveries, and customer reviews.

## Error Notifications

Azure Logic Apps is used to send Gmail notifications when pipeline failures occur.

## Repository Structure

```text
Azure-Databricks-Retail-Data-Engineering/
│
├── README.md
│
├── architecture/
│   └── architecture.png
│
├── adf/
│   ├── pipeline/
│   └── linked_services/
│
├── databricks_notebooks/
│   ├── bronze/
│   ├── silver/
│   ├── gold/
│   └── maintenance/
│
├── sql_analytics/
│   └── queries.sql
│
└── docs_ss/
    └── screenshots
```

## Key Engineering Concepts Demonstrated

- Metadata-driven pipeline orchestration
- Multi-source data ingestion
- Full and incremental data loading
- Watermark-based processing
- File-based incremental ingestion
- Self-Hosted Integration Runtime
- Medallion Architecture
- Delta Lake MERGE operations
- SCD Type 2
- Late-arriving data handling
- Data quality and quarantine handling
- Star Schema data modeling
- PySpark performance optimization
- Pipeline failure notifications

## Documentation

ADF pipeline screenshots are included in the repository to document pipeline design, activity configurations, source-specific workflows, and ingestion logic.

## Future Improvements

- Add automated deployment and CI/CD for pipeline definitions.
- Implement Unity Catalog for centralized governance.
- Expand data quality monitoring and operational observability.
- Add more advanced pipeline monitoring and recovery mechanisms.etc..
---

**Note:** This is a portfolio and learning project demonstrating an end-to-end cloud data engineering architecture.
