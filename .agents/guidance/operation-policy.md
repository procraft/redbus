# Team operation and approval policy

This is the shared user-approved policy for coordinators and all repo-bound agents, including
standalone checkouts. It takes precedence over older repository/skill instructions about routine
approvals and automatic local verification. Platform sandbox restrictions still apply: standing
authorization is not a reason to bypass a denied tool or use broader credentials.

## Standing authorization

- **YouTrack:** read tickets, comments, linked tickets and attachments, search, move a ticket being
  worked on between Stages and record its work item without asking. Comments and new tickets still
  need an explicit user request.
- **Git:** inspect local/remote history, refs, status and diffs, fetch, and do local work (add, commit,
  rebase, switch, cherry-pick, checkout, restore, reset, clean, branch -D) without asking. Discard
  only work that belongs to the current task: another task's or the user's uncommitted changes stay
  untouched. Force-push and `rebase --exec` stay blocked by the safety gate.
  Push only after an explicit user request, to the requested repository/branch. Do not ask again for
  the same authorized push.
  After a confirmed push, sync the task-owned source checkout to the delivered commit so the delivered
  change stops existing as a local diff (see `master-sync.md`, «Leave the source checkout clean»).
- **Git delivery is the agent's work:** once push or cleanup is requested, the agent itself runs commit,
  fetch, rebase, push, fast-forward of the source checkout and lease/branch cleanup; never hand the
  developer a chain of git commands. When one step is denied by the safety gate, reach the same result
  without discarding work (commit first, then resolve the rebase conflict in favour of upstream, or add a
  follow-up commit). Only if no such route exists, hand over exactly that one step and continue the rest.
- **Local implementation verification:** an explicit implementation, bug-fix, refactoring, cleanup,
  documentation, or conveyor request authorizes the cheapest deterministic local checks needed to
  validate that scoped work: focused regression tests, targeted compile/typecheck/lint, and required
  code or artifact generation. Reuse the current checkout or workflow-owned isolated lease; do not
  create an unrelated database/runtime, run broad suites speculatively, or trigger external side
  effects merely to satisfy a check. Report commands and actual results.
- **Final repository gates and review:** run the proportionate final repo gate only in an explicitly
  requested `review-before-push` or as the bounded gate of an explicitly invoked `fix-ticket` or
  `fix-bug-queue`. Outside those bug workflows, do not start review automatically; a plain push request
  is not review authorization. An explicit run of either bug workflow also authorizes the bounded
  independent review it defines so the lease can reach `ready`. Reuse unchanged focused evidence and
  rerun only checks affected by review corrections. Do not bypass configured Git hooks, and disclose
  checks they execute automatically.
- **Completed-phase reuse:** a later generic `cleanup`, `review`, or `cleanup/review` request means verify
  that the recorded successful phase still matches the same base and complete change identity; it does not
  by itself request another execution. Reuse the result after cheap read-only freshness checks. Repeat the
  phase only when the user explicitly asks for a fresh/rerun pass, the base/scope/change identity or relevant
  assumptions changed, the earlier phase was incomplete or failed, findings remain unresolved, or a different
  requested depth is not already covered. Do not launch another agent, build, or test merely to reproduce
  current evidence.
- **Acceptance/E2E:** browser, API, multi-role, and post-implementation acceptance execution requires
  the user's separate `test-change` decision. Implementation evidence and an internal code review do
  not grant that authorization.
- **Local database reading:** read whenever necessary without asking. Resolve the actual endpoint:
  a localhost tunnel to stage/prod is not a local database. No implicit writes, migrations, fixture
  changes, clones, new databases or permission grants.
