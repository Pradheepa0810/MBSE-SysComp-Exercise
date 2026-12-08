# EPS use cases — equivalent diagram artifact

This is the use-case view, not a component architecture. Rounded use-case nodes
are inside the EPS boundary; actors are outside. Associations identify actors
that initiate or supply a triggering condition. Dashed arrows show an extension
or inclusion, not a data interface. No actuator, ECU or vendor component is implied.

```mermaid
flowchart LR
    DR["«actor» Driver"]
    VD["«actor» Vehicle dynamics"]
    PN["«actor» Power net"]
    VB["«actor» Vehicle bus"]
    EN["«actor» Environment"]
    DG["«actor» Diagnostics / service tester"]
    subgraph EPS["EPS use-case boundary"]
        U1(["UC-01 Wake and establish availability"])
        U2(["UC-02 Assist driver steering"])
        U3(["UC-03 Adapt to resource constraints"])
        U4(["UC-04 Accept permissions and publish status"])
        U5(["UC-05 Contain fault and indicate availability"])
        U6(["UC-06 Read diagnostic information"])
        U7(["UC-07 Perform inactive service checks / clear records"])
        U8(["UC-08 End assistance / shut down"])
    end
    PN --- U1
    DR --- U2
    VD --- U2
    PN --- U3
    EN --- U3
    VB --- U4
    VD --- U5
    EN --- U5
    DG --- U6
    DG --- U7
    PN --- U8
    VB --- U8
    U2 -. "includes qualified permission and status" .-> U4
    U3 -. "extends assisted operation when resources limit" .-> U2
    U5 -. "extends any awake use case on fault" .-> U2
```

## Brief scenarios

| ID / use case | Initiator or trigger | Preconditions / main outcome | Alternate outcome / requirement coverage |
|---|---|---|---|
| UC-01 Wake and establish availability | Power net asserts awake with stable supply | Off → Startup; qualify resources and complete checks; publish an availability decision within 500 ms. A new wake is also the only opportunity to recover the critical-fault latch. | Failed checks → Unavailable, never premature assistance. EPS-SYS-016, EPS-SYS-017; EPS-FUN-004, EPS-FUN-019. |
| UC-02 Assist driver steering | Driver applies steering effort; vehicle dynamics provides operating context | Qualified intent, passed checks, enable and resources: produce bounded driver-directed assist; expose achieved effort to driver and vehicle. | Neutral intent produces zero request; resource/context limitation → UC-03; critical fault → UC-05. EPS-SYS-001 through EPS-SYS-005; EPS-FUN-001, EPS-FUN-002, EPS-FUN-005 through EPS-FUN-008, EPS-FUN-015. |
| UC-03 Adapt to resource constraints | Supply/budget changes from power net; ambient/disturbance changes from environment | Assess resource envelope and adjust admissible assistance and power; expose power and heat accounting. | Outside voltage/temperature envelope is critical; invalid vehicle context permits a 2 N*m temporary Limited mode before timed unavailability. EPS-SYS-008 through EPS-SYS-010, EPS-SYS-018; EPS-FUN-003, EPS-FUN-013, EPS-FUN-014, EPS-FUN-018. |
| UC-04 Accept permissions and publish status | Vehicle bus command; periodic awake status obligation | Validate enable/profile, freshness and sequence; publish mode, faults and achieved assistance at <=100 ms intervals. No bus-command steering torque authority. | Stale/invalid command disables assistance progressively; availability changes reported within 100 ms. EPS-SYS-002, EPS-SYS-011 through EPS-SYS-013; EPS-FUN-010, EPS-FUN-012, EPS-FUN-016, EPS-FUN-020. |
| UC-05 Contain fault and indicate availability | External invalid/stale data, disturbance, resource fault; also internally detected delivery/check failure | Detect critical conditions and assert overriding inhibition within 20 ms; reach <=0.2 N*m within a further 30 ms; latch Unavailable and report warning/status. Driver and vehicle bus are recipients, not required initiators. | Initially stale vehicle context is noncritical degraded operation until its 5 s persistence limit. Manual steering relies on external A-01; records clearing does not restore assist. EPS-SYS-006 through EPS-SYS-008, EPS-SYS-013, EPS-SYS-017; EPS-FUN-007 through EPS-FUN-011, EPS-FUN-013, EPS-FUN-019. |
| UC-06 Read diagnostic information | Diagnostics actor submits read request | Awake in any mode: return correlated fault/service response within 500 ms; records persist through a wake cycle. | Unsupported request → explicit unsupported result; no diagnostic action authorizes effort. EPS-SYS-014, EPS-SYS-015; EPS-FUN-011, EPS-FUN-017. |
| UC-07 Perform inactive service checks / clear records | Diagnostics actor requests self-check or clear | Awake with assistance not permitted: execute abstract self-check or clear retained records, returning a bounded response. | While assistance is permitted, deny; clearing records cannot clear the critical latch. No actuator-excitation service is in scope. EPS-SYS-014, EPS-SYS-015, EPS-SYS-017; EPS-FUN-011, EPS-FUN-017, EPS-FUN-019. |
| UC-08 End assistance / shut down | Vehicle bus disable or power net withdraws awake permission | Controlled disable removes assistance with normal comfort slew; Off mode denies new assist. | Critical fault has priority over comfort slew; abrupt total power loss follows external integration assumptions, not an asserted executable fallback model. EPS-SYS-005, EPS-SYS-006; EPS-FUN-004, EPS-FUN-007, EPS-FUN-016. |

Every stakeholder need is represented: EPS-STK-001 (UC-01/02/08),
EPS-STK-002 (UC-05), EPS-STK-003 (UC-02), EPS-STK-004 (UC-04),
EPS-STK-005 (UC-06/07), and EPS-STK-006 (UC-03).