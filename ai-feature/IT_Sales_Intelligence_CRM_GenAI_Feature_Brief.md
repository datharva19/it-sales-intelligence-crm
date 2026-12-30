# Evidence-grounded Discovery Assistant — Feature Brief

## User problem
IT system-integrator salespeople spend time translating scattered account context and technology signals into relevant customer-discovery questions. The existing CRM concept already separates observed signals from possible technology needs. GenAI should help turn verified context into a better-prepared conversation, not replace qualification judgement.

## Proposed user story
As an IT salesperson reviewing an account, I want a short evidence-linked summary and suggested discovery questions so that I can prepare a relevant customer conversation faster while checking the underlying evidence.

## Scope
- Summarise only the supplied account profile and permitted source-backed signals.
- Draft up to three customer-discovery questions linked to the selected signal(s) and the internal service catalogue.
- Display source title/reference, observed date and signal confidence beside each generated rationale.
- Let the user accept, edit or discard each draft.
- Record the model, prompt version, source IDs and human-review outcome.

## Out of scope
- Declaring that an account has an active buying requirement.
- Finding or verifying named IT managers without a permitted, current source.
- Treating an incumbent partner as fact without evidence.
- Automated margin recommendations, quote generation or customer-facing sending.
- Training or fine-tuning a proprietary model as part of this portfolio project.

## Example input
- Account: Meridian Capital Services (synthetic demo account).
- Observed signal: sample careers-page record mentions cloud-security hiring; medium confidence; the account brief shows the observed date.
- Service catalogue: Cloud Security Assessment; prompts cover cloud footprint, identity controls, workload exposure and security ownership.

## Illustrative output (not a live model response)
**Account context:** A sample careers-page signal suggests cloud-security capability building. This does not establish a current purchase or project.

**Suggested questions:**
1. Which cloud platforms and workloads are currently in scope for your organisation?
2. Is the hiring activity related to a new project, ongoing operations or a team-capability requirement?
3. Who owns cloud-security architecture and assessment decisions, and what is the expected evaluation process?

**Evidence shown:** sample careers-page signal; medium confidence; verify source freshness before using.

## Sample system instruction
> You are an assistant for enterprise IT sales discovery at a system integrator. Use only the supplied account fields, approved source excerpts and internal service-catalogue prompts. For every factual statement, include the supporting source ID and observed date. Distinguish observation from inference. Never say that a company has an active buying requirement unless the source explicitly establishes this and the user has verified it. Do not invent people, job titles, incumbent partners, budgets, timelines, margins or customer commitments. If evidence is insufficient, say so and suggest a neutral validation question. Return a concise summary and no more than three discovery questions. Mark the output as a draft requiring human review.

## Quality and safety measures
- **Source citation coverage:** proportion of factual claims with a traceable source.
- **Unsupported-claim rate:** proportion of generated factual claims not supported by supplied material.
- **User disposition:** accept, edit or discard rate for each draft.
- **Preparation time:** time to prepare a discovery conversation compared with the current workflow.
- **User-rated usefulness** and rate of user-reported misleading suggestions.

## Human control
The output is advisory. A salesperson must review the source, edit the draft if needed and choose whether to use it. No generated text is sent to a customer automatically. If sources are stale, restricted or contradictory, the assistant should abstain or explain the limitation.

## Release recommendation
Treat this as a later, gated enhancement. First validate the core account-qualification journey and source quality. Pilot the assistant on approved sample data only after citations, access permissions and review logging are in place.
