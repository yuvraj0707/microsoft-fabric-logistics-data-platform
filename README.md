# 🚚 Microsoft Fabric Logistics Data Platform

An end-to-end **data engineering and analytics solution built with Microsoft Fabric** for ingesting, transforming, modeling, orchestrating, and analyzing logistics shipment data.

The project demonstrates a production-style architecture using **incremental ingestion, metadata-driven pipelines, Medallion Architecture, PySpark, Delta Lake, dimensional modeling, Direct Lake, DAX, and Power BI**.

---

## 📌 Project Overview

The objective of this project is to build a scalable logistics data platform capable of processing shipment, carrier, customer, route, SLA, lane, and fuel surcharge data.

The solution supports:

- Initial batch ingestion
- Metadata-driven batch processing
- Watermark-based incremental loading
- Bronze, Silver, and Gold Medallion Architecture
- Data quality validation and rejected-record quarantine
- PySpark transformations
- Delta Lake storage
- Gold star-schema modeling
- Automated pipeline orchestration
- Direct Lake semantic modeling
- Power BI freight and carrier performance analytics

---

## 🏗️ Architecture

```text
CSV / Source Files
        │
        ▼
Microsoft Fabric SQL Database
        │
        ▼
Fabric Data Factory Pipelines
        │
        ▼
┌───────────────────────┐
│     BRONZE LAYER      │
│ Raw / source-aligned  │
└──────────┬────────────┘
           │
           ▼
      PySpark ETL
           │
           ▼
┌───────────────────────┐
│     SILVER LAYER      │
│ Cleaned & enriched    │
└──────────┬────────────┘
           │
           ▼
┌───────────────────────┐
│      GOLD LAYER       │
│ Star schema / BI      │
└──────────┬────────────┘
           │
           ▼
Direct Lake Semantic Model
           │
           ▼
        Power BI
```

---

## 🔄 Data Pipeline

### Initial ingestion

The initial shipment dataset contains **5,000 shipment records**.

A metadata-driven batch pipeline divides the source into multiple ranges using a SQL control table and processes those ranges using:

```text
Lookup
   ↓
ForEach
   ↓
Copy Data
```

This demonstrates parameterized and metadata-driven ingestion rather than hard-coded individual copy activities.

### Incremental ingestion

New shipment data is loaded using a **watermark-based incremental pattern**.

The pipeline determines the highest shipment ID already processed and retrieves only records with a greater ID.

```text
Current Bronze MAX shipment_id
              │
              ▼
       Incremental Watermark
              │
              ▼
Source shipment_id > watermark
              │
              ▼
        Bronze append
```

Incremental datasets increased shipment volume from:

```text
Initial        5,000
2025           +314
2026           +339
--------------------
Bronze total   5,653
```

Final watermark:

```text
SHP0005653
```

---

## 🥉 Bronze Layer

Bronze preserves source-aligned data for downstream processing.

Major Bronze tables include:

```text
shipments
carriers
customers
routes
lane_mapping
carrier_sla
fuel_surcharge_rates
carriers_mapping_2026
incremental_watermark
```

Final shipment volume:

**5,653 records**

---

## 🥈 Silver Layer

PySpark is used to validate, clean, enrich, and prepare shipment data.

Data-quality checks include:

- Missing shipment IDs
- Invalid or non-positive shipment weights
- Missing freight revenue
- Void shipments
- Duplicate records
- Reference-data enrichment
- Fuel-rate normalization
- Carrier SLA enrichment
- Customer enrichment
- Route and lane enrichment

Records failing required quality rules are written to:

```text
Opex_Silver.shipments_rejects
```

Validated records are written to:

```text
Opex_Silver.silver_freight_transactions
```

### Silver validation

```text
Bronze shipments:     5,653
Valid Silver records: 5,358
Unique shipments:     5,358
Invalid weights:      0
Null shipment IDs:    0
Null revenue:         0
```

---

## 🥇 Gold Layer

The Gold layer provides a dimensional model optimized for analytics.

### Star Schema

```text
                 dim_customer
                      │
                      │ 1
                      │
                      *
dim_carrier ───── fact_shipments ───── dim_route
                      *
                      │
                      │ 1
                      │
                   dim_date
```

Gold tables:

```text
fact_shipments
dim_customer
dim_carrier
dim_route
dim_date
```

Validated dimensions:

| Table | Rows |
|---|---:|
| fact_shipments | 5,358 |
| dim_customer | 200 |
| dim_carrier | 30 |
| dim_route | 50 |
| dim_date | 1,372 |

