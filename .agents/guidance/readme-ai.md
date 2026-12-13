---
description: "ReadmeAI.md: find the owning module document through the index, read it before work, keep it a current-state context card after durable changes"
alwaysApply: true
---

# ReadmeAI.md — module-local context for AI agents

> **Managed downstream file.** When this file is inside a downstream project, neither humans nor
> agents may edit it there. Local changes will be overwritten by the next synchronization. Edit
> `lms-ai-multi-repo/.agents/guidance/readme-ai.md` and run `make shared-agent-guidance` from the
> coordination workspace instead.

This is the shared procedure for working with `ReadmeAI.md`. In SOHO.LMS repositories it is
synchronized from `lms-ai-multi-repo`; change the canonical file there instead of editing a
downstream copy.

## Before substantive work

Load the authorization guidance for the assigned execution profile first, including in standalone
checkouts. General-purpose workers read `.agents/guidance/operation-policy.md`; a
coordinator-classified bounded worker reads `.agents/guidance/agent-baseline.md` and
`.agents/guidance/bounded-worker.md` instead. These boundaries take precedence over older local
test/linter and approval instructions.

1. **Locate the owners through the index.** `ReadmeAI.index.md` at the repository root is one line
   per document: directory, context card, `Sections:` (its H2 titles) and `Also:` (sibling Markdown).
   Grep it for the task's terms — entity, table, GraphQL field, UI section — and note every owning
   directory. Read the whole index only when scoping work that crosses several modules.
2. **Read the nearest document.** Walk upward from the target file to the nearest `ReadmeAI.md`.
   Read its context card and the sections the task touches, by line range; read the rest only if the
   card says the document is required as a whole. In Claude Code a hook
   (`.agents/scripts/readme-ai-context-hook.py`) announces that document — path, context card and
   section line ranges — the first time a session or subagent reads or edits a file of the module;
   the announcement is the map, not the content, and other clients do this step by hand.
3. **Follow routing links.** The context card and «Карта» links name the child, sibling and ADR
   documents that own related rules; open the ones the task touches.
4. The closest document is the most specific source of context. Parent documents provide broader
   constraints and must not be silently contradicted.

## While working

- Apply documented invariants, boundaries, failure modes, and ownership rules in the implementation.
- When documentation and code disagree, inspect history and surrounding code before choosing a side.
- For read-only review, investigation, or planning tasks, propose documentation changes but do not edit
  documentation unless the user asks for changes.

## After a change

Update the deepest relevant `ReadmeAI.md` when the change alters durable knowledge, including:

- business rules or important edge cases;
- architecture, module boundaries, or ownership;
- data flow, persistence, API contracts, or integration behavior;
- non-obvious operational constraints, security invariants, or failure modes.

Edit the section that owns the concept; replace the superseded rule instead of appending an exception
after it. A change that deletes, moves or renames a file or symbol removes or corrects every `ReadmeAI.md`
line that names it: grep the documents for the old name in the same change. Create a new `ReadmeAI.md` next to the affected code when durable context is missing and the
nearest document would become too broad. Do not manufacture documentation changes for trivial
refactors, formatting, generated output, or facts that are already obvious from the code.

## Document contract

Every `ReadmeAI.md` is a **current-state context card** for one code owner, not a change log.
`make readme-lint` checks the structural part of this contract.

- **H1** names the module. **The first paragraph is the context card**: 2–5 lines before the first
  `##` stating what the module owns, what it explicitly does not own (with a link to the owner), and
  when to read the document. The index shows exactly this paragraph, so write it as a routing rule,
  not as the first interesting fact.
- **«Ловушки» come first.** A document over about 100 lines opens, right after the context card, with
  `## Ловушки` (`## Pitfalls` in an English document): at most 40 lines listing what an agent would get
  wrong from the code alone — a forbidden join or call, a lock or transaction that must wrap an
  operation, a failure that stays silent, a side effect in another module. One or two lines each, with
  the name of the section that explains it. It is not a summary and holds no rule of its own: every
  entry points at a section below. The Claude Code hook shows this section with the context card.
- **Sections are named by concept** («Каноническое членство», «Transaction locks»), never by ticket.
  A ticket id is inline provenance at most: `(SL-12903)`.
- **Content is the current rule**: sources of truth, invariants, non-obvious entry points and flows,
  compatibility, transaction, retry, failure and rollout constraints, and links. State what holds now;
  version control keeps what held before — no «раньше было… теперь…».
- **Write the rule, not a tour of the code.** Each entry is a rule, its reason (what breaks) and the place
  in code (`Class.method`). Leave out what the reader sees by opening the file: lists of props, fields,
  tabs or current consumers, and step-by-step retelling of a function. Keep an incident that explains
  the rule («a bare prefix match listed every series folder»). A reference to a decision names where it
  is recorded (an ADR path, a contract section), never «decision 9».
- **One rule per paragraph.** A block of prose or one list item over 15 lines (or about 1800 characters)
  is a lint warning: it hides several rules, and an agent reading by section skims it. Split it into
  short paragraphs or list items; when a list of pitfalls outgrows a dozen entries, keep the costly
  ones (data, money, access, production) and leave the rest to their sections.
- **Rationale lives in an ADR.** A decision with real rejected alternatives goes to the workspace
  `docs/adr/` and is linked from the section; the section keeps the one-sentence consequence.
  Measurements and benchmark figures are at most one dated sentence, or belong to the ADR.
- **One owner per rule.** The enforcing side (usually the backend) documents the invariant; a client
  document records only its presentation and compatibility consequences and links to the owner.
- **Size.** Agents read a document by section, so the section is the unit that must stay small: an H2
  section over 80 lines is a lint warning — split the concept or cut history and measurements. For the
  whole file 600 lines is the review trigger (lint warning) and 1000 lines the cap (lint error). Reduce
  a long document in this order: delete what the code already says and what is no longer true; move
  reference material (catalogues, report or fixture specifications, protocol tables) to a sibling
  Markdown file linked from the context card; move a part owned by a child directory into its own
  `ReadmeAI.md` with a one-line pointer in the parent. Split only along a real code boundary.
- **References resolve.** A backticked file path, a Markdown link and a backticked code name must exist
  in the repository; `make readme-lint` checks them. A dead path, a dead link or a pointer to a file
  under the git-ignored `.agents/proposals/` is an error; a code name found in no source file is a
  warning, because it may belong to another repository. Name such an external path or symbol once in
  `<!-- readme-lint-ignore: name other/path.sql -->`; do not weaken the reference to dodge the check.
  Findings that predate the check live in the generated `ReadmeAI.lint-baseline`: fix the document and
  run `make readme-lint-baseline`, never add a line to it by hand.
- **Sibling Markdown** in the same directory (`README.md`, protocol notes) is listed by the index under
  `Also:`; link it from the context card when it is required reading.
- Product and domain rules follow the repository's documentation language policy; keep technical
  material concise and searchable.

## Index maintenance

The repository-wide `ReadmeAI.index.md` is generated from the H1, context card, H2 titles and sibling
Markdown of every `ReadmeAI.md`. After creating, deleting, or moving a `ReadmeAI.md`, or changing its
H1, context card or section titles, run `make readme-index`; validate with `make readme-index-check`;
run `make readme-lint` for the document contract. Run `make readme-lint` as well after deleting, moving
or renaming code that a document names.

The optional pre-commit integration may run `make readme-index-hook`: it regenerates and stages only
the derived index when staged ReadmeAI files changed, and fails if ReadmeAI changes are only partially
staged. Pre-push hooks and CI must run the check target only; generating at pre-push time is too late to
change the commits being pushed.
