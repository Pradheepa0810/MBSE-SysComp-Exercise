# EPS architecture decisions and explicit assumptions

**Status:** draft reference architecture, not an approved vehicle specification.
**Requested release:** R2026a; local API/runtime validation: R2024b Update 9.

## 1. Context and boundary

The EPS owns qualification, mode arbitration, assistance intent, envelope
enforcement, abstract steering-effort delivery, safety supervision, status and
diagnostic management. The driver owns steering authority. Vehicle dynamics,
power generation/distribution, bus transport, environmental excitation and the
service tester are outside the boundary. An abstract delivery responsibility is
inside; no motor, gear, inverter, sensor, ECU, harness or processor is selected.

The context model deliberately has exactly **one EPS component**. External
actors are black boxes, not lower-level EPS components. Steering effect and
power/heat contracts are directed **data representations of exchanges** in
System Composer. They are not Simscape conserving ports, energy simulation, or
a Physical architecture. The mechanical manual steering path is external.

## 2. Assumption register

| ID | Explicit draft assumption / vehicle integration obligation |
|---|---|
| A-01 | A passenger vehicle has a continuous mechanical driver-to-road-wheel steering path independent of EPS assistance. This path and its manual effort acceptability require vehicle-level analysis/test; EPS does not implement it in these models. |
| A-02 | The illustrative supply envelope is 9–16 V; ambient operating envelope is -40–105 degC. Adequate power and thermal margin must also exist for Normal mode. Invalid/out-of-envelope supply or ambient is a critical resource condition. |
| A-03 | All torque bounds are **handwheel-equivalent**, not motor/rack torque. Positive torque, angle and angular rate mean left steering. Normal magnitude authority is <=6 N*m; temporary degraded vehicle-context authority is <=2 N*m. Driver torque sign determines requested assist sign; neutral means qualified torque exactly zero in this abstract contract. A production deadband would require approved refinement. |
| A-04 | Illustrative performance: onset <=20 ms (qualification 5 + intent/limiting 5 + delivery onset 10 ms); steady error <=0.5 N*m within 500 ms for constant reachable intent; normal authorized torque slew <=40 N*m/s. Onset is not settling. A full -6 to +6 N*m reversal requires at least 300 ms at that slew and remains consistent with the 500 ms settling target. |
| A-05 | Illustrative critical-fault reaction budget: fault occurrence → detection/inhibit <=20 ms; inhibit → delivered residual <=0.2 N*m <=30 ms; total <=50 ms. Timing assumes sufficient energy/observability to perform the response. Abrupt complete power loss, warning availability after loss and residual passive effects require vehicle integration analysis. No safety integrity level is assigned; HARA, safety goals, independence/common-cause analysis and fault hypotheses remain approval gates. |
| A-06 | Driver demand age >20 ms is critical. Vehicle context age >100 ms or invalid/out-of-range context starts Limited mode (<=2 N*m within 50 ms); persistence >5 s requires Unavailable within 50 ms. Valid restored vehicle context resets this persistence timer. Bus-command age >100 ms, invalidity or absence means disable rather than independent steering authority. Driver intent invalidity overrides temporary vehicle-context degradation. |
| A-07 | Electrical envelope: continuous <=800 W; <=1200 W for <=10 s; never exceed available power. A renewed peak interval requires 60 s continuously <=800 W. This illustrative accounting rule is not motor or power-electronic sizing. |
| A-08 | All producers share an agreed monotonic vehicle timebase in seconds. Each contract carries validity, source timestamp and strictly advancing sequence within an awake session. Future/reversed timestamps and repeated/reversed sequences do not authorize an increase in assist. Sequence reset/wrap requires session renewal. Transport, synchronization accuracy and sampling periods are future integration decisions; sampling/timing must support the stated age and latency bounds. |
| A-09 | Awake status interval and availability indication latency are each <=100 ms. Diagnostic response <=500 ms, including denial/unsupported results. Status transport to an actual visual/audible driver display is external; DriverFeedback carries an abstract warning indication. |
| A-10 | Startup availability decision <=500 ms after wake with stable valid resources. No assistance until checks pass. An enable false value leaves permission false even after checks complete. A critical fault latches Unavailable until a new wake and successful checks. Read diagnostics remain available while awake, including Unavailable. Clearing fault records never clears the safety latch. |
| A-11 | Vehicle speed support is 0–70 m/s; finite out-of-range values are unqualified context. The accepted profiles are normal/reduced, not calibrated assist maps. This package deliberately defines no detailed speed-to-torque function, tuning gains or feedback law. |
| A-12 | Driver demand plausibility, supported mechanical travel/rate limits, delivery capability evidence, startup-check content and disturbance qualification are abstract obligations, not supplied algorithms. Their concrete acceptance ranges/techniques require vehicle-specific refinement before behavioral verification. Diagnostic session volume, persistence storage technology and network scheduling are likewise not selected. |

These are engineering assumptions, **not cited regulatory or OEM limits**.
The requirement set's custom verification procedures are planned acceptance
activities. Their existence does not imply execution or acceptance.

## 3. Functional decomposition