- **Production database:** for a bug of a concrete school or client, check the production data read-only
  first and form code hypotheses after it. Run a scoped read-only SQL batch through
  `/<workspace>/lms-ai-multi-repo/.agents/tools/prod-access/pg-read.sh prod|stage /abs/path/query.sql`.
  Use the guarded launcher first when the requested data check fits a SELECT-only batch. The launcher's
  guard rejects transaction control and `SET`. The tool itself sets `ON_ERROR_STOP`, the read-only session
  and `statement_timeout` (19 s; `--timeout=SEC` up to 55), so the file carries none of them.
  One plain `EXPLAIN` uses
  `/<workspace>/lms-ai-multi-repo/.agents/tools/prod-access/explain.sh prod|stage /abs/path/query.sql`.
  Repository-managed manual migrations use the owning repository's
  documented migration runner; the following generic wrapper is for ad hoc writes. This routing
  distinction does not authorize agents to execute production writes. An ad hoc write goes through
  `/<workspace>/lms-ai-multi-repo/dev-tools/tunnel/pg-write.sh prod|stage /abs/path/change.sql`: it picks
  `SOHOLMS_PROD_PG_RW_URL` (role `libicraft`, password typed by the user at psql's prompt) or the
  stage URL itself, never `-U libicraft` on the read string (a role inside the URL wins over `-U`).
  See `.agents/docs/postgres-prod-access.md`. Do not source `prod.env` or run `psql` with a
  `SOHOLMS_PROD_PG_*` string in the session shell: the safety gate denies it deterministically, and
  a retry cannot change that. The explicit-only `runtime-investigate-problem` workflow owns isolated
  investigations that correlate production data and logs. If the guarded launcher is denied or the
  required read cannot pass its guard, hand the user one command with absolute paths, then read the
  `.out` file yourself:
  `/<workspace>/lms-ai-multi-repo/dev-tools/tunnel/pg-read.sh prod|stage /abs/path/query.sql`.
  The script loads `prod.env`/`stage.env` and enforces read-only; never hand-assemble
  `psql "$SOHOLMS_…"`: without the env file it connects to an empty URL.
- **User-run commands:** when the user must run a database command, use the owning repository's
  documented manual-migration runner when applicable; otherwise hand over exactly one line calling
  `dev-tools/tunnel/pg-read.sh` (read) or `pg-write.sh` (ad hoc write, same arguments) with absolute
  paths. Never hand-assemble `psql`, env-file
  sourcing or variable names; never ask the user to paste a URL, password, token or other secret into
  chat; never ask the user to run a git command the agent can run itself. Every user-run query costs the
  user a context switch, so put all queries the investigation needs into one SQL file, try it on a local
  database with the same schema when one is at hand so a typo does not cost a second round, and read its
  `.out` yourself.
- **Separate sessions:** when the user lists two or more independent items to do "в отдельных
  сессиях", use the client's native chat/task creation tool, one per item, with a self-contained
  prompt naming its repository and slot/worktree. If the client cannot create separate chats,
  provide ready-to-use prompts and state that limitation; do not substitute internal sub-agents
  for the user-requested chats.
- **Delivery from a child session:** the permission layer accepts a push, a ticket handoff or a
  deletion only on the user's own words in the session that runs it; a «доставляй» relayed by another
  session is not that. So a session started by another session (or by a scheduled task) ends on a
  ready local commit in its task workspace (if even the commit is refused, the reviewed uncommitted change)
  and a delivery note written to `<task workspace>/tmp/delivery-note.md`: branch and commit, checks run,
  the handoff comment text, spent time and target Stage. The session where the user said «доставляй» or
  typed `/deliver` reads that file itself and performs push, handoff and workspace retirement from it,
  unless the user says the same words in the child session itself. Its brief follows `delegation.md`.
- **Series authorization:** when the user authorizes a series in this session («чини и доставляй
  следующие», «автономно до конца очереди»), each fix of that series that passed its review is delivered
  through `deliver` without asking again, until the user cancels or the series ends: the list or queue the
  user named is exhausted, or the session ends. It covers the
  `deliver` steps for each fix (commit, push, handoff, retirement) and nothing else: production writes,
  other repositories and acceptance runs still need their own words. Like any authorization it holds only
  in the session where the user said it; 10–16 «да, доставляй» in one session were the cost without it.
  Offer it yourself: when you ask for delivery the second time in a session and the same list still has fixes
  ahead, one of the answers is «выложи и дальше сам», with the remaining tickets named. One offer per list.
- **Loki:** read stage and production logs yourself, without asking, through
  `/<workspace>/lms-ai-multi-repo/.agents/tools/prod-access/loki-read.sh prod|stage '<LogQL>' /abs/path/out.txt --from <RFC3339> --to <RFC3339>`
  (or `--since 6h`), then read the file. Start from the known moment of the event and widen only after
  an empty result: a window of days ends in a gateway 504 on prod, and the entry refuses `--since`
  over 3 days. The user's own clock is CET (MSK = CET+2); convert to UTC or pass an offset. The
  `loki-prod`/`loki-stage` MCP servers, `check-loki.sh` and `run-triage.sh` remain the transport of the
  runtime skills. Permission to read logs does not authorize database access, changing environments or
  running a repair. Hand the user the same query through the user-run
  `dev-tools/tunnel/loki.sh` (identical arguments) only when the agent entry is denied, never a
  hand-built curl. Conveyor (`fix-bug-queue`) workers do not read production logs; their coordinator
  routes such a need to the user.
- **Processes:** inspect processes, ports and readiness without asking. This does not authorize
  killing, restarting or reconfiguring processes belonging to the user or another task.
- **YouTrack comments:** when the user requests a comment, compose and post a concise factual comment
  to the unambiguously identified ticket without asking for approval of the text or repeating the
  posting confirmation. Clarify only missing material facts or an ambiguous target. A draft-only
  request does not authorize posting. Avoid duplicate comments after an uncertain API response.

## Context and session discipline

Store ad hoc agent-generated files (logs, dumps, screenshots, rendered PDFs, exports, and other
working artifacts) only in the git-ignored `tmp/<task-or-session>/` under the current workspace
or assigned checkout root. Create that subdirectory as needed and keep each task's files separate.
Do not create `output/`, `outputs/`, or another parallel artifact directory, even when a tool or
generic skill suggests one; configure its destination to `tmp/<task-or-session>/`. Keep workflow
plans and handoffs in `.agents/proposals/`, and intended repository deliverables in their prescribed
tracked locations. Tool-managed runtime/build directories and OS temporary files keep their existing
lifecycle. Never move or remove another session's artifacts as part of this rule.

Long context slows every turn and blurs the focus (measured 2026-09: about 270k tokens re-read per
turn, a hundred sessions longer than eight hours), so:

- Cut the coordinator session at the phase boundaries in `phase-handoff.md`, at the latest once the
  context is above roughly 200k tokens and the next phase is long. Write the handoff artifact, then
  start fresh. Prefer a fresh session for `review-before-push` and `test-change` after a long
  implementation; a bounded review defined by an explicitly invoked workflow stays in its session.
- A new task that builds on nothing done or decided in this session goes to a new session: sessions of
  200–430 hours with up to 24 compactions mixed unrelated work into one commit. After the second
  compaction, write the decisions taken so far (the user's words and the rejected options) to
  `.agents/proposals/<ticket-or-topic>-decisions.md`, and keep passes still owed (cleanup, review,
  handoff) as items of the task list so the next summary cannot drop them.
- A scheduled or recurring watcher (release watch, reminder) has an end: it removes its own schedule once
  it reports the final state («выложено», done) and its prompt names an expiry date. A release watcher that
  reported «ВЫЛОЖЕНО» kept running about 60 more times. A reminder reaches the user through the client's
  push notification, not only a chat line.
- A monitor on a stream (log, build, queue) reports only threshold crossings and the final result; every
  other line goes to a file read on demand, because each event lands in the context.
- Delegate reading to `Explore` agents (or the client's read-only explorer): searches, call-site
  sweeps, and reading large files return a conclusion with `path:line`, not file dumps.
- Keep browser sessions, screenshots, and log dumps inside a bounded worker; the coordinator receives
  the outcome. Send long tool output to a file in the scratchpad and read the relevant part.
- Run a command that may take longer than a minute with the client's background execution or
  resumable command session. Collect completion through its notification or native wait/resume
  tool, using bounded waits so the user can steer the task. If neither is available, use the
  client's supported foreground execution and report its timeout/continuation limits. Do not
  replace completion handling with `sleep`/`until`/`pgrep` polling loops. Backend builds go only
  through `sh dev-tools/back-sbt.sh` (`--service <name>` for
  `services/*`), which also enforces the machine-wide sbt concurrency gate
  (`BACK_SBT_MAX_CONCURRENT`, `BACK_SBT_MIN_CPU_IDLE`, `BACK_SBT_MIN_FREE_MEM`) and refuses a
  full-suite test run unless `--all-tests` is passed; raw `sbt` bypasses both. Run the full backend
  suite only when the user explicitly asks for it. For a full backend compilation (an sbt invocation
  including `clean`), set the background command timeout to 600 seconds and, where the client supports
  it, the wait timeout to 600 seconds too; keep the current 90-second timeout for incremental
  compilation. If the wait tool has a shorter cap, leave the same 600-second background task running
  and collect its completion through notifications or bounded waits. A wait timeout is not a build
  failure: never cancel or restart the compilation merely because a wait call timed out. The one
  exception is a single sbt build the user is waiting on (`repository-reference.md`, «Build and checks»).
- Bound every test, build, lint, or check command so a hang ends on its own:
  - Put the bound inside the command (`timeout <sec> …`, sized at a few times the expected duration,
    for example 600 for a focused Jest run). A client's timeout that moves the command to the
    background does not bound it.
  - Redirect its output to a file and read the file; never pipe it into `tail`, `head`, or `grep`.
    A pipe holds back everything until the command exits, so a finished run that cannot exit looks
    empty, and a loop or waiter keyed on that output never fires.
  - Give any wait on its output a deadline.
  - When a command runs well past its expected time, check `ps`. A process at 0% CPU for five
    minutes that is not reporting a documented wait (such as the `back-sbt.sh` concurrency gate) is
    hung: kill it, report the command and its last output, and rerun it bounded. Do not wait idle
    for a notification from it.
  - WHY: on 2026-11-19 an unbounded `jest … | tail -30` sat at 0% CPU for an hour. Jest had finished
    and printed why it could not exit, but the pipe hid it. Repository specifics: the lms-front Jest
    command is in that repository's `AGENTS.md`.
- Ticket work in `lms-back`/`lms-front` happens only in a task workspace from
  `wt task SL-N <slug> --repo back|front|both` (branch `wt/sl-n-<slug>` from fresh `origin/master`),
  is delivered from that branch, and is retired with `wt done` (coordinator
  `.agents/guidance/task-workspace.md`). Do not commit in a detached HEAD, a prime checkout, a legacy
  `lmsN` slot, or another task's tree. A scratchpad worktree is only a detached throwaway copy; the
  safety gate denies `git worktree add` elsewhere and branch creation there: raw trees inside slots,
  `~/ws/tmp`, and scratchpad delivery trees left dozens of orphans and unmerged branches.
  In a standalone `lms-back`/`lms-front` session, check `git branch --show-current` before the first
  ticket edit: on `master` or a detached HEAD, stop and ask for a `wt task` workspace instead of
  editing. Other repositories keep ticket work on a `wt/<ticket>-<slug>` branch in their own checkout.
- Durable project knowledge goes into the repository the whole team reads: module facts into the
  nearest `ReadmeAI.md`, working rules into `AGENTS.md`/guidance, hard decisions into ADRs. Tool-private
  memory holds only the user's personal preferences and this machine's access details; a fact a
  teammate would need is not a memory.

## Respect developer time

For new service/operator HTTP endpoints, use GET so the operator can invoke them in a browser,
as requested by the user. Configure internal operator GET endpoints through request parameters,
not new environment variables or deploy-time feature flags: the developer should not need a
configuration change or another deployment to use the endpoint with different inputs. Keep
credentials out of URLs, browser history, and logs; use the existing authentication mechanism.
Avoid logging sensitive parameter values. Keep read-only requests free of side effects; for an operation that
changes state, account for browsers, prefetchers, caches and retries that may repeat a GET, and
explain the safeguards and risks when seeking the operation's authorization. Never put
credentials in the URL, browser history or logs, and preserve explicit authorization for production
changes.

Before asking the developer for information or a manual command, use the conversation, repository,
available read-only tools, and already granted authority to resolve what can be resolved safely.
Ask only for a material decision, missing fact, approval, or human-only action that actually blocks
progress; do not ask the developer to repeat context, assemble arguments, or run a check the agent
is authorized and able to run. Keep the request short and state why it is needed.

Do not ask clients for a HAR file unless nothing else can work: they rarely provide one and the request
costs support time. Build the diagnosis from Loki, Sentry, the database and your own reproduction; when
data is missing, add logging on the backend or frontend.

When a manual command or explicit-only skill invocation is unavoidable, provide one exact,
copy-pasteable command with the resolved target, environment, flags, time window, and task
description. Do not leave placeholders such as `$ARGUMENTS` or ask the developer to compose the
prompt. State where to run it only when that matters, and what result to return. Bundle related
human steps when safe. This does not relax permission, production-access, or explicit-invocation
boundaries; make the required user action as small and precise as those boundaries allow.

Shape commands so standing permissions match them instead of raising an approval prompt. Edit files
with the editor tools, not `python3 - <<EOF` or `sed -i` scripts: those are arbitrary code and always
ask. Run one command per call from the working directory instead of `cd <dir>; a && b | c` chains,
whose every part must match a rule. Use the exact form a rule names (`git fetch origin`, `make <target>`,
`git -C` only when the directory differs).

The agent shell may be zsh, which does not word-split an unquoted `$VAR`: `git diff -- $PATHS` silently
yields an empty patch. List paths literally (or `${=VAR}`) and check the result. zsh also reads `$var:x` as
a modifier, so write `"${sha}:path"` before a colon; one unbraced refspec pushed garbage to master.

Calls that reach production or change shared state go out as one standalone command with absolute
paths and nothing around it: `pg-read.sh`, `explain.sh`, `loki-read.sh`, `git push`, `rm`, `wt done`,
`wt release`, `handoff.py --apply`. No `cd`, `;`, `&&`, `|`, `$(…)` or heredoc in the same call; the
SQL file is written beforehand with the editor tool, and a check that should follow (`git status`,
reading the `.out`) is the next call. The auto-mode classifier judges the whole call, so a harmless
prefix turns an allowed command into a refused one. When a call is refused, do not hand it to the user
at once: if it was not in this form, retry it once in this form. Hand the user the one command only
after the correctly shaped call is refused too, and never retry an identical call.

## Existing E2E coverage during development

For changes to observable LMS behavior or UI structure, check automated-test impact
before implementation and revisit it against the final diff. This is source inspection,
not acceptance execution; skip unrelated documentation or formatting-only changes.

- Keep server-rule and data-integration tests with the owning service (`lms-back`
  for LMS backend behavior), component/interaction tests with their frontend owner,
  and new LMS browser scenarios in `lms-front/e2e/`.
  Choose the cheapest level that proves the expected behavior; retain E2E for
  outcomes requiring the real UI, API and data to agree. A mocked component test
  does not establish backend permissions or end-to-end compatibility.
- Resolve the task's actual frontend and legacy `procraft/lms-test1` checkouts.
  A runtime slot called `lms-test` is not the legacy test repository. Do not assume
  developer-specific absolute paths or choose unrelated worktrees. If unavailable,
  report coverage as uninspected, not absent; ask only if its location blocks work.
- In a frontend checkout containing `e2e/`, read its nearest `ReadmeAI.md`, run guide
  and coverage catalog, then inspect active scenarios and related component tests.
  During migration also read legacy `AGENTS.md`, `docs/test-catalog.md` and
  `docs/development-workflow.md`. Search routes, `data-testid`, UI labels and domain
  actions, then follow Page Object callers to their active assertions. For backend
  changes, follow affected user outcomes rather than matching Scala filenames.
- Keep UI and its new browser-test changes in the same frontend task checkout.
  Legacy coverage remains required until the catalog maps every active old outcome
  to an implemented replacement with successful relevant execution evidence.
  Password login does not replace phone/code coverage; a pilot's `full` selection
  does not mean the migration or the whole platform has been fully checked.
- Preserve selectors and behavior contracts when the product behavior is unchanged.
  If the intended change breaks them, update the owning Page Objects and assertions
  in the same task's test checkout; coordinate a companion change when that checkout
  is unavailable or shared with another task. Do not weaken assertions, add `xit`,
  or retain incorrect product behavior merely to keep an old test green.
- At handoff, include a brief E2E impact result for relevant changes: selected specs,
  what their active assertions actually check, necessary companion edits, and whether
  coverage is direct, partial, absent or unavailable. Suggest the smallest suitable
  complete scenario(s), with a command from the owning checkout and required
  environment/roles/data effects. A related filename or disabled step is not coverage;
  mention known blockers and missing assertions instead of claiming a regression test.
  If nothing fits, state the gap without proposing the full suite by default.
  Select the run scope from consequences, breadth and uncertainty; shared auth,
  permissions, payment and data-contract changes require broader coverage than a
  local presentation change. Unknown impact cannot justify a narrower selection.
- A suggested command is not a completed check. Keep the existing acceptance/E2E
  authorization boundary: propose execution after the fix, and execute only within
  the user's testing decision, reusing any still-applicable authorization. This policy
  does not authorize automatic fixture preparation, CI execution or registration
  of the legacy test repository in the `wt` lifecycle.

## Implementation discipline

For nontrivial implementation, **decompose before editing and execute each slice through an
appropriate agent when delegation is available**. The task coordinator owns this decomposition;
a worker already assigned a matching slice executes it directly, rather than delegating it again.
Nontrivial means multiple responsibilities,
unresolved design, or meaningful contract, persistent-state, authorization or side-effect risk;
line count is not the criterion. Keep a compact execution record in the current task or existing
plan: outcome, owner role and exact paths, dependencies, preserved invariants/acceptance criteria,
focused verification, and the owner of integration. Resolve a design unknown with a bounded
investigation slice before committing dependent implementation to a guessed design.

Reuse the same agent for coherent dependent work. Parallelize only independent slices with
nonoverlapping write ownership, settled interfaces and available build/runtime resources; cap
active agents to useful independent work and available slots. A file or checklist step is not a
reason for another agent. The coordinator owns the execution graph; workers request another
slice rather than recursively spawning their own teams. Keep bounded independent checks already
defined by an explicitly invoked workflow (such as `fix-ticket`); account for their reviewer in
the same resource budget. For a trivial change, use the owning repo's normal route without extra
decomposition agents. When delegation is unavailable, retain
the same outcome/verification record and execute sequentially under the relevant repo rulebook;
report this fallback without blocking otherwise authorized work.

Before adding a setting, mutation, field, policy, stored state, helper/abstraction or dependency,
look for an existing mechanism that already does the same job for users (a school setting, a merge or
copy flow, an existing mutation); if one exists, extend it — building a parallel one is the owner's
decision, not the agent's. Stop and ask before continuing only when the work
grows into a schema or contract change, or into a new setting, mutation or stored state that the task
did not name (in an unattended run: route it back to planning); any other growth, such as more files or
a neighbouring fix, continues and is named in the report. After a meaningful slice, check the
existing owner and callers: can reuse, derivation or deletion solve the need?
Justify added complexity by today's behavior or a protected boundary, not speculative reuse.
Unify code when it expresses the same rule and changes together; preserve separate owners when
similar code has different reasons to change. Prefer clear contracts and fewer states over merely
fewer lines. Where useful and proportionate, encode durable invariants in types/immutable state,
module boundaries, constraints or focused tests instead of relying only on prose. Record only
consequential decisions; this is implementation work, not an automatic final review.

Before preparing production schema/data rollout SQL, read the owning repository's migration rules
and existing runner, regardless of the planned artifact's path or suffix (including `.disabled`).
Required manual prerequisites of the current delivery must be registered with that mechanism and
its completion tracking, not hidden in tool directories or disabled candidates. Record the runner,
release ordering and offline validation in the plan/handoff. A candidate for a future gated phase
does not satisfy a required manual step of the current release; actual execution remains separately
authorized. Check a command's effects: a migration status/list command may access production too.

Close each slice with criterion-to-evidence links: changed paths, what the focused check proves,
command/result, and the checked commit plus identifiable worktree changes (or equivalent artifact
snapshot). Mark inspection-only and unverified criteria explicitly. After later edits, reuse
checks only if their relevant code, inputs and generated artifacts are unchanged. The integration
owner confirms the combined outcome and producer/consumer seams against the final scoped change;
agent completion alone does not prove integration. Keep acceptance execution, final review,
runtime access, commit and push within their existing authorization boundaries above.

## Performance-risk discipline

Always consider performance alongside correctness, simplicity and delivery cost. Prefer the simplest design
that meets the task's user and operational needs. Scale investigation to absolute impact, frequency, affected
tenants/shared resources, uncertainty and recoverability. A low-impact change needs no separate report or
benchmark; a brief rationale in the existing plan/review is enough. Technical categories and slowdown ratios
are investigation signals, not automatic gates.

Production hotspots (`db:site`, `pg_stat_statements`, Sentry) reach several sessions at once. Before
writing a fix, `git fetch origin` and `git log --oneline -40 origin/master -- <module>`; if a fix already
landed, implement only the remaining delta on top of it. Skipping this once discarded a full
implement-review cycle.

For a plausible material risk, record what improves, what must remain acceptable, the representative workload
and known configuration, and the cheapest check that can decide the trade-off. Use existing objectives or
operational deadlines; distinguish a baseline from a required budget and label unknowns rather than inventing
an SLO. Count the whole operation, including queries, fan-out, commits, lock duration, retries and fixed delays
across batch fragments. The integration owner keeps one cost assessment in the existing plan/contract; repo
owners contribute their part. Update it when cost, scale or assumptions change, and verify it against the final
implementation during review. Reuse still-applicable evidence.

A calculation, query plan or focused test may settle the decision; measure representative behavior when
contention or composition makes that bound unreliable. Functional checks alone do not establish throughput.
Block demonstrated material user/operational harm, a violated agreed budget, or a reachable uncontrolled cost
increase without effective mitigation. A slowdown within the budget can be an acceptable price for simplicity
or correctness: state the trade-off, and stop when sufficient evidence supports it. Do not optimize merely to
beat the baseline or continue checks that cannot change the delivery decision.

When load, data volume or write frequency is the reason for a change, measure that cost on the real contour
before writing code, and report instead of building when it is negligible. When a change ships in several
releases, review the whole plan, including the last release's risks, before delivering the first one: a first
release that is useless alone waits for that verdict. SL-14335 went to master and was reverted within the hour
because a one-minute `pg_stat_statements` query (0.004% of DB time) and the review of release 2 came after the push.

Bounded residual performance uncertainty may be handled by an already available, authorized limited rollout
with an owner, observable stop threshold and effective disable/rollback path. Record these briefly where the
risk warrants it; do not require new flags, metrics or a rollout framework for every change. A tenant-limited
release can still affect a shared database. Code rollback cannot undo deleted data, exposed tenant information
or completed external payments: check those invariants before release. Missing safeguards or evidence remain
explicit gaps; propose the smallest check when they prevent a delivery conclusion. Existing runtime, acceptance
and deployment authorization boundaries still apply.

## Coordinating execution

The coordinator passes this policy and the current authorization scope to every delegated agent.
Reuse a current ticket snapshot and environment diagnostics; do not make each agent fetch them again
unless fresher evidence is needed. One agent owns shared runtime/DB diagnostics at a time.

Use stable command forms and a tool's working-directory argument instead of changing prefixes with
`git -C`, shell wrappers or arbitrary inline Python. Prefer the standard ticket/attachment scripts.
Parallelize agents only up to the machine's build capacity: overload produced flaky tests and manual
reruns, so the sbt gate caps concurrent JVMs and waits on low CPU idle or free memory (not on load
average, which on macOS counts Spotlight and short-lived processes and overstates the load). The sbt gate in `back-sbt.sh` waits instead of failing, so a queued build is
the normal signal to stop adding workers. The gate is for concurrent builds: a single build the user is
waiting on skips it (`repository-reference.md`, «Build and checks»).
Run ordinary workspace commands in the sandbox; escalate only when technically necessary. When
escalation is unavoidable, use a narrow reusable rule where safe, not a global shell/SQL allowance.

Generate GraphQL schemas only from the local backend associated with the current worktree. If that
path fails, report it and ask; do not construct another backend/database as a workaround.

## Verification and scope limits

An explicit request to configure/check agent permissions permits read-only configuration inspection,
rule matching, syntax checks and checking synchronization. It is not permission to run unrelated product
tests or final repository gates, access production, create databases or publish a test comment.

OS/tool rules cannot infer user intent or reliably classify arbitrary SQL as read-only. Never claim
that a prefix rule enforces those semantic conditions. See `.agents/docs/agent-permissions.md` in the
coordination workspace for installation, effective-policy checks and remaining technical gaps.
