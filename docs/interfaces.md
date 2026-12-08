# Shared typed interface dictionary

The native dictionary is shared by context, functional and logical models.
Each interface is a data record; each field is scalar (dimension `1`).
`double` denotes a real-valued engineering quantity at the contract level,
not an implementation floating-point mandate. `boolean` and unsigned integers
encode flags, enumeration values and identifiers. No hardware bus type is chosen.

Every record, including abstract effort/energy records, also contains:

| Field | Type | Unit | Contract |
|---|---|---|---|
| Valid | boolean | dimensionless | Producer validity. Consumer still checks plausibility, age and integrity. Invalid data must not increase assist authorization. |
| Timestamp | double | s | Source sample time on agreed monotonic vehicle timebase; reject future and backward time. Boundary response deadlines are measured from receipt, not producer timestamps. |
| Sequence | uint32 | dimensionless | Strictly advancing within an awake session; repeated/reversed sequence does not authorize an increase. Reset or wrap requires a new session. |

No independent common metadata field/interface is introduced: these exact three
scalar fields appear in every canonical record. Data validity is a property of the
reported contract; a `Valid` SafetyDecision can still assert `Inhibit=true`.
Invalid/stale safety permission must be interpreted conservatively, never as
permission to apply additional effort. No negative power denotes regeneration;
regenerative energy management is out of scope.

## Boundary contracts

Directions are relative to EPS. Each row is one named port in all RFL models;
context connectors associate its named actor. All unlabelled flags/integers are
dimensionless. Angles, rates and torques use **handwheel-equivalent** coordinates.

| Interface / port | Direction | Actor | Payload fields (in addition to metadata) |
|---|---|---|---|
| DriverDemand | in | Driver | Torque: double N*m; Angle: double rad; Rate: double rad/s |
| DriverFeedback | out | Driver | AssistTorque: double N*m; Warning: uint8 |
| VehicleState | in | Vehicle dynamics | Speed: double m/s; SteeringAngle: double rad; ReactionTorque: double N*m |
| SteeringEffect | out | Vehicle dynamics | AssistTorque: double N*m; Available: boolean |
| PowerSupply | in | Power net | Voltage: double V; AvailablePower: double W; Awake: boolean |
| PowerDemand | out | Power net | RequestedPower: double W; ConsumedPower: double W |
| BusCommand | in | Vehicle bus | Enable: boolean; Profile: uint8 |
| BusStatus | out | Vehicle bus | Mode: uint8; FaultCode: uint16; AssistTorque: double N*m |
| EnvironmentState | in | Environment | AmbientTemperature: double degC; Disturbance: boolean |
| ThermalEmission | out | Environment | DissipatedPower: double W |
| DiagnosticRequest | in | Diagnostics | Session: uint8; RequestID: uint32 |
| DiagnosticResponse | out | Diagnostics | RequestID: uint32; Result: uint8; FaultCode: uint16 |

Mechanical demand/feedback and heat/power records are **abstract exchange
descriptions**, not digital-network or conserving-connection implementation
claims. DriverDemand represents the observed physical driver exchange at the
architectural boundary; sensing implementation remains unspecified. DriverFeedback
warning delivery and bus-routed display integration are equivalent architectural
notification paths, not a selected display device. A valid SteeringEffect record
may report Available=false and zero torque while the EPS is unavailable.

## Internal reusable contracts

| Interface | Payload fields (in addition to metadata) | Meaning |
|---|---|---|
| DriverEstimate | Torque: double N*m; Angle: double rad; Rate: double rad/s; Plausible: boolean | Driver observation candidate / qualified estimate; validation establishes authoritative plausibility. |
| VehicleEstimate | Speed: double m/s; SteeringAngle: double rad; ReactionTorque: double N*m | Qualified vehicle context; record validity denotes usable context. |
| ResourceEnvelope | AssistLimit: double N*m; PowerLimit: double W; ResourcesReady: boolean | Nonnegative admissible bounds, including peak/recovery accounting. |
| OperatingMode | Mode: uint8; PermitAssist: boolean; AssistLimit: double N*m; Profile: uint8 | Exclusive lifecycle state, mode bound and accepted assistance profile; subordinate to safety inhibit. |
| AssistDemand | Torque: double N*m | Signed driver-directed intent; not a device-level command. |
| AuthorizedAssist | Torque: double N*m; Enable: boolean | Intent after envelope and inhibition; Enable is not independent steering authority. |
| DeliveryStatus | Torque: double N*m; Power: double W; Heat: double W; Healthy: boolean | Achieved abstract exchange and delivery capability, not a copy of the request. |
| SafetyDecision | Inhibit: boolean; FaultCode: uint16 | Fault assessment candidate / final overriding inhibit, depending on producer. |
| HealthReport | FaultCode: uint16; Critical: boolean; ChecksComplete: boolean | Fault health and successful startup checks; fault records are managed separately. |
| DiagnosticState | ServiceActive: boolean; CheckRequested: boolean | Session/check intent; never a steering torque request. |

The same record types are reused for logical group tunnels. Tunnel names identify
the owning logical leaf and port; they do not define new interface types.

## Encodings, directions and qualification

- Mode: `0 Off`, `1 Startup`, `2 Normal`, `3 Limited`, `4 Unavailable`.
- Profile: `0 normal`, `1 reduced`; all other values invalid. Reduced-profile
  shaping is an abstract future refinement, not a specified assist map.
- Warning: `0 none`, `1 limited`, `2 unavailable`.
- FaultCode: `0 none`, `1 input`, `2 resource`, `3 delivery`, `4 internal`.
  Categories do **not** by themselves encode criticality: `Critical`/`Inhibit`
  and lifecycle rules distinguish temporary vehicle-context degradation.
- Session: `0 none`, `1 read`, `2 clear`, `3 inactive self-check`;
  other requests receive unsupported status. A well-formed explicit Session=0
  request may be acknowledged without starting a service session.
- Diagnostic Result: `0 success`, `1 denied`, `2 unsupported`, `3 pending`.
  A pending response satisfies initial response reporting, not completion of a
  service action; service completion duration is a future service-level refinement.
- Torque, steering angle and angular rate: positive left, negative right.
  Assist follows qualified driver intent; vehicle-bus commands have no signed
  torque payload. Speed is nonnegative; qualify 0–70 m/s. Power/heat reports and
  resource magnitude bounds are nonnegative.
- Age thresholds: driver >20 ms → critical; vehicle >100 ms → Limited, with
  >5 s persistence → Unavailable; command >100 ms → disable. Inputs at the exact
  age threshold remain fresh if all other validity checks pass.
- Priorities: critical safety inhibition > mode/resource bounds > normal comfort
  slew. Mode-level false permission and invalid safety authorization cannot be
  overridden by diagnostics, enable requests or computed assist intent.

The build catalog stores field meanings directly in the dictionary value-type
descriptions. Requirements define admissibility and timing; dictionary types
do not assert that behavioral limits have been simulated or proven.