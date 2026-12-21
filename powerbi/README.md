# SpendIQ – Power BI Dashboard

## Overview
This folder contains the Power BI dashboard for the SpendIQ Corporate Expense Policy Compliance & Financial Leakage Analytics project.

## Dashboard Pages
1. **Executive Overview** – Overall spend, transaction volume, potential policy exceptions and potential financial exposure.
2. **Policy Compliance** – Department-wise and expense-category-wise policy exception analysis.
3. **Supplier & Invoice Risk** – Past-due invoices, supplier exposure and overdue status mismatches.
4. **Investigation Management** – Investigation backlog, severity, unresolved cases and team-level performance.

## Data Sources
The dashboard uses four MySQL views:
- `vw_executive_overview`
- `vw_policy_compliance`
- `vw_supplier_invoice_risk`
- `vw_investigation_management`

## Important Notes
- The dataset is synthetic and created for educational and portfolio purposes.
- Potential exceptions are screening indicators based on the policy rules validated in this project.
- Potential excess amount is not confirmed financial loss.
- Some policy bases require additional data or validation before exceptions can be confirmed.

## Tools
Power BI Desktop | MySQL

