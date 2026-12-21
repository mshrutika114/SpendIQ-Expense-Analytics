
# SpendIQ – Corporate Expense Policy Compliance & Financial Leakage Analytics

## Project Overview

SpendIQ is an end-to-end data analytics project designed to identify potential corporate expense policy exceptions, analyze supplier and invoice payment risks, and monitor investigation backlogs.

The project uses Python, MySQL, Excel, and Power BI to transform raw business data into actionable insights for Finance, Procurement, Compliance, and Internal Audit teams.

**Project Type:** End-to-End Data Analytics  
**Domain:** Finance, Expense Management & Risk Analytics  
**Tools:** Python, Pandas, NumPy, MySQL, Power BI, Excel  
**Dataset:** Synthetic data created for educational and portfolio purposes.

## Business Problem

Organizations process large volumes of employee expenses, supplier invoices, and business transactions. Without effective monitoring, they may face:

- Expenses that potentially violate company policies.
- Transactions requiring additional review.
- Supplier approval and payment-status inconsistencies.
- Overdue invoices and payment risks.
- Delays in resolving investigation cases.
- Gaps in investigation tracking and documentation.

SpendIQ addresses these challenges through structured data analysis and interactive dashboards.

## Project Objectives

1. Identify potential expense policy exceptions.
2. Quantify potential financial exposure.
3. Analyze prohibited expenses and approval patterns.
4. Evaluate supplier and invoice payment risks.
5. Monitor investigation backlogs and case resolution.
6. Build interactive dashboards to support business decisions.

## Dataset Overview

The project uses eight interconnected datasets:

| Dataset | Records |
|---|---:|
| Departments | 8 |
| Employees | 500 |
| Suppliers | 150 |
| Policies | 15 |
| Transactions | 10,000 |
| Policy Checks | 10,000 |
| Invoices | 3,000 |
| Investigations | 500 |
| **Total** | **24,173** |

## Technology & Workflow

### 1. Python – Data Generation
- Created structured synthetic business datasets using Pandas and NumPy.
- Generated interconnected employee, supplier, policy, transaction, invoice, and investigation records.
- Exported datasets as CSV files for downstream analysis.

### 2. MySQL – Data Management & Analysis
- Imported and validated all eight datasets.
- Checked record counts and relationships between tables.
- Developed SQL queries to investigate policy exceptions, invoice aging, supplier risks, and investigation backlogs.
- Created analytical views for Power BI.

### 3. Power BI – Business Intelligence
Developed four interactive dashboard pages:

- **Executive Overview:** Business-level KPIs and potential financial exposure.
- **Policy Compliance:** Potential exceptions by department and expense category.
- **Supplier & Invoice Risk:** Supplier-level invoice aging, unpaid amounts, and status mismatches.
- **Investigation Management:** Case severity, unresolved backlog, closure rates, and team-level workload.

## Key Analytical Findings

### Expense Policy Compliance
- 10,000 transactions analyzed.
- 2,830 potential policy exceptions identified under the validated checks.
- ₹7.73 crore in potential excess amount identified.
- 684 prohibited expense transactions identified.
- 451 prohibited transactions had an Approved status.

### Supplier & Invoice Risk
- 3,000 invoices analyzed.
- 1,278 invoices had passed their due dates.
- Past-due invoice value: approximately ₹31.99 crore.
- 32 invoices had an Overdue status despite having future due dates.

### Investigation Management
- 500 investigation records analyzed.
- 328 cases were unresolved.
- 172 cases were closed.
- 139 unresolved cases were classified as Critical or High severity.
- 17 investigation records had future dates relative to the analysis snapshot.

## Important Analytical Considerations

The dataset is synthetic and intended for portfolio demonstration.

Potential exceptions are screening results, not confirmed fraud, misconduct, or financial loss. The ₹7.73 crore potential excess amount is based on the prohibited-expense and per-transaction policy checks validated in this project. Other policy bases require additional validation.

Past-due invoice value represents invoices whose due dates had passed; it should not be interpreted as confirmed financial loss.

Investigation linkage gaps indicate missing matching records in the available dataset, not necessarily an absence of investigation activity.

## Repository Structure

- `SpendIQ_01_Data_Generation.ipynb` – Python notebook used to generate the datasets.
- `SpendIQ_Datasets.zip` – Exported synthetic CSV datasets.
- `README.md` – Project overview, methodology, and findings.

## Future Improvements

- Extend policy validation to all policy calculation bases.
- Improve duplicate-payment detection using invoice, purchase order, and payment references.
- Add approval workflow and approver-level analysis.
- Develop automated data-quality checks.
- Add dashboard drill-through, filters, and investigation-level insights.
- Explore AI-assisted risk summarization and investigation prioritization.

## Author

**Shrutika S. Mankar**  
Aspiring Data Analyst | SQL | Python | Power BI | Business Analytics

## Power BI Dashboard Preview

### 1. Executive Overview
![Executive Overview](screenshots/01_Executive_Overview.png)

### 2. Supplier & Invoice Risk
![Supplier & Invoice Risk](screenshots/02_Supplier_Invoice_Risk.png)

### 3. Investigation Management
![Investigation Management](screenshots/03_Investigation_Management.png)

### 4. Policy Compliance
![Policy Compliance](screenshots/04_Policy_Compliance.png)

