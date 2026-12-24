# PalmPay Ledger & Settlement Reconciliation

An end-to-end **dbt + PostgreSQL** analytics engineering pipeline simulating a Nigerian fintech wallet ledger, fee validation engine, and automated bank settlement reconciliation workflow.

---

## Architecture & Data Lineage

The project follows a standard three-layer dbt medallion architecture (`staging` -> `intermediate` -> `mart`), standardized to West Africa Time (`Africa/Lagos`, UTC+1).

```text
raw.users ─────────────► stg_palmpay__users ──────────────┬──► int_ledger__txns_enriched ──► fct_ledger_txns (core)
                                                          │
raw.ledger_txns ───────► stg_palmpay__ledger_txns ────────┼──► dim_users (core)
                                                          │
raw.bank_settlements ──► stg_palmpay__bank_settlements ───┴──► int_settlements__reconciled ──► fct_settlement_recon (finance)
```

### Model Layers

| Layer | Materialization | Models | Purpose |
| :--- | :--- | :--- | :--- |
| **Staging** | `view` | `stg_palmpay__users`<br>`stg_palmpay__ledger_txns`<br>`stg_palmpay__bank_settlements` | Casts data types (`UUID`, `numeric(18,2)`), standardizes timestamps to `WAT`, and enforces source contract tests. |
| **Intermediate** | `view` | `int_ledger__txns_enriched`<br>`int_settlements__reconciled` | Joins user KYC/status metadata, validates tiered fee logic (`₦50` vs `₦10`), and performs a `FULL OUTER JOIN` reconciliation against bank settlements. |
| **Mart** | `table` | `dim_users` (`core`)<br>`fct_ledger_txns` (`core`)<br>`fct_settlement_recon` (`finance`) | Business-ready dimensional and fact models with surrogate keys (`_key`) and reconciliation classifications. |

---

## Key Business Logic

* **Tiered Fee Validation (`int_ledger__txns_enriched`)**: Flags discrepancies (`has_fee_mismatch`) where recorded `fee_ngn` deviates from expected platform rules (`₦50.00` for principal amounts `> ₦10,000.00`, `₦10.00` otherwise).
* **Frozen Account Auditing (`int_ledger__txns_enriched`)**: Flags transactions (`is_frozen_user_txn`) linked to wallet profiles currently in `FROZEN` status.
* **Automated Reconciliation (`int_settlements__reconciled`)**: Classifies every ledger/bank pair into one of six audit states: `MATCHED`, `AMOUNT_BREAK`, `MISSING_SETTLEMENT`, `UNEXPECTED_SETTLEMENT`, `NON_SETTLED_STATE`, or `ORPHAN_SETTLEMENT`.

---

## Scale & Performance Profile

### Current Seeded Volume (`notebooks/seed-generator.ipynb`)
* **Users (`raw.users`)**: `1,000` registered wallet profiles (`50%` Tier 1, `35%` Tier 2, `15%` Tier 3; `~5%` frozen accounts).
* **Ledger Transactions (`raw.ledger_txns`)**: `25,000` transactions spanning a 14-day window (`90%` `SUCCESS`, `7%` `FAILED`, `3%` `PENDING`).
* **Bank Settlements (`raw.bank_settlements`)**: `~22,500` settled records (`22,494` generated on seed `4`), simulating a `~0.2%` settlement amount break rate (`0.998x` settled principal) and a `2-hour` settlement lag.
* **Data Quality Suite**: **59 compiled generic & package tests** (`unique`, `not_null`, `relationships`, `accepted_values`, `dbt_utils.expression_is_true`, and `dbt_utils.recency`) executed across all layers.

### Execution & Warehouse Footprint
* **Concurrency**: Configured for `4` parallel dbt threads against PostgreSQL 17 (`postgres:17-alpine`).
* **Materialization Strategy**: Staging and intermediate transformations execute as lightweight views to avoid intermediate disk I/O, materializing only the 3 final mart tables (`dim_users`, `fct_ledger_txns`, `fct_settlement_recon`).
* **Scaling Considerations for Production**:
  * At `25k` rows, full-refresh table builds and `FULL OUTER JOIN` reconciliation complete in sub-second warehouse execution times.
  * When scaling beyond `10M+` ledger rows, convert `fct_ledger_txns` and `fct_settlement_recon` to **incremental models** partitioned/clustered on `created_at_wat` (with a 24–72 hour lookback window to capture late-arriving bank settlements) and index `txn_id` and `ledger_txn_id` on source tables.

---

## Quickstart

### Prerequisites
* **Docker** & **Docker Compose**
* **Python 3.12+** with [`uv`](https://github.com "uv python package manager") installed

### 1. Start PostgreSQL & Seed Raw Data
Spins up the `postgres:17-alpine` container (`localhost:5432`) and executes `notebooks/seed-generator.ipynb` to populate the `raw` schema:
```bash
chmod +x setup-and-seed.sh run.sh teardown-vol.sh
./setup-and-seed.sh
```

### 2. Run dbt Models & Tests
Validates the connection, builds all views/tables into the `dbt_dev` schema, and runs all 59 data quality tests:
```bash
./run.sh
```

### 3. Teardown
Stops the database container and removes the persistent `pgdata` volume:
```bash
./teardown-vol.sh
```

---

## Project Structure

```text
├── compose.yml                  # PostgreSQL 17 service configured to Africa/Lagos
├── dbt_project.yml              # dbt configuration, materializations, and session timezone hook
├── profiles.yml                 # Local dev connection profile (dbname: analytics, schema: dbt_dev)
├── packages.yml                 # dbt-labs/dbt_utils (v1.4.2)
├── pyproject.toml               # Python dependencies (dbt-postgres, pandas, numpy, faker, jupyter)
├── notebooks/
│   └── seed-generator.ipynb     # Synthetic Nigerian fintech ledger & bank settlement generator
├── models/
│   ├── docs.md                  # Reusable column and business-rule doc blocks
│   ├── staging/                 # Source definitions, type casting, and WAT normalization
│   ├── intermediate/            # Fee validation and full-outer-join reconciliation logic
│   └── mart/                    # Core (dim_users, fct_ledger_txns) & Finance (fct_settlement_recon)
├── setup-and-seed.sh            # Starts Docker Postgres and executes seed notebook
├── run.sh                       # Runs dbt debug, dbt run, and dbt test
└── teardown-vol.sh              # Tears down Docker containers and volumes
```

---

## License

Licensed under the [MIT License](LICENSE).