| Function | Responsibility | Primary flow |
|---|---|---|
| SenseDriver | Observe/qualify driver demand | DriverDemand → DriverEstimate |
| SenseVehicle | Qualify vehicle context | VehicleState → VehicleEstimate |
| AssessResources | Assess supply, thermal and power envelope including peak accounting | PowerSupply + EnvironmentState → ResourceEnvelope |
| ArbitrateMode | Lifecycle, permission, degraded persistence and critical latch | Resources + vehicle + qualified bus + diagnostics + safety/health → OperatingMode |
| ComputeAssist | Driver-directed assistance intent, without a control law | DriverEstimate + VehicleEstimate + OperatingMode → AssistDemand |
| LimitAssist | Intersect magnitude, slew, mode, resource and safety constraints | AssistDemand + OperatingMode + ResourceEnvelope + SafetyDecision → AuthorizedAssist |
| DeliverAssist | Abstract bounded effort delivery and achieved exchange reporting | AuthorizedAssist + OperatingMode + SafetyDecision → DeliveryStatus + four boundary outputs |
| MonitorSafety | Startup health, fault assessment and overriding inhibition | Qualified inputs + requested/authorized/achieved assist + mode → SafetyDecision + HealthReport |
| CommunicateStatus | Qualify bus permission; publish mode, delivery, faults | BusCommand → qualified command; mode + health + delivery → BusStatus |
| ManageDiagnostics | Correlate requests, enforce permissions and retain fault records | DiagnosticRequest + OperatingMode + HealthReport → DiagnosticResponse + DiagnosticState |

The connector graph specifies responsibility and causal communication. It has
intentional feedback (delivery monitoring and permission arbitration), but **no
sample times, delays, execution order or direct-feedthrough semantics**. It is not
an executable simulation; running `sim` or interpreting architectural cycles as
implemented algebraic loops would be incorrect. Causal realization and scheduling
belong to a future behavioral refinement, outside this package.

## 4. Logical refinement and grouping

| Responsibility group | Logical leaves | Refined functions |
|---|---|---|
| Acquisition | DriverObservation, DriverValidation | SenseDriver, split into observation and qualification |
| Acquisition | VehicleObservation | SenseVehicle |
| Acquisition | ResourceAssessment | AssessResources |
| Supervision | ModeManager | ArbitrateMode |
| Supervision | FaultSupervisor, SafetyGate | MonitorSafety, split into assessment/health and overriding inhibit arbitration |
| Assistance | AssistDemandManager | ComputeAssist |
| Assistance | EnvelopeProtection | LimitAssist |
| Assistance | EffortDelivery | DeliverAssist |
| Services | VehicleGateway | CommunicateStatus |
| Services | DiagnosticService | ManageDiagnostics |

Logical grouping denotes coherent responsibilities, **not separate processors,
software tasks, redundancy channels or physical assemblies**. Every group and
leaf has a native refinement link. DriverObservation → DriverValidation uses
DriverEstimate as an observation candidate; `Plausible` is only authoritative
after validation. FaultSupervisor → SafetyGate uses SafetyDecision as an
assessment candidate; the gate's output is the overriding decision. Health flows
originate at FaultSupervisor, and decision flows originate at SafetyGate. All
other functional connectors are lifted through matching typed group ports.

## 5. Requirement and allocation policy

- Stable IDs: EPS-STK-001…006, EPS-SYS-001…018, EPS-FUN-001…020. Append new
  IDs instead of renumbering an approved baseline.
- Requirements use native hierarchy and explicit child → parent `Derive` links.
  Level and Category are custom attributes; the native Functional requirement
  type is used for all mandatory architectural obligations, including safety,
  performance and interfaces. Category differentiates those concerns.
- Architectural responsibility uses function → requirement `Implement` links.
  Conceptually review this as Requirements → Functions coverage, not executable
  implementation completion.
- Allocation/refinement uses logical group/leaf → function `Refine` links, in
  native link sets. Conceptually review as Functions → Logical coverage.
- Every actual requirement has a direct function responsibility link, including
  stakeholder needs. All ten functions have both justification and realization;
  all sixteen logical elements have justification. External actors and internal
  ports/connectors are not additional EPS responsibilities requiring standalone
  requirement allocations.
- The 44×16 transitive matrix and detailed paths are computed from the **actual
  native links**, not catalog declarations. Direct logical → requirement links
  are intentionally omitted to avoid duplicate maintenance.

## 6. Verification and remaining acceptance gates

`verify_eps` checks canonical interface identity and field primitive type/unit/
dimension, matching boundary signatures, connected typed ports, connector type
consistency, requirement metadata and exact saved native links. Rebuilding and
reloading have been checked locally. Behavior, physical feasibility, perception
of steering feel, diagnostic robustness, supply interruption, thermal extremes
and safety reaction timing still require executable refinements and vehicle tests.
No `Verify` links are generated from unexecuted procedures. A real verification
artifact should be linked only when it exists and is managed as evidence.

Approval gates: confirm assumptions/targets with vehicle stakeholders; complete
HARA and safety concept; define A-12 detailed input/check contracts; establish
behavioral models and test procedures; execute behavioral verification; repeat
generation and structural checks in the requested R2026a installation.