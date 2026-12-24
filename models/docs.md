{% docs user_id %}
Unique zero-padded string identifier for a PalmPay wallet user (e.g., `USR_000000001`).
{% enddocs %}

{% docs full_name %}
Full legal name of the registered wallet user.
{% enddocs %}

{% docs kyc_tier %}
Customer Know Your Customer (KYC) verification level (`TIER_1`, `TIER_2`, or `TIER_3`), which governs wallet balance and transaction limits.
{% enddocs %}

{% docs account_status %}
Current operational status of the user's wallet account (`ACTIVE` or `FROZEN`).
{% enddocs %}

{% docs updated_at_wat %}
Timestamp of the most recent record update, standardized to West Africa Time (`Africa/Lagos`, UTC+1).
{% enddocs %}

{% docs txn_id %}
Unique UUID identifying each transaction initiated on the internal PalmPay wallet ledger.
{% enddocs %}

{% docs txn_type %}
Category of the wallet transaction (`TRANSFER`, `BILL_PAYMENT`, or `AIRTIME`).
{% enddocs %}

{% docs amount_ngn %}
Principal transaction amount in Nigerian Naira (`NGN`), cast to `numeric(18, 2)`.
{% enddocs %}

{% docs fee_ngn %}
Platform transaction fee charged in Nigerian Naira (`NGN`), cast to `numeric(18, 2)` (`₦50.00` for transactions over `₦10,000.00`, `₦10.00` otherwise).
{% enddocs %}

{% docs status %}
Execution state of the ledger transaction (`SUCCESS`, `FAILED`, or `PENDING`).
{% enddocs %}

{% docs created_at_wat %}
Timestamp when the transaction was initially created on the wallet ledger, standardized to West Africa Time (`Africa/Lagos`, UTC+1).
{% enddocs %}

{% docs settlement_id %}
Unique sequential identifier assigned by the settlement processor (e.g., `STL_000001`).
{% enddocs %}

{% docs ledger_txn_id %}
Foreign key UUID linking the bank settlement record back to `txn_id` in `stg_palmpay__ledger_txns`.
{% enddocs %}

{% docs settled_amount_ngn %}
Actual monetary amount settled by the partner bank in Nigerian Naira (`NGN`), cast to `numeric(18, 2)`.
{% enddocs %}

{% docs settled_at_wat %}
Timestamp when the partner bank confirmed settlement, standardized to West Africa Time (`Africa/Lagos`, UTC+1).
{% enddocs %}
