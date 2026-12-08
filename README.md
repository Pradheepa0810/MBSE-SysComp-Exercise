# EPS — draft RFL architecture package

Passenger-vehicle electric power steering, **Requirements → Functional → Logical**.
No Physical layer, selected parts, hardware/software partition, executable control
law, sensor technology or network protocol is included. All requirements are **Draft**.

## Artifact map (review in this order)

1. [Context architecture](artifacts/EPS_Context.slx): one EPS block, six actors,
   twelve directed typed boundary exchanges.
2. [Use-case diagram and scenarios](docs/use_cases.md): equivalent use-case diagram
   with actor associations, triggers, outcomes and requirement references.
3. [Requirements set](artifacts/EPS_Requirements.slreqx): 6 stakeholder, 18 system,
   and 20 derived functional requirements; stable IDs, hierarchy, rationale,
   category, verification method and acceptance procedure.
4. [Functional architecture](artifacts/EPS_Functional.slx): ten functions and
   their typed information/effort/energy contracts.
5. [Logical architecture](artifacts/EPS_Logical.slx): four responsibility groups,
   twelve leaf logical components, and explicit intra-/inter-group connectors.
6. Native link sets:
   [requirement derivation](artifacts/EPS_Requirements~slreqx.slmx),
   [function responsibility](artifacts/EPS_Functional~mdl.slmx), and
   [logical refinement](artifacts/EPS_Logical~mdl.slmx).

The shared [interface dictionary](artifacts/EPS_Interfaces_RFL.sldd) defines
22 reusable scalar-record contracts. All three models reference this same
dictionary, not copies. See [field/encoding semantics](docs/interfaces.md),
[assumptions and architectural decisions](docs/architecture.md), and the
[editable single-source catalog](scripts/eps_catalog.m).

## Regenerate and open in MATLAB

Open this folder as MATLAB's current folder, with **System Composer and
Requirements Toolbox** installed/licensed, then run:

```matlab
report = build_eps;
open_eps;
```

[build_eps.m](build_eps.m) uses `systemcomposer.*` and `slreq.*` APIs. It replaces
only its enumerated generated artifacts. Save any modified EPS models,
requirements, link sets and dictionary first; generation refuses to discard
unsaved edits. Close unrelated requirement/link sets before an in-session rebuild.
Use the source catalog for lasting edits. Names, IDs, topology, field contracts
and allocations are deterministic; MATLAB-generated UUIDs, revisions, timestamps
and binary serialization need not be byte-identical between builds.

**Release qualification:** requested target is R2026a. The connected installation
is **R2024b Update 9**; generation, regeneration, reload and structural verification
were exercised there. The APIs used predate R2026a, but an R2026a run remains a
release-acceptance task. No release-specific R2026a execution is claimed.

## Inspect and verify traceability

[open_eps.m](open_eps.m) opens the context, Requirements Editor, and a native
Requirements → Functional trace matrix. In Traceability Matrix, expand hierarchy
to the requirement and component levels. `Implement` links are stored from
**function → requirement** (native responsibility/implementation semantics);
`Derive` links go child requirement → parent. For Functional → Logical, set
left artifact to the functional model and top artifact to the logical model and
display `Refine` links, stored **logical component → function**. Reverse the axes
if the selected incoming/outgoing filter hides cells. Group components are linked
as well as leaves. These links denote architectural responsibility, not completed
implementation or verification. System Composer allocation sets are not required;
the authoritative allocation evidence is in the requested native `slreq` link sets.

```matlab
report = verify_eps;
opts = slreq.getTraceabilityMatrixOptions;
opts.leftArtifacts = {fullfile(pwd,'artifacts','EPS_Functional.slx')};
opts.topArtifacts = {fullfile(pwd,'artifacts','EPS_Logical.slx')};
slreq.generateTraceabilityMatrix(opts);
```

[verify_eps.m](verify_eps.m) reads the real models, dictionary, requirement objects
and native links, checks resolved endpoints, exact expected allocations, connected
typed ports, field units and boundary parity, and regenerates these review exports:

- [Requirements × Functions](artifacts/matrix_requirements_functions.csv)
- [Functions × Logical elements](artifacts/matrix_functions_logical.csv)
- [Requirements × Logical elements, transitive](artifacts/matrix_requirements_logical.csv)
- [Complete RFL paths](artifacts/trace_chains.csv)
- [Readable requirements catalog](artifacts/requirements_catalog.csv)
- [Structural verification report](artifacts/verification_report.json)

Validated baseline: **44 requirements, 10 functions, 16 logical elements (4 groups
+ 12 leaves), 22 interfaces, 191 resolved native links, 289 RFL paths; zero orphan
requirements, unallocated functions or unjustified logical elements.** The
transitive requirements/logical matrix is a computed view, not redundant direct
links. The trace matrix may show responsibility coverage; **no Verify links,
behavioral test pass claims, ISO 26262 compliance or ASIL assignment are made**.