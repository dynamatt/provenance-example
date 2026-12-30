# NeuroPulse — worked example repository

This is a hand-authored example repository for
[Provenance](https://github.com/dynamatt/provenance), a git-native
design-control tool: a fictional implantable closed-loop neurostimulator,
written to pressure-test the schema, rule and query syntax against
real-shaped content. It is also Provenance's test fixture: its CI pins a
commit of this repository and exports it on every change.

`provenance export website` works against this repo: every entity gets a
page, Documents are rendered from their live query blocks and wikilinks,
calculated fields are evaluated, figures, tables and equations are
numbered, citations are listed and numbered, and every page carries the
commit and content hash it came from. The project templates in
`templates/` shape the result (see its README). `provenance validate`,
from release `v0.2.0-alpha` on, runs the built-in checks and every rule in
`rules/`; it reports four warnings: REQ-0003 has no verification protocol,
EVD-0002 is stale, its protocol having changed after it was run, and both
executions came before their protocols were approved (see *Rules*).
`provenance verify content` prints the content hash, and `provenance sign
verify` checks every signature (see *Signatures*). Everything in `schema/`,
`rules/`, and the entity data files is written exactly as a real project
would author it, and is intended to be literally correct against the design
in [provenance-ddf](https://github.com/dynamatt/provenance-ddf). If you find
a place where it *isn't* — a syntax the design doesn't actually support, a
rule instance that doesn't parse per its own spec — that's a real gap the
design missed, not a mistake to quietly fix.

To see it, with a `provenance` binary on your `PATH`:

```bash
provenance export website            # the whole DHF, into _site/
provenance export website --scope DOC-0001 --out _doc
                                     # one document and what it shows
provenance verify content            # the content hash on every page
```

Every pull request and every push to `main` is exported by the *Website*
workflow (`.github/workflows/website.yml`): download the run's `website`
artifact, unzip it and open `index.html`. It builds Provenance from source,
from the first of the pull request's head branch, its base branch and
`main` that exists in the Provenance repository, so a branch here that
needs an unreleased feature is built with the Provenance branch of the
same name.

The *Validate* workflow (`.github/workflows/validate.yml`) is the merge
gate, a required check on `main`. It downloads the released binary it
pins, checks its SHA-256, and runs `provenance validate` once, writing the
text report to the job's log, a SARIF report to code scanning, which shows
each violation at its line, and the `pr-summary.md` report to the run's
summary page. It fails when any violation is an error.

## Folder structure

Matches the repository layout of provenance-ddf DES-0005:

```
.component              component metadata (code: NEURO)
plugins.lock             active plugins — empty; no third-party plugins used here
schema/                  entity type, enum and record declarations
  enums/                 named enum types (DES-0010)
  records/               records: named row shapes lists use with `of:`
rules/                   rules — one query per file, named by its ID
                         (DES-0016)
templates/               website templates: type pages, named templates, citations,
                         layout, index, stylesheet
scopes/                  standalone query files for `export --scope`
assets/                  images the entities' Markdown shows
.signatures/             the signature ledger, one file per signing (DES-0040)
USR/ REQ/ DES/ SEV/ OCC/
RSK/ VER/ VAL/ ECO/ DOC/
REF/ CMP/ BLD/ EQP/ PER/ entity data, one file per entity (DES-0006), each named
                         by its identity, twelve hex digits (DES-0059)
data/                    entities read from CSV files, one per row (DES-0053):
                         two dumps of other systems and a table kept by hand
tools/signing/           makes this example's signatures, with published keys
```

`VerificationProtocol` and `VerificationEvidence` both live under `VER/` by
folder convention, but use different ID prefixes (`VER-` / `EVD-`) — folder
placement is a convention, not the source of an entity's type or ID
(provenance-ddf DES-0006). A file's name is its entity's identity, which
stays the same when the ID is renamed: `provenance new Requirement` writes
the next requirement's file, and `provenance fmt` names any other file so
(provenance-ddf DES-0059).

`Validation` is reduced to evidence only (User Need ↔ Validation Evidence,
no Validation Protocol): it follows the identical
pattern as Verification, so a protocol wouldn't exercise anything new. The
evidence is kept because it shares the `Equipment` record with
Verification Evidence.

## The story this repo tells

A closed-loop stimulator adjusts pulse amplitude based on a sensed neural
response ([[REQ-0001]] → [[DES-0001]]), with a hardware safety ceiling
independent of firmware for the single-fault case ([[REQ-0002]] →
[[REQ-0003]]). A hazard analysis ([[RSK-0001]]) tracks two failure modes
against that hazard. Both requirements are verified by bench protocols
([[VER-0001]], [[VER-0002]]) with recorded execution evidence
([[EVD-0001]], [[EVD-0002]]), and the first user need is validated in a
simulated-use study ([[VAL-0001]]). An ECO ([[ECO-0001]]) records the change that
added a fault-injection step to one protocol. A Document ([[DOC-0001]])
composes several of these into a rendered specification using live query
blocks. A verification protocol ([[DOC-0004]]) and its report
([[DOC-0005]]) gather the bench protocols and their evidence into the two
documents a design review signs. Each protocol names its device under test,
the pulse generator ([[CMP-0001]]), and the equipment it needs
([[EQP-0001]]–[[EQP-0003]]); each execution names the build it ran on
([[BLD-0001]], [[BLD-0002]]). Both protocols and [[REQ-0001]] are approved by
electronic signature.

Some records are kept by other systems. The complaint-handling system's
dump (`data/complaints.csv`) holds the complaints behind each failure mode's
occurrence rating, which [[RSK-0001]] links to and counts. The issue
tracker's export (`data/anomalies.csv`) holds the known anomalies, each
linking to the requirements it affects. The standards register
(`data/standards.csv`) is a table the team keeps by hand, which
[[DES-0001]] links to.

(Wikilink-style references above are for this README's readability — they
aren't live in a plain Markdown file the way they would be inside an actual
entity's body.)

## What each file demonstrates

| File | Demonstrates |
|---|---|
| `schema/enums/*.yaml` | Named enum types (provenance-ddf DES-0010) |
| `schema/SeverityLevel.yaml`, `OccurrenceLevel.yaml` | Enum-vs-linked-entity guidance — these need a numeric `score`, so they're entities, not enums. Their IDs are names (`ids: manual`, provenance-ddf DES-0007), `critical` or `improbable`, renamed from `SEV-0003` and `OCC-0001` with `provenance rename`. SeverityLevel says `pages: false` (provenance-ddf DES-0054): its levels are shown together, as a table, on the SeverityLevel page, and every link to one points there |
| `schema/Requirement.yaml` | `link` with `reverse_name` (asymmetric naming, provenance-ddf DES-0011); self-referential link (`parent_requirement`); list of an enum (`verification_methods`, `of: VerificationMethod`) |
| `schema/Design.yaml` | List of a built-in type (`standards`, `of: string`) |
| `schema/Risk.yaml` | `list` field with its row fields declared inline, a nested `calculated` sub-field, plus an entity-level `calculated` field aggregating across it (provenance-ddf DES-0012); a row's link to complaints read from a CSV file, counted by `COUNT`; `friendly_name` labels on its fields and `reverse_friendly_name` on its links' other ends (provenance-ddf DES-0010) |
| `schema/Complaint.yaml`, `data/complaints.csv` | A type read from a dump of another system (provenance-ddf DES-0053): `source:`, a `column:` for a header that isn't the field's name, IDs the system gave, a quoted comma and empty cells; each dump dated by the commit that brought it in |
| `schema/Anomaly.yaml`, `data/anomalies.csv`, `templates/_Anomaly.tmpl` | Rows that link out: a `link` column holding several IDs separated by `;`, one left empty; a `text` cell with a wikilink; `pages: false`, so the rows are shown together on the Anomaly page, which `_Anomaly.tmpl` lays out, and every link points there |
| `schema/Standard.yaml`, `data/standards.csv` | A table kept by hand, read the same way; `Design.complies_with` links to its rows |
| `schema/Evidence.yaml` | An abstract type (provenance-ddf DES-0010): the fields every kind of evidence records, declared once. `VerificationEvidence` and `ValidationEvidence` extend it; it has no entities or `id_prefix`, and `from: Evidence` (in `rules/equipment-calibration-current.yaml` and DOC-0003) stands for both |
| `schema/VerificationSummaryReport.yaml`, `DOC-0006`, `DOC-0007`, `templates/VerificationSummaryReport.tmpl`, `templates/requirements-of-component.tmpl` | A document type written once and reused: it extends Document, numbers in its `DOC-` series, and its template holds only `{{define}}`s laid over `Document.tmpl`. Its `scope` is a query field (provenance-ddf DES-0010) selecting components: DOC-0006 the top of the component tree, DOC-0007 the component its `build` is of, the query reading the report's build with `^^build` from inside a sub-query on the component's `builds`. Each component in scope gets a section through the named template `requirements-of-component`: the requirements allocated to it, each with its protocols, executions and results, and the builds tested (`collect`); then a subsection per subcomponent, the same template again. The nesting is embedding (a query block the template writes and `markdown` runs), so headings nest and are numbered with no grouping built into Provenance. DOC-0005 cites DOC-0006, and `Document.tmpl` lists it with the internal references through `isa . "Document"` |
| `schema/VerificationEvidence.yaml` | Extends `Evidence`; `list` field for a frozen point-in-time record (equipment calibration), its rows a named record (`of: Equipment`) | (inherited)
| `schema/VerificationProtocol.yaml`, `VER/VER-*.md` | A procedure as a `list` of steps, each with a description and acceptance criteria. Steps store no number; the template lays them out as a table and numbers them by position |
| `VER/EVD-*.md` | `step_results`: a result and pass/fail for each step of the tested protocol, row *n* for step *n*. `templates/VerificationEvidence.tmpl` shows each beside its step, read through the `tests` link |
| `schema/Component.yaml`, `CMP/` | A part of the product that can be under test, in a tree: `parent`, reverse `subcomponents` (the system CMP-0003; the pulse generator CMP-0001 with its ASIC CMP-0002 and firmware CMP-0005; the leads CMP-0004, with no requirement yet). Each requirement is allocated to one (`Requirement.component`, reverse `requirements`). Not a Provenance component (the repository in `.component`); the name is the device team's |
| `schema/BuildStandard.yaml`, `BLD/` | One identified build of a Component, with its `version` (hardware revision, firmware) and `build_date`: what evidence was actually executed on (`VerificationEvidence.build_tested`) |
| `schema/TestEquipment.yaml`, `EQP/` | Equipment by model, linked from the protocols that need it, so documents list each piece once across all protocols. The units used are a frozen record on the evidence (`Equipment`), each linking back to its TestEquipment |
| `schema/records/Equipment.yaml` | A record: a row shape declared once and used by two lists (`VerificationEvidence` and `ValidationEvidence`). Each row is a unit actually used and links to the TestEquipment it is a unit of; a link in a row has a reverse facet like any other (`used_in`), so DOC-0005 lists each piece of equipment with its units |
| `schema/ValidationEvidence.yaml` | Extends `Evidence`, so it has the same `equipment_used` list of the `Equipment` record |
| `schema/ChangeRequest.yaml` | A deliberate enum-vs-rule-checked-string tradeoff, explained inline |
| `RSK-0001` | `failure_modes` list populated; `row_rating`/`overall_risk_rating` are calculated, never hand-set |
| `DOC-0001` | Query block (`from`/`where`/`order_by`), all four wikilink forms (`[[ID]]`, `[[ID#field]]`, `![[ID]]`) |
| `scopes/approved-requirements.yaml` | A standalone `--scope` query file (`from`/`where`) for `export` |
| `assets/control-loop.svg`, `assets/ecap-response.png`, `assets/bench-setup.jpg` | Images in each supported format, captioned where they are used: two figures and a table in DOC-0001, a photo in EVD-0001; DES-0001 captions an equation |
| `assets/evd-*.svg` | Oscilloscope screenshots attached as evidence inside a step's result: a list row's `text` holds an image and its caption like any body, and the caption numbers in order wherever the evidence is shown (EVD-0001 and EVD-0002, and DOC-0005, which shows both) |
| `schema/Reference.yaml`, `REF/` | External sources as ordinary entities: a standard (ISO 14971), a standard with amendments (IEC 60601-1) and a journal paper, cited with `[[REF-0001]]` in DOC-0001 (once with a clause, `[[REF-0001\|clause 7]]`) and in REQ-0003, which DOC-0001 embeds; `templates/_cite.tmpl` shows them as `[1]`, `[2]`, `[3, clause 7]` |
| `schema/Definition.yaml`, `DEF/` | A glossary (the website Cookbook's *Glossary* recipe): each term is an entity, cited inline in DOC-0001 with `[[DEF-0001]]` (shown as its abbreviation, ECAP), `[[DEF-0002\|closed-loop stimulation]]` and, in a table cell, `[[DEF-0003\\|single fault]]`; `templates/Document.tmpl` lists the cited definitions in a *Definitions* section before the references |
| `DOC-0002` | A query block selecting two types at once (`from: [Risk, Requirement]`), ordered together by their shared `order` field; results listed by ID (`render: id`) and by one field (`render: field:identifier`), which list entities without citing them |
| `DOC-0003` | A design review checklist: one query block per check the rules make, each empty while the design passes. Sub-queries on a list (equipment rows) and a link (the tested protocol), `^` to read the enclosing entity, `value_of`, `missing`, `not_in`, a `count` aggregation over a link and a reverse link, and a sub-query on `from` to find another requirement with the same title |
| `DOC-0004` | A verification protocol: purpose, the requirements in scope (`exists` on a reverse facet, shown through a named template) and out of scope (`missing`), the device under test and test equipment gathered from all the procedures (a sub-query on a reverse facet, each listed once through a named template), and the approved procedures in full with their numbered steps |
| `DOC-0005` | The verification report: purpose, scope, the builds actually tested and the equipment, gathered from all the executions; every execution in date order with each protocol step beside its result, then a query per thing that would fail the report (a result other than `pass`, a step that did not pass, an approved procedure with no evidence, evidence dated before its build, lapsed calibration), each empty while verification is complete. Cites DOC-0004, which lists it as an *Internal* reference |
| `VER-0001`, `DOC-0004`, `DOC-0005` | Section and item references (provenance-ddf DES-0034): tagged headings (`## Records {#records}`) and ordered steps, one nested (`{#zero-probe}`, item 2(b)), every step written `1.` (Markdown counts them, so steps can be added without renumbering), referred to in each mode: `[[#preparation]]` (Section 1), `:number` (clause 6), `:title` (Records) and `:long` (Section 1 Preparation). VER-0001's own references show Section 1 on its page and Section 5.1.1 inside DOC-0004, which embeds it; DOC-0005, which doesn't, shows "of VER-0001". `templates/style.css` hides a requirement's section numbers |
| `schema/Evidence.yaml`, `VER/EVD-*.md` | Justification as a record's own data (provenance-ddf DES-0058): dated `justifications` and `current_as_of`, the later of the execution date and the latest justification. EVD-0001 is justified after its protocol's changes, EVD-0002 isn't |
| `schema/VerificationProtocol.yaml` | Approval by signature (provenance-ddf DES-0040): `status` is calculated from `signatures`, `approved` with one signature in the verification role and one in quality by two people, and `approved_on` is the day of the latest. An edit makes the protocol a draft again |
| `schema/Person.yaml`, `schema/records/SignerKey.yaml`, `PER/` | The signer type (provenance-ddf DES-0039): two people, a cloud AI agent and the git host, each with roles; the last two have roles that approve nothing. `signs:` holds each role to what it signs (`provenance sign roles` lists it) |
| `rules/*.yaml` | Rules written as queries, one per kind of check — see below |
| `.signatures/` | The ledger: signers approved, the configuration approved, the records approved, each with a public authority's timestamp |

## Rules

A rule is a query: `severity`, `message`, and a query block's `from` and
`where`. Every entity, row or link it matches is a violation, and the file
name is the rule's ID (provenance-ddf DES-0016). Each kind of check is
written here at least once:

| Check | File | What it shows |
|---|---|---|
| Reference count | `requirement-verified.yaml`, `protocol-verifies-requirement.yaml` | `aggregation: {type: count}` over a reverse facet and a stored link |
| Required field | `risk-benefit-required.yaml` | `missing` beside a filter |
| Value in set | `eco-change-type-valid.yaml` | `not_in` |
| Comparison across a link | `evidence-after-build.yaml` | A sub-query on a link; `^execution_date` reads the evidence |
| Comparison within an entity | `equipment-calibration-current.yaml` | A sub-query on a list, reported per row; `from: Evidence`, an abstract type, checks both kinds of evidence |
| No cycles | `no-requirement-decomposition-cycles.yaml` | `transitive: true` |
| A query's results | `requirement-reported.yaml` | A count of `0` over the requirement's component and its ancestors (`transitive: true`) that some report's query selects (`reported_in`, the reverse of a query field) |
| Uniqueness | `requirement-title-unique.yaml` | A sub-query on `from: Requirement`: another requirement whose title equals `^title` |
| Query assertion | `no-implements-deprecated-need.yaml`, `superseded-entities-deprecated.yaml` | Any condition |
| Block language | `block-languages.yaml` | The derived `code_blocks` list |
| What changed when | `evidence-current.yaml`, `evidence-after-approval.yaml`, `execution-not-in-future.yaml` | An entity's `changes` from git (provenance-ddf DES-0058): a sub-query over its rows, filtered by `kind` and `fields` and compared by `date` with the record's own dates, `^^current_as_of` two levels out |
| Signature presence | `executed-protocol-approved.yaml`, `removal-signed.yaml`, `signed-commit-in-history.yaml` | A calculated `status` over `signatures`; `from: removed`, the signed entities that are gone; a signature whose commit was rewritten away (provenance-ddf DES-0040) |
| Commits | `commit-signed.yaml`, `commit-author-is-signer.yaml`, `commit-not-squashed.yaml`, `commit-names-model.yaml` | `from: commits` (provenance-ddf DES-0061): a commit with no approved signer, an author who isn't the signer, a squash made by the git host, and `not_matches` for an agent's commit that doesn't name its model |

Unresolved links and links to a disallowed type need no rule: `validate`
checks them itself, with the rest of the built-in checks (provenance-ddf
DES-0048). Frozen-content rules return once releases are facts a query can
read. Whether evidence was executed
against the protocol as it now stands is `evidence-current.yaml`, from the
protocol's history in git; `protocol_commit` stays a record for the reader,
which no rule compares, since a squash merge discards commits.

The history rules read the dates of the commits that changed an entity.
They need the whole history, so a shallow clone stops `validate` with exit 2
(the Validate workflow fetches it all), and they want pull requests merged
with a merge commit or rebased, not squashed: a squash merge dates every
change it holds the day it was merged (provenance-ddf DES-0058).

Some violations are left in on purpose. EVD-0002 is stale: VER-0002 gained
its steps on 2026-10-18, after EVD-0002 was run on 2026-08-11, and nothing
justifies it since, so `evidence-current` reports it. EVD-0001 shows the way
out, a justification dated after the change. And both were run before their
protocols were approved by signature, so `evidence-after-approval` reports
them. REQ-0003 has no protocol (`requirement-verified`). Every other
entity satisfies every rule. A few files note in a comment what value
would need to change to trigger the rule (e.g. `EVD-0002`'s note on
`BLD-0002`'s `build_date`), so the failure mode is documented without leaving the
repo in a permanently non-compliant state.

## Signatures

```text
J. Alvarez signs PER-0001            the founding entry: approves themselves
        └─ PER-0002, 0003, 0004      approves the other signers
              └─ the configuration   schema/, rules/, templates/, .component
                    └─ VER-0001, VER-0002    Priya Natarajan, verification
                          └─ and REQ-0001    J. Alvarez, quality
```

| To | Run |
|---|---|
| Check every signature, offline | `provenance sign verify` |
| Sign what has changed since | `tools/signing/sign.sh`, then commit `.signatures/` |

The two people are invented, and their keys and passphrase are published in
`tools/signing/`, so these signatures show the mechanism and protect nothing.
The timestamps are real: DigiCert's public authority dated each one.

Every commit after the one `.component` names in `signed_history_after` is
signed: a cloud AI agent's with its service's SSH key (PER-0003), a merge made on GitHub with
GitHub's own (PER-0004). Merge pull requests with a merge commit. Squashing
or rebasing one leaves the approvals counting, but `signed-commit-in-history`
and `commit-not-squashed` report it.

## What this exercise found

Building this surfaced four things worth carrying back into the design
documents, all applied already:

1. **A genuine gap, not a nitpick: nothing said which field's content lives
   in the file's Markdown body vs. as a frontmatter string.** Every entity
   here has a `text` field (a Requirement's `statement`, a Design's
   `description`, and so on) that was always intended to be the file's main
   prose — but no schema mechanism said so. Resolved by adding a `body:
   true` attribute a `text` field can set (at most one per schema); a
   schema with none uses the body as unstructured freeform content instead
   (the existing pattern for `Document`, and now also `Risk`, which has
   four `text` fields and no single one that should own the body). Written
   into Detailed Design §5's field type taxonomy (now provenance-ddf
   DES-0010). A self-consistency checker run against this repo caught the
   gap immediately — every entity with a body-backed field was failing
   "missing required field" until the schemas declared it.
2. `VerificationProtocol` and `VerificationEvidence` sharing a folder but
   needing distinct ID prefixes wasn't explicitly stated anywhere before —
   now noted in this README and worth a one-line addition to
   provenance-ddf DES-0006 if it comes up again.
3. Writing `ChangeRequest.change_type` as a plain string checked by a rule,
   instead of a named enum, is the first real example of *not* using the
   enum-guidance default — worth keeping as a documented precedent for when
   a project might prefer looser, rule-checked values over a schema-file
   enum declaration.
4. **Found by the first implementation (export, E1.4): the Requirement ↔
   Verification Protocol link was declared on both sides.**
   `Requirement.verified_by` (reverse `verifies`) and
   `VerificationProtocol.verifies` (reverse `verified_by`) described the same
   relationship twice, and both REQ and VER files stored it — two copies that
   could disagree, contradicting "declared once, on its source side" (now
   provenance-ddf DES-0011). Fixed by keeping only `VerificationProtocol.verifies`: the
   link belongs on the artefact written *later*, pointing at what it depends
   on, so a requirement is never edited when verification is added. A
   requirement's `verified_by` is now the derived reverse facet, which is
   exactly what `rules/requirement-verified.yaml` relies on.