All Gold foreign-key validation checks returned **0 missing keys**.

---

## ⚙️ Master Orchestration

The complete platform is orchestrated through:

`PL_Opex_Logistics_Master`

```text
RUN_INCREMENTAL_SHIPMENTS
          │
          ▼
RUN_BRONZE_REFERENCE_LOAD
          │
          ▼
RUN_SILVER_GOLD_TRANSFORM
          │
          ▼
UPDATE_WATERMARK
```

The master pipeline was successfully tested in a **no-new-data rerun scenario**.

Final validation after rerunning:

```text
Bronze:    5,653
Silver:    5,358
Gold:      5,358
Watermark: SHP0005653
```

No duplicate shipments were introduced.

---

## 📊 Power BI Analytics

A Direct Lake semantic model connects the Gold star schema to Power BI.

### Executive Freight Performance

The executive dashboard includes:

- Total Shipments
- Total Freight Revenue
- On-Time Delivery %
- Total Fuel Surcharge
- Monthly Freight Revenue Trend
- Shipment Status Mix
- Freight Revenue by Carrier
- Year and Carrier filters

Key overall metrics:

```text
Total Shipments:       5,358
Total Freight Revenue: $227.30M
On-Time Delivery:      23.8%
Total Fuel Surcharge:  $19.95M
```

![Executive Freight Performance](images/05_executive_overview.png)

---

## 🚛 Carrier Performance & SLA Analysis

A second report page focuses on carrier operational performance.

It includes:

- Carrier filtering
- Year filtering
- On-Time Delivery %
- Average Days Late
- Shipment Volume
- Carrier on-time ranking
- Actual On-Time % vs SLA Target %

Average SLA target:

**91.3%**

Overall actual on-time delivery:

**23.8%**

This highlights a substantial gap between contractual carrier service expectations and observed delivery performance.

![Carrier Performance and SLA Analysis](images/06_carrier_sla_analysis.png)

---

## 🧰 Technology Stack

| Area | Technology |
|---|---|
| Platform | Microsoft Fabric |
| Source | Fabric SQL Database / CSV |
| Orchestration | Fabric Data Factory Pipelines |
| Storage | OneLake |
| Lakehouse | Microsoft Fabric Lakehouse |
| Table Format | Delta Lake |
| Processing | Apache Spark / PySpark |
| Querying | T-SQL / Spark SQL |
| Architecture | Medallion Architecture |
| Modeling | Star Schema |
| Semantic Layer | Direct Lake |
| Analytics | Power BI |
| Measures | DAX |
| Version Control | Git / GitHub |

---

## 📁 Repository Structure

```text
microsoft-fabric-logistics-data-platform/
│
├── README.md
│
├── notebooks/
│   ├── NB_BRONZE_REFERENCE_LOAD.ipynb
│   ├── NB_BRONZE_TO_SILVER_FREIGHT.ipynb
│   └── NB_Get_LastLoadedID.ipynb
│
├── sql/
│   ├── 01_create_shipments_table.sql
│   ├── 02_create_control_table.sql
│   └── 03_validation_queries.sql
│
├── pipelines/
│   └── README.md
│
├── docs/
│   ├── data-quality-rules.md
│   └── incremental-loading.md
│
└── images/
    ├── 01_fabric_workspace.png
    ├── 02_master_pipeline.png
    ├── 03_medallion_lakehouse.png
    ├── 04_gold_star_schema.png
    ├── 05_executive_overview.png
    └── 06_carrier_sla_analysis.png
```

---

## 🔑 Key Engineering Concepts Demonstrated

This project demonstrates practical implementation of:

- End-to-end data platform development
- Batch ingestion
- Incremental data loading
- Watermark processing
- Metadata-driven pipelines
- Pipeline orchestration
- Medallion Architecture
- Data-quality validation
- Reject/quarantine handling
- PySpark ETL
- Delta Lake
- Dimensional modeling
- Surrogate keys
- Star-schema design
- Direct Lake
- Semantic modeling
- DAX
- Power BI analytics

---

## 📈 Final Pipeline Validation

```text
Pipeline Status: SUCCEEDED

Bronze Shipments:     5,653
Silver Transactions:  5,358
Gold Fact Shipments:  5,358
Watermark:             SHP0005653
```

The final master pipeline successfully executes the logistics data workflow from incremental ingestion through Gold-layer generation and watermark management.

---

## 👤 Author

**Yuvraj Laxman Harad**

Data Engineering | Data Analytics | Microsoft Fabric | PySpark | SQL | Power BI
