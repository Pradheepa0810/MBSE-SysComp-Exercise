# EPS — draft RFL architecture package

Passenger-vehicle electric power steering, **Requirements → Functional → Logical**.
No Physical layer, selected parts, hardware/software partition, executable control
law, sensor technology or network protocol is included. All requirements are **Draft**.

## System Composer workshop packages

The workshop materials are maintained separately from this generated RFL package:

- [Student exercises](student_workshop.md)
- [Completed exercise references](completed_reference.md)
- Workshop recording outline is maintained locally and is not included in Git.

Both workshop packages now use six exercises: Requirements, Context, Functional
Architecture, Stereotypes, Variants, and Allocation. The former Use Case exercise
was removed from the sequence; the separate RFL package's use-case documentation
below remains part of that architecture deliverable.

## Artifact map (review in this order)

1. [Context architecture](../artifacts/EPS_Context.slx): one EPS block, six actors,
   twelve directed typed boundary exchanges.
2. [Use-case diagram and scenarios](use_cases.md): equivalent use-case diagram
   with actor associations, triggers, outcomes and requirement references.
3. [Requirements set](../artifacts/EPS_Requirements.slreqx): 6 stakeholder, 18 system,
   and 20 derived functional requirements; stable IDs, hierarchy, rationale,
   category, verification method and acceptance procedure.
4. [Functional architecture](../artifacts/EPS_Functional.slx): ten functions and
   their typed information/effort/energy contracts.
5. [Logical architecture](../artifacts/EPS_Logical.slx): four responsibility groups,
   twelve leaf logical components, and explicit intra-/inter-group connectors.
6. Native link sets:
   [requirement derivation](../artifacts/EPS_Requirements~slreqx.slmx),
   [function responsibility](../artifacts/EPS_Functional~mdl.slmx), and
   [logical refinement](../artifacts/EPS_Logical~mdl.slmx).

The shared [interface dictionary](../artifacts/EPS_Interfaces_RFL.sldd) defines
22 reusable scalar-record contracts. All three models reference this same
dictionary, not copies. See [field/encoding semantics](interfaces.md) and
[assumptions and architectural decisions](architecture.md). The single-source
catalog is a local-only MATLAB file and is intentionally not tracked in Git.

## Open in MATLAB

Open the prebuilt models and requirements artifacts with **System Composer and
Requirements Toolbox** installed/licensed. MATLAB `.m` authoring scripts are
intentionally excluded from Git, so the committed package is an artifact-only
distribution. Model names, IDs, topology, field contracts and allocations are
deterministic; MATLAB-generated UUIDs, revisions, timestamps and binary
serialization need not be byte-identical between local rebuilds.

**Release qualification:** requested target is R2026a. The connected installation
is **R2024b Update 9**; generation, regeneration and reload were exercised there.
The APIs used predate R2026a, but an R2026a run remains a
release-acceptance task. No release-specific R2026a execution is claimed.

Verification reports, matrices, and MATLAB verification scripts are local-only
and intentionally excluded from Git. The included architectures are not behavioral
test evidence; no safety certification or ASIL assignment is claimed.