# GLOSSARY.md Format

## Structure

```md
# {Context Name}

{One or two sentences: what this context is and why it exists.}

## Language

**Order**:
{One or two sentence definition.}
_Avoid_: Purchase, transaction

**Invoice**:
A request for payment sent to a customer after delivery.
_Avoid_: Bill, payment request
```

## Rules

- Be opinionated. Pick one word per concept. List the rest under `_Avoid_`.
- Keep definitions to one or two sentences. Define what the term is, not what it does.
- Include only terms specific to this context. Exclude general programming concepts.
- Test each candidate: is it unique to this context, or a general concept? Add only the former.
- Group terms under subheadings when clusters emerge. Use a flat list otherwise.

## Single vs Multi-Context Repos

Single context: one `docs/GLOSSARY.md`.

Multiple contexts: a `docs/GLOSSARY-MAP.md` lists each context, where it lives, and how contexts relate.

```md
# Glossary Map

## Contexts

- [Ordering](../src/ordering/GLOSSARY.md): receives and tracks customer orders
- [Billing](../src/billing/GLOSSARY.md): generates invoices and processes payments

## Relationships

- **Ordering → Billing**: Ordering emits `OrderPlaced`; Billing consumes it to generate invoices
- **Ordering ↔ Billing**: shared `CustomerId` and `Money` types
```

Layout with a map:

```
/
├── docs/
│   ├── GLOSSARY-MAP.md
│   └── adr/                  # system-wide decisions
└── src/
    ├── ordering/
    │   ├── GLOSSARY.md
    │   └── docs/adr/         # context-specific decisions
    └── billing/
        ├── GLOSSARY.md
        └── docs/adr/
```
