# Power BI Data Model - Required DAX Measures

This document provides the complete DAX code and analytical explanations for the core operational measures implemented in the DP World Sokhna Terminal dashboard.

---

## 1. Core Operations Measures

### `[Total Container Moves]`
*   **DAX Code:**
    ```dax
    Total Container Moves = COUNTROWS('fact_container_movement')
    ```
*   **Explanation:** Calculates the total container throughput (discharge, load, and shifts) across the terminal during the filtered period. Sourced as a simple, high-performance row count of the main operational fact table.

### `[Avg Crane Cycle Seconds]`
*   **DAX Code:**
    ```dax
    Avg Crane Cycle Seconds = 
    VAR TotalSeconds = SUM('fact_container_movement'[CraneCycleTimeSeconds])
    VAR TotalMoves = [Total Container Moves]
    RETURN
        DIVIDE(TotalSeconds, TotalMoves, 0)
    ```
*   **Explanation:** Measures the average productivity of terminal cranes per container move. Employs the `DIVIDE` function to safely handle potential division-by-zero errors (returning `0` if no moves occurred).

---

## 2. Gate & Landside Performance Measures

### `[Gate-Ins Count]`
*   **DAX Code:**
    ```dax
    Gate-Ins Count = COUNTROWS('fact_gate_transaction')
    ```
*   **Explanation:** Counts the total number of trucks entering the terminal. Operates over the active relationship between the fact's `GateInDateKey` and the dimension's `date_id`.

### `[Gate-Outs Count]`
*   **DAX Code:**
    ```dax
    Gate-Outs Count = 
    CALCULATE(
        COUNTROWS('fact_gate_transaction'),
        USERELATIONSHIP('fact_gate_transaction'[GateOutDateKey], 'dim_dates'[date_id])
    )
    ```
*   **Explanation:** Counts the total number of trucks exiting the terminal. Utilizes `USERELATIONSHIP` to temporarily activate the inactive relationship on `GateOutDateKey`, ensuring gate-out transactions are filtered by their actual exit date rather than their entry date.

### `[Avg Truck Turnaround Minutes]`
*   **DAX Code:**
    ```dax
    Avg Truck Turnaround Minutes = 
    CALCULATE(
        AVERAGEX(
            'fact_gate_transaction',
            DATEDIFF('fact_gate_transaction'[GateInTime], 'fact_gate_transaction'[GateOutTime], MINUTE)
        ),
        USERELATIONSHIP('fact_gate_transaction'[GateOutDateKey], 'dim_dates'[date_id])
    )
    ```
*   **Explanation:** Calculates the average duration (in minutes) a truck spends inside the terminal. It uses `AVERAGEX` as an iterator to calculate row-level differences and activates the inactive exit date relationship to ensure correct date slicing.

### `[Trucks Still in Port]`
*   **DAX Code:**
    ```dax
    Trucks Still in Port = 
    CALCULATE(
        COUNTROWS('fact_gate_transaction'),
        ISBLANK('fact_gate_transaction'[GateOutTime])
    ) + 0
    ```
*   **Explanation:** An advanced operational metric counting trucks currently inside the port (entered but not exited). Appending `+ 0` ensures the KPI card elegantly displays `0` instead of a blank value when no trucks are remaining.

---

## 3. Advanced Trend & Vessel Performance Measures

### `[Moves YoY %]`
*   **DAX Code:**
    ```dax
    Moves YoY % = 
    VAR CurrentMoves = [Total Container Moves]
    VAR PriorYearMoves = CALCULATE([Total Container Moves], SAMEPERIODLASTYEAR('dim_dates'[date]))
    RETURN
        DIVIDE(CurrentMoves - PriorYearMoves, PriorYearMoves, 0)
    ```
*   **Explanation:** Measures the year-over-year percentage growth of container throughput. It uses `SAMEPERIODLASTYEAR` to shift the context back by 12 months. Since the provided Sokhna Terminal dataset strictly spans a 12-month period (April 2025 to March 2026), this measure correctly evaluates to `0.00%` due to empty 2024 records.

### `[Moves MoM %]`
*   **DAX Code:**
    ```dax
    Moves MoM % = 
    VAR CurrentMoves = [Total Container Moves]
    VAR PriorMonthMoves = CALCULATE([Total Container Moves], PREVIOUSMONTH('dim_dates'[date]))
    RETURN
        DIVIDE(CurrentMoves - PriorMonthMoves, PriorMonthMoves, 0)
    ```
*   **Explanation:** An alternative, highly active growth metric showing month-over-month throughput changes. It uses `PREVIOUSMONTH` to shift filter context, allowing seamless percentage tracking across the 2025/2026 boundary.

### `[Moves 7-Day Rolling Avg]`
*   **DAX Code:**
    ```dax
    Moves 7-Day Rolling Avg = 
    AVERAGEX(
        DATESINPERIOD(
            'dim_dates'[date],
            LASTDATE('dim_dates'[date]),
            -7,
            DAY
        ),
        [Total Container Moves]
    )
    ```
*   **Explanation:** Calculates the rolling 7-day average of container moves to smooth out daily operational volatility and clearly surface the underlying terminal productivity trend on the line chart.

### `[Berth Delay Avg Hours]`
*   **DAX Code:**
    ```dax
    Berth Delay Avg Hours = 
    AVERAGEX(
        'fact_vessel_call',
        IF('fact_vessel_call'[BerthDelayHours] < 0, 0, 'fact_vessel_call'[BerthDelayHours])
    )
    ```
*   **Explanation:** Calculates the average delay of vessels at the berth (ATA - ETA) in hours. It uses an `IF` statement inside `AVERAGEX` to treat early arrivals (negative delay values) as `0` delay, which is the correct business logical standard in port operations.

### `[Avg Vessel Stay Hours]`
*   **DAX Code:**
    ```dax
    Avg Vessel Stay Hours = AVERAGE('fact_vessel_call'[StayHours])
    ```
*   **Explanation:** Measures the average time (in hours) a vessel spends at the berth (ATD - ATA), reflecting cargo handling and terminal turnaround efficiency.