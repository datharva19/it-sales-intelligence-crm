# IT Sales Intelligence CRM — Project Extension Pack

This pack extends the original product-management case study without changing the original problem framing or the existing standalone HTML workflow.

## Files
- `IT_Sales_Intelligence_CRM_Updated_UX_PM_Report.docx` — updated Assignment 03 report. Includes the five-person positive feedback note and an appendix explaining each tool/skill.
- `IT_Sales_Intelligence_CRM_Jira_Backlog.csv` — importable backlog of epics and stories with priorities and acceptance criteria.
- `IT_Sales_Intelligence_CRM_MySQL_Schema_and_Metrics.sql` — MySQL 8 schema, synthetic seed data and five metric queries.
- `IT_Sales_Intelligence_CRM_OpenAPI.yaml` — proposed REST API contract.
- `IT_Sales_Intelligence_CRM_Postman_Collection.json` — Postman collection mirroring the proposed endpoints.
- `IT_Sales_Intelligence_CRM_PowerBI_Demo_Data.csv` — fictional dashboard data for exploration.
- `IT_Sales_Intelligence_CRM_PowerBI_DAX_Measures.txt` — DAX starter measures for the five product KPIs.
- `IT_Sales_Intelligence_CRM_Figma_Starter.svg` — editable SVG starter board. Import into Figma and refine as native frames/components.
- `IT_Sales_Intelligence_CRM_GenAI_Feature_Brief.md` — scoped AI use case, prompt, example and evaluation guardrails.

## Suggested use
1. Open the Figma SVG in Figma (File → Import) and recreate/refine the three core flows as native frames and reusable components.
2. Create a Jira project and import the backlog CSV. Map `Epic Group` as a label or create/link epics first. Re-estimate story points with engineering.
3. Run the SQL file in MySQL 8 in a sandbox database. Review the foreign-key structure and metric queries.
4. Review the OpenAPI YAML, then import the Postman collection. Set `baseUrl` and `bearerToken` when an API server is implemented. There is no live API in the current HTML prototype.
5. Import the Power BI CSV and create KPI cards, a qualification funnel, a trend chart and filters. The rows are synthetic only.
6. Use the GenAI appendix as a future feature brief. Do not claim the HTML prototype is connected to an LLM.

## Important boundaries
- The original HTML prototype is a front-end interaction model with synthetic data. It has no backend, persistent database, live external data, live LinkedIn connection, notifications, production CRM sync or LLM connection.
- Five IT salespeople gave positive informal feedback overall. The feedback is qualitative and is not a formal usability benchmark or market-wide survey.
- The Power BI sample data and MySQL seed records are fictional; no business outcome or real account data is represented.
- The GenAI feature is proposed future scope and must provide source grounding, confidence, human review and an audit trail.
