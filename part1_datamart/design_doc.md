# DP World - Data Mart Design Document

## Overview

This document provides a detailed technical overview of the architectural decisions, data modeling choices, ETL implementation patterns, and Business Intelligence design adopted for the DP World Port Operations Data Mart.

---

# 📑 Table of Contents

1. Fact Table Grain
2. SCD Type 2 Design (`dim_customer`)
3. Date Dimension Design
4. Data Quality Strategy
5. Scaling Strategy (10M+ Rows)
6. Auditing & Error Handling Framework
7. Power BI Modeling & DAX Decisions

---

# 1. Fact Table Grain

![DP World Star Schema Model](screenshots/star_schema.png)

Choosing the correct granularity (**grain**) is critical for:

- Preventing information loss
- Supporting detailed analysis
- Preserving business accuracy

---

## Fact Table Definitions

| Fact Table | Source | Grain | Business Justification |
|------------|---------|---------|---------|
| `fact_container_movement` | ContainerMovements | One row per crane move | Supports crane productivity and vessel operations analysis |
| `fact_vessel_call` | VesselCalls | One row per vessel visit | Supports berth and voyage KPIs |
| `fact_gate_transaction` | GateTransactions | One row per truck transaction | Supports truck turnaround analysis |

---

# 2. SCD Type 2 Design (`dim_customer`)

## Design Objective

The built-in SSIS SCD Wizard was intentionally avoided because it does not scale efficiently for production workloads.

A custom SSIS implementation was developed to provide:

- Full SCD Type 2 support
- Idempotent execution
- Better performance
- Greater operational control

---

## Data Flow Architecture

```text
[OLE DB Source]
        │
        ▼
[Conditional Split]
        │
 ┌──────┴──────┐
 │             │
 ▼             ▼
Active      History
Stream      Stream
```

---

## Active Stream

### Lookup

```sql
WHERE IsCurrent = 1
```

Business Key:

```text
CustomerID
```

---

### Type 1 Updates

Triggered when:

- CustomerName
- Country
- ActiveFlag

change.

Action:

```text
Update existing record
```

---

### Type 2 Updates

Triggered when:

- CustomerTier
- CreditLimit

change.

Actions:

#### Expire Current Record

```text
IsCurrent = 0
ValidTo = Incoming.ValidFrom
```

#### Insert New Version

```text
IsCurrent = 1
ValidTo = NULL
```

---

## History Stream

To prevent duplicate history loads:

Lookup Key:

```text
CustomerID + ValidFrom
```

| Result | Action |
|----------|----------|
| Match Found | Ignore |
| No Match | Insert |

---

# 3. Date Dimension Design

## Date Range

```text
2025-01-01 → 2026-12-31
```

Operational range:

```text
2025-04-01 → 2026-03-31
```

The additional dates protect against:

- Early-arriving facts
- Late-arriving facts
- Delayed vessel events

---

## Fiscal Calendar

Fiscal Year Start:

```text
April 1
```

Example:

| Calendar Month | Fiscal Year | Fiscal Quarter |
|---------------|---------------|---------------|
| January 2025 | FY2024 | Q4 |

---

## SSIS Date Optimization

Source timestamps are converted in SQL before entering SSIS:

```sql
CAST(ATA AS DATE) AS ArrivalDateOnly
```

Benefits:

- Eliminates datatype mismatches
- Reduces validation issues
- Improves package stability

---

# 4. Data Quality Strategy

The following quality controls were implemented.

| Issue | Risk | Mitigation |
|---------|---------|---------|
| Mixed date formats | Package failures | `TRY_CAST()` conversion |
| NULL values | FK violations | Unknown Members |
| Leading/trailing spaces | Lookup mismatches | `TRIM()` |
| Historical duplicates | Duplicate rows | Active/History split |

---

## Unknown Member Strategy

| Object | Default Key |
|----------|----------|
| Dimensions | -1 |
| Date Dimension | 0 |

All lookups use:

```text
Ignore Failure
```

Unmatched rows are redirected to default members.

---

# 5. Scaling Strategy (10M+ Rows)

## 1. Incremental Extraction

Replace full loads with High-Water Mark extraction.

Stored value:

```text
LastModifiedDate
```

Only changed rows are loaded.

### Benefits

- Faster execution
- Reduced I/O
- Lower infrastructure cost

---

## 2. Bulk SCD Processing

Replace:

```text
OLE DB Command
```

with:

```sql
MERGE
```

executed inside SQL Server.

### Benefits

- Reduced locking
- Higher throughput
- Better scalability

---

## 3. Table Partitioning

Partition large fact tables using:

```text
DateKey
```

Examples:

- Monthly partitions
- Quarterly partitions

### Benefits

- Faster scans
- Improved index maintenance
- Better Power BI performance

---

# 6. Auditing & Error Handling Framework

## Architecture

```text
Pipeline Success
        │
        ▼
 Capture Row Counts
        │
        ▼
   dbo.AuditLog


Pipeline Failure
        │
        ▼
 Redirect Row
        │
        ▼
   dbo.ErrorLog
```

---

## Audit Logging

Table:

```text
dbo.AuditLog
```

Captured Information:

- Package Name
- Start Time
- End Time
- Status
- Row Counts
- Duration

---

## Error Logging

Table:

```text
dbo.ErrorLog
```

Captured Information:

- Package Name
- Task Name
- Error Code
- Error Column
- Failure Timestamp

---

## Error Redirection Strategy

Configured Components:

- Flat File Source
- Data Conversion
- OLE DB Destination

Behavior:

```text
Error Output = Redirect Row
```

This prevents dirty records from stopping the entire pipeline.

---

# 7. Power BI Modeling & DAX Decisions

## Star Schema Design

Modeling principles:

- Single-direction relationships
- Dimension-to-Fact filtering
- No bidirectional relationships

Benefits:

- Better performance
- Predictable filter propagation
- Simpler DAX

---

## Inactive Date Relationship

`fact_gate_transaction`

contains two date relationships:

### Active

```text
GateInDateKey
```

### Inactive

```text
GateOutDateKey
```

Activated through:

```DAX
USERELATIONSHIP()
```

---

## Fact-to-Fact Ambiguity Resolution

Relationship:

```text
fact_vessel_call
        ↔
fact_container_movement
```

is intentionally inactive.

This prevents:

- Circular dependencies
- Ambiguous filter paths
- Incorrect aggregations

---

## DAX Highlights

### 7-Day Rolling Average

Functions:

```DAX
DATESINPERIOD()
AVERAGEX()
```

Purpose:

- Smooth daily fluctuations
- Highlight operational trends

---

### Truck Turnaround KPI

Functions:

```DAX
DATEDIFF()
AVERAGEX()
```

Purpose:

- Calculate average truck turnaround time

---

### Active Trucks in Port KPI

Functions:

```DAX
ISBLANK()
```

Returns:

```text
0
```

instead of blank values when no trucks remain inside the terminal.

---

### SCD Type 2 Validation Visual

A stacked column chart grouped by:

```text
CustomerTier
```

demonstrates that historical customer activity is attributed to the correct version of the customer dimension based on transaction date.

---