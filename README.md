# DP World - Data & Analytics Engineer Technical Assessment (Complete Solution)

## Overview

This repository contains the complete end-to-end **Data Warehousing**, **ETL**, and **Business Intelligence** solution developed for the **Data & Analytics Engineer (Outsourced Opportunity)** role at **DP World – Sokhna Terminal**.

The project delivers a production-style **Star Schema Data Mart** built on **SQL Server** using **SSIS**, with a complete reporting layer implemented in **Power BI**.

### Key Capabilities

- Historical Initial Loads
- Incremental Daily Loads
- Slowly Changing Dimensions (Type 1 & Type 2)
- Centralized Auditing & Error Handling
- Power BI Executive Dashboard
- Star Schema Data Warehouse Design

---

# 📑 Table of Contents

- [Tool Versions Used](#-tool-versions-used)
- [Setup & Execution Instructions](#-setup--execution-instructions)
- [Architectural Assumptions](#-architectural-assumptions)
- [Written Questions & Answers](#-written-questions--answers)
  - [Data Warehousing](#1-data-warehousing)
  - [SSIS](#2-ssis)
  - [Power-BI](#3-power-bi)

---

# 🛠️ Tool Versions Used

| Component | Technology |
|------------|------------|
| Database Engine | Microsoft SQL Server 2019+ |
| ETL Tool | SQL Server Integration Services (SSIS) / Visual Studio 2022 |
| BI Reporting Tool | Power BI Desktop (Latest Version) |
| Pre-processing | Python 3.10 (Pandas Library) |

---

# 🚀 Setup & Execution Instructions

## Step 1 – Pre-processing (Excel → CSV)

To ensure pipeline stability and avoid Excel driver limitations in SSIS, run:

```bash
python scripts/convert_excel_to_csv.py
```

> **Note:** Ensure all generated CSV files are stored in the directory mapped to the SSIS project parameter.

---

## Step 2 – Database Initialization

Open **SQL Server Management Studio (SSMS)** and execute the following scripts in order.

### 1. Create Schemas

```sql
01_create_schemas.sql
```

Creates:

- `stg`
- `mart`

---

### 2. Create Staging Tables

```sql
02_create_staging_tables.sql
```

Creates all staging tables.

---

### 3. Create Audit & Error Logging Tables

```sql
05_create_audit_and_error_tables.sql
```

Creates:

- `dbo.AuditLog`
- `dbo.ErrorLog`

---

### 4. Create Mart Tables Procedure

```sql
03_create_sp_mart_tables.sql
```

Compiles:

```sql
dbo.sp_CreateMartTables
```

This procedure:

- Creates all Data Mart tables
- Seeds Unknown Members
- Seeds default Date records

Execute:

```sql
EXEC dbo.sp_CreateMartTables;
```

---

### 5. Populate Date Dimension

```sql
04_populate_dim_dates.sql
```

Seeds `dim_dates` from:

```text
2025-01-01 → 2026-12-31
```

Including fiscal calendar attributes.

---

## Step 3 – Execute SSIS

1. Open the SSIS project.
2. Open `Project.params`.
3. Update:

```text
CsvFolderPath
```

4. Execute the master package.

### Control Flow Sequence

```text
Load Staging
      ↓
Seed Default Members
      ↓
Load Dimensions
      ↓
Load Facts
```

---

## Step 4 – Power BI

Open:

```text
part2_powerbi/dashboard.pbix
```

Then click:

```text
Home → Refresh
```

to load the latest warehouse data.

---

# 📌 Architectural Assumptions

## 1. Excel → CSV Conversion

To avoid:

- 32-bit / 64-bit Excel driver conflicts
- Mixed datatype issues

all source worksheets were converted to CSV using Python before SSIS ingestion.

---

## 2. Parameterized Paths

All Flat File Connection Managers use:

```text
CsvFolderPath
```

as a Project Parameter.

No hardcoded file paths exist.

---

## 3. Staging Data Types

All staging columns were intentionally created as:

```sql
NVARCHAR
```

This prevents failures caused by:

- Dirty data
- Mixed date formats
- Invalid source values

Type enforcement occurs downstream.

---

## 4. Bounded Date Dimension & Fiscal Calendar

The Date Dimension spans:

```text
2025-01-01 → 2026-12-31
```

while operational data spans:

```text
2025-04-01 → 2026-03-31
```

Additional dates accommodate:

- Early arriving records
- Late arriving records

Fiscal Year begins:

```text
April 1st
```

---

## 5. Manual SCD Type 2

The built-in SSIS SCD Wizard was intentionally avoided.

`dim_customer` uses:

- Conditional Split
- Lookup
- OLE DB Command
- OLE DB Destination

to implement:

### Type 2 Attributes

- CustomerTier
- CreditLimit

### Type 1 Attributes

- CustomerName
- Country
- ActiveFlag

---

## 6. Unknown Member Handling

Default surrogate keys:

| Object | Default Key |
|----------|----------|
| Dimensions | -1 |
| dim_dates | 0 |

All lookups use:

```text
Ignore Failure
```

Unmatched rows are redirected and mapped to default keys.

---

## 7. Auditing & Error Framework

### AuditLog

Captures:

- Package Name
- Start Time
- End Time
- Status
- Row Counts

### ErrorLog

Captures:

- Failed Rows
- Package Name
- Task Name
- Error Description

All critical components use:

```text
Redirect Row
```

for Error and Truncation outputs.

---

## 8. Data Load Sequencing

Execution order is enforced:

```text
Load Dimensions
       ↓
Load Facts
```

using Success Precedence Constraints.

---

## 9. Power BI Modeling Decisions

### Star Schema Enforcement

- Single Direction Relationships
- Dimension → Fact Filtering

### Inactive Relationship (Gate Out)

`fact_gate_transaction`

contains:

- Active → GateInDateKey
- Inactive → GateOutDateKey

Activated through:

```DAX
USERELATIONSHIP()
```

---

### Inactive Fact-to-Fact Relationship

The relationship between:

- fact_vessel_call
- fact_container_movement

is intentionally inactive to prevent ambiguity.

---

# 📝 Written Questions & Answers

# 1. Data Warehousing

## Q1. Difference Between SCD Type 1 and Type 2

### SCD Type 1

Overwrites existing data.

No historical tracking.

Applied to:

- dim_terminal
- dim_equipment

---

### SCD Type 2

Creates a new record for every tracked change.

Uses:

- ValidFrom
- ValidTo
- IsCurrent

Applied to:

- dim_customer

Tracked attributes:

- CustomerTier
- CreditLimit

---

## Q2. Why Use Surrogate Keys?

### 1. SCD Type 2 Support

One business customer can have multiple historical versions.

Example:

```text
CustomerID = 11
```

can exist as:

- Bronze
- Silver

A surrogate key uniquely identifies each version.

### 2. Performance

Integer keys:

- Join faster
- Consume less storage
- Reduce index size

---

## Q3. Date Outside Date Dimension Range

The Lookup uses:

```text
Ignore Failure
```

Unmatched rows become:

```text
NULL
```

and are mapped to:

```text
DateKey = 0
```

which points to:

```text
1900-01-01
```

inside `dim_dates`.

---

# 2. SSIS

## Q1. Why Not Use the SSIS SCD Wizard?

The wizard relies on:

```text
RBAR (Row By Agonizing Row)
```

processing.

Problems:

- Excessive network calls
- Table locking
- Poor scalability
- Slow performance

Production environments prefer bulk/set-based processing.

---

## Q2. Automated Row Count Reconciliation

### Approach

1. Capture Source Count
2. Capture Staging Count
3. Capture Target Count
4. Compare counts in Control Flow

### On Mismatch

- Log to AuditLog
- Send Alert
- Fail Execution

---

## Q3. Purpose of Staging Layer

The staging layer:

- Isolates source extraction
- Buffers raw data
- Simplifies troubleshooting

Without staging:

- Data type failures
- FK violations
- Performance issues
- Package instability

become significantly more likely.

---

# 3. Power BI

## Q1. Why Only One Active Relationship?

Power BI allows one active relationship to avoid filter ambiguity.

Multiple active paths would create conflicting filter propagation and incorrect aggregations.

---

## Q2. USERELATIONSHIP vs CROSSFILTER

### USERELATIONSHIP

Temporarily activates an inactive relationship.

Best for:

- Multiple date relationships

Example:

```DAX
Gate Outs =
CALCULATE(
    COUNTROWS(fact_gate_transaction),
    USERELATIONSHIP(
        fact_gate_transaction[GateOutDateKey],
        dim_dates[DateKey]
    )
)
```

### CROSSFILTER

Changes relationship filter direction.

Useful for:

- Many-to-many scenarios
- Advanced filtering behavior

---

## Q3. KPI Does Not Respect Date Slicer

Investigation Order:

1. Relationship Configuration
2. Date Table Settings
3. DAX Measure Logic
4. Visual-Level Filters
5. Page-Level Filters
6. Report-Level Filters

---