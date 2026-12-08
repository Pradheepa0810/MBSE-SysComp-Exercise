function s = eps_catalog()
%EPS_CATALOG Single source of truth for the draft, implementation-free EPS RFL.
% IDs, names, ordering, units and allocations are intentionally explicit.
s.models = ["EPS_Context","EPS_Functional","EPS_Logical"];
s.dictionary = "EPS_Interfaces_RFL.sldd";
s.requirements = "EPS_Requirements.slreqx";
s.linkFiles = ["EPS_Requirements~slreqx.slmx","EPS_Functional~mdl.slmx","EPS_Logical~mdl.slmx"];
% Interface rows: name, field rows {name, primitive type, unit, meaning}.
% Primitive types describe exchange contracts, not processors or software.
s.interfaces = {
 "DriverDemand", {"Torque","double","N*m","Driver applied torque, positive left"; "Angle","double","rad","Handwheel angle, positive left"; "Rate","double","rad/s","Handwheel angular rate, positive left"};
 "DriverFeedback", {"AssistTorque","double","N*m","Handwheel-equivalent delivered assistance"; "Warning","uint8","","0 none; 1 limited; 2 unavailable"};
 "VehicleState", {"Speed","double","m/s","Nonnegative vehicle speed"; "SteeringAngle","double","rad","Handwheel-equivalent steering displacement"; "ReactionTorque","double","N*m","Road reaction expressed at handwheel"};
 "SteeringEffect", {"AssistTorque","double","N*m","Handwheel-equivalent EPS contribution, positive left"; "Available","boolean","","Assistance availability, not steering authority"};
 "PowerSupply", {"Voltage","double","V","Available abstract supply voltage"; "AvailablePower","double","W","Available electrical power budget"; "Awake","boolean","","Vehicle power-state permission"};
 "PowerDemand", {"RequestedPower","double","W","Requested electrical power, nonnegative"; "ConsumedPower","double","W","Reported electrical power consumption"};
 "BusCommand", {"Enable","boolean","","Vehicle assistance enable request"; "Profile","uint8","","0 normal; 1 reduced; other values invalid"};
 "BusStatus", {"Mode","uint8","","0 off; 1 startup; 2 normal; 3 limited; 4 unavailable"; "FaultCode","uint16","","0 none; 1 input; 2 resource; 3 delivery; 4 internal"; "AssistTorque","double","N*m","Reported delivered assistance"};
 "EnvironmentState", {"AmbientTemperature","double","degC","Ambient thermal condition"; "Disturbance","boolean","","External environmental disturbance indication"};
 "ThermalEmission", {"DissipatedPower","double","W","Abstract heat dissipation to environment, nonnegative"};
 "DiagnosticRequest", {"Session","uint8","","0 none; 1 read; 2 clear; 3 inactive self-check"; "RequestID","uint32","","Request-response correlation identifier"};
 "DiagnosticResponse", {"RequestID","uint32","","Echo of request identifier"; "Result","uint8","","0 success; 1 denied; 2 unsupported; 3 pending"; "FaultCode","uint16","","Most significant retained fault category"};
 "DriverEstimate", {"Torque","double","N*m","Qualified driver torque"; "Angle","double","rad","Qualified handwheel angle"; "Rate","double","rad/s","Qualified handwheel rate"; "Plausible","boolean","","Plausibility result; no sensor technology prescribed"};
 "VehicleEstimate", {"Speed","double","m/s","Qualified speed"; "SteeringAngle","double","rad","Qualified handwheel-equivalent displacement"; "ReactionTorque","double","N*m","Qualified reaction torque"};
 "ResourceEnvelope", {"AssistLimit","double","N*m","Nonnegative resource-dependent magnitude bound"; "PowerLimit","double","W","Admissible power budget"; "ResourcesReady","boolean","","Resource qualification result"};
 "OperatingMode", {"Mode","uint8","","0 off; 1 startup; 2 normal; 3 limited; 4 unavailable"; "PermitAssist","boolean","","Mode-level permission, subordinate to safety inhibit"; "AssistLimit","double","N*m","Nonnegative mode-dependent bound"; "Profile","uint8","","Accepted profile: 0 normal; 1 reduced"};
 "AssistDemand", {"Torque","double","N*m","Requested equivalent assist torque, positive left"};
 "AuthorizedAssist", {"Torque","double","N*m","Bounded assist intent, positive left"; "Enable","boolean","","Permission after limits and inhibition"};
 "DeliveryStatus", {"Torque","double","N*m","Achieved equivalent assist torque"; "Power","double","W","Consumed power"; "Heat","double","W","Dissipated heat"; "Healthy","boolean","","Delivery capability assessment"};
 "SafetyDecision", {"Inhibit","boolean","","Safety inhibit overrides all other permissions"; "FaultCode","uint16","","0 none; 1 input; 2 resource; 3 delivery; 4 internal"};
 "HealthReport", {"FaultCode","uint16","","Most significant fault category"; "Critical","boolean","","Requires inhibited assistance"; "ChecksComplete","boolean","","Startup checks completed successfully"};
 "DiagnosticState", {"ServiceActive","boolean","","Diagnostic session active"; "CheckRequested","boolean","","Inactive-only self-check request"}
};
% Boundary ports: port, EPS direction, shared interface, external actor.
s.boundary = {
 "DriverDemand","in","DriverDemand","Driver";
 "DriverFeedback","out","DriverFeedback","Driver";
 "VehicleState","in","VehicleState","VehicleDynamics";
 "SteeringEffect","out","SteeringEffect","VehicleDynamics";
 "PowerSupply","in","PowerSupply","PowerNet";
 "PowerDemand","out","PowerDemand","PowerNet";
 "BusCommand","in","BusCommand","VehicleBus";
 "BusStatus","out","BusStatus","VehicleBus";
 "EnvironmentState","in","EnvironmentState","Environment";
 "ThermalEmission","out","ThermalEmission","Environment";
 "DiagnosticRequest","in","DiagnosticRequest","Diagnostics";
 "DiagnosticResponse","out","DiagnosticResponse","Diagnostics"
};
% Function, intent, logical group, principal logical realization.
s.functions = {
 "SenseDriver","Observe and qualify driver intent without prescribing sensing technology.","Acquisition","DriverValidation";
 "SenseVehicle","Qualify vehicle context, range and freshness.","Acquisition","VehicleObservation";
 "AssessResources","Establish supply and thermal resource envelopes.","Acquisition","ResourceAssessment";
 "ArbitrateMode","Resolve lifecycle, driver priority, resources and diagnostic permissions.","Supervision","ModeManager";
 "ComputeAssist","Determine abstract assistance intent; no control law specified.","Assistance","AssistDemandManager";
 "LimitAssist","Apply mode, resource, comfort and safety envelopes.","Assistance","EnvelopeProtection";
 "DeliverAssist","Deliver bounded steering effort and report achieved exchange quantities.","Assistance","EffortDelivery";
 "MonitorSafety","Assess intent, delivery and input health and impose overriding inhibition.","Supervision","SafetyGate";
 "CommunicateStatus","Exchange qualified vehicle commands and EPS availability/status.","Services","VehicleGateway";
 "ManageDiagnostics","Manage permitted service requests and retained fault information.","Services","DiagnosticService"
};
% Additional logical refinements, not hardware/software partitions.
s.extraLogical = {
 "Acquisition","DriverObservation","SenseDriver","Separate observation from driver plausibility qualification.";
 "Supervision","FaultSupervisor","MonitorSafety","Separate fault assessment from overriding permission arbitration."
};
% Each route: source, source port, destination, destination port, interface.
% $ denotes EPS boundary. Feedback conveys causal contracts, not executable loops.
s.flows = {
 "$","DriverDemand","SenseDriver","Demand","DriverDemand";
 "$","VehicleState","SenseVehicle","Context","VehicleState";
 "$","PowerSupply","AssessResources","Supply","PowerSupply";
 "$","EnvironmentState","AssessResources","Ambient","EnvironmentState";
 "$","BusCommand","CommunicateStatus","Command","BusCommand";
 "$","DiagnosticRequest","ManageDiagnostics","Request","DiagnosticRequest";
 "SenseDriver","Estimate","ComputeAssist","Driver","DriverEstimate";
 "SenseDriver","Estimate","MonitorSafety","Driver","DriverEstimate";
 "SenseVehicle","Estimate","ComputeAssist","Vehicle","VehicleEstimate";
 "SenseVehicle","Estimate","ArbitrateMode","Vehicle","VehicleEstimate";
 "SenseVehicle","Estimate","MonitorSafety","Vehicle","VehicleEstimate";
 "AssessResources","Envelope","ArbitrateMode","Resources","ResourceEnvelope";
 "AssessResources","Envelope","LimitAssist","Resources","ResourceEnvelope";
 "AssessResources","Envelope","MonitorSafety","Resources","ResourceEnvelope";
 "CommunicateStatus","QualifiedCommand","ArbitrateMode","Command","BusCommand";
 "ManageDiagnostics","ServiceState","ArbitrateMode","Diagnostics","DiagnosticState";
 "ArbitrateMode","Mode","ComputeAssist","Mode","OperatingMode";
 "ArbitrateMode","Mode","LimitAssist","Mode","OperatingMode";
 "ArbitrateMode","Mode","DeliverAssist","Mode","OperatingMode";
 "ArbitrateMode","Mode","CommunicateStatus","Mode","OperatingMode";
 "ArbitrateMode","Mode","ManageDiagnostics","Mode","OperatingMode";
 "ArbitrateMode","Mode","MonitorSafety","Mode","OperatingMode";
 "ComputeAssist","Demand","LimitAssist","Demand","AssistDemand";
 "ComputeAssist","Demand","MonitorSafety","Demand","AssistDemand";
 "LimitAssist","Authorized","DeliverAssist","Intent","AuthorizedAssist";
 "LimitAssist","Authorized","MonitorSafety","Authorized","AuthorizedAssist";
 "MonitorSafety","Decision","LimitAssist","Safety","SafetyDecision";
 "MonitorSafety","Decision","DeliverAssist","Safety","SafetyDecision";
 "MonitorSafety","Decision","ArbitrateMode","Safety","SafetyDecision";
 "MonitorSafety","Health","ManageDiagnostics","Health","HealthReport";
 "MonitorSafety","Health","CommunicateStatus","Health","HealthReport";
 "MonitorSafety","Health","ArbitrateMode","Health","HealthReport";
 "DeliverAssist","Status","MonitorSafety","Delivery","DeliveryStatus";
 "DeliverAssist","Status","CommunicateStatus","Delivery","DeliveryStatus";
 "DeliverAssist","Feedback","$","DriverFeedback","DriverFeedback";
 "DeliverAssist","Effect","$","SteeringEffect","SteeringEffect";
 "DeliverAssist","Power","$","PowerDemand","PowerDemand";
 "DeliverAssist","Heat","$","ThermalEmission","ThermalEmission";
 "CommunicateStatus","Status","$","BusStatus","BusStatus";
 "ManageDiagnostics","Response","$","DiagnosticResponse","DiagnosticResponse"
};
% Requirement columns: ID, parent, level, category, statement, rationale,
% verification method, verification acceptance procedure, allocated functions.
s.req = requirementRows();
end

function r = requirementRows()
r = {
"EPS-STK-001","","Stakeholder","Functional","The EPS shall reduce driver steering effort while preserving driver authority.","Primary passenger-vehicle steering assistance need.","Demonstration","VD-01: representative parking and road-speed manoeuvres; driver can reverse steering and assistance does not persist against qualified intent.","SenseDriver,ComputeAssist,LimitAssist,DeliverAssist";
"EPS-STK-002","","Stakeholder","Safety","If EPS assistance becomes unavailable, the vehicle shall retain the assumed mechanical driver-to-road-wheel steering path and the EPS shall indicate loss of assistance.","Loss of assistance must not be presented as loss of steering authority; external mechanical path is a vehicle integration assumption.","Analysis and test","VD-02: vehicle integration analysis of A-01 plus fault-injection demonstration of EPS inhibition and driver warning; mechanical path is outside EPS model.","MonitorSafety,DeliverAssist,CommunicateStatus";
"EPS-STK-003","","Stakeholder","Performance","While assistance is available, the EPS shall provide responsive, bounded and progressive assistance.","Avoid surprise steering effort changes.","Test","VD-03: verify SYS-003, SYS-004 and SYS-005 over the assumed envelope.","ComputeAssist,LimitAssist,DeliverAssist";
"EPS-STK-004","","Stakeholder","Interface","The EPS shall exchange defined commands, status and resource contracts with the vehicle.","Enable unambiguous vehicle integration without prescribing network or supply implementation.","Inspection and test","VD-04: inspect shared dictionary and verify boundary message qualification and status timing.","SenseVehicle,AssessResources,CommunicateStatus";
"EPS-STK-005","","Stakeholder","Functional","The EPS shall support safe fault diagnosis and service access.","Serviceability without unintended steering effort.","Test","VD-05: perform read, clear, unsupported and self-check requests with active and inactive assistance.","ManageDiagnostics,ArbitrateMode,MonitorSafety";
"EPS-STK-006","","Stakeholder","Performance","Within the agreed operating envelope, the EPS shall manage electrical and thermal resource limitations.","Prevent unbounded resource demand and retain predictable degraded operation.","Analysis and test","VD-06: sweep supply and ambient assumptions and inspect delivered assist and resource exchange.","AssessResources,ArbitrateMode,LimitAssist,DeliverAssist";
"EPS-SYS-001","EPS-STK-001","System","Functional","While in Normal mode with qualified inputs, the EPS shall provide driver-directed assistance up to an absolute handwheel-equivalent torque of 6 N*m.","A-03: illustrative passenger-car assistance authority; not a rack torque rating.","Test","VT-01: sweep both torque signs and valid speed/profile inputs; verify direction follows demand and magnitude never exceeds 6 N*m.","SenseDriver,ComputeAssist,LimitAssist,DeliverAssist";
"EPS-SYS-002","EPS-STK-001","System","Safety","If qualified driver intent is neutral, the EPS shall request zero assistance; vehicle commands shall not independently request steering torque.","No automated steering or ADAS steering authority is included.","Test","VT-02: hold driver torque at zero and vary valid enable/profile requests; assist request remains zero.","SenseDriver,ComputeAssist,CommunicateStatus";
"EPS-SYS-003","EPS-STK-003","System","Performance","For a valid driver demand change within the unsaturated operating envelope, the EPS shall begin the corresponding assistance change within 20 ms of boundary receipt.","A-04: illustrative end-to-end onset latency, not a settling-time target.","Test","VT-03: timestamp input receipt and first correctly directed delivered change for positive and negative demand steps; elapsed time <=20 ms.","SenseDriver,ComputeAssist,LimitAssist,DeliverAssist";
"EPS-SYS-004","EPS-STK-003","System","Performance","For a constant reachable authorized assist intent with adequate resources, the EPS shall achieve delivered assistance within 0.5 N*m of that intent within 500 ms.","A-04: illustrative accuracy and settling envelope consistent with the normal slew limit.","Test","VT-04: apply reachable intents in [-6,6] N*m including full reversal; after 500 ms absolute error <=0.5 N*m while intent and resources remain constant.","LimitAssist,DeliverAssist,MonitorSafety";
"EPS-SYS-005","EPS-STK-003","System","Performance","During non-safety transitions, the EPS shall limit authorized assist torque slew magnitude to 40 N*m/s; safety inhibition shall take priority over this comfort limit.","A-04: progressive assistance without delaying the safe response.","Test","VT-05: enable, disable, limit and profile transitions satisfy <=40 N*m/s; fault tests instead meet SYS-006.","ArbitrateMode,LimitAssist,DeliverAssist";
"EPS-SYS-006","EPS-STK-002","System","Safety","If a critical input, resource, delivery or internal fault occurs, the EPS shall reduce delivered assistance to an absolute torque <=0.2 N*m within 50 ms of fault occurrence and enter Unavailable mode.","A-05: draft safe-state and reaction target; no ASIL claim without HARA.","Test","VT-06: inject each critical fault class at maximum assistance in both directions; measure fault occurrence to <=0.2 N*m and Unavailable <=50 ms.","MonitorSafety,ArbitrateMode,LimitAssist,DeliverAssist";
"EPS-SYS-007","EPS-STK-002","System","Safety","If driver demand age exceeds 20 ms or driver demand is invalid or implausible, the EPS shall treat the condition as a critical fault.","A-06: driver intent is essential to authorized assistance.","Test","VT-07: test age just below, equal to and above 20 ms, invalid flag and implausible values; >20 ms or invalid conditions invoke SYS-006.","SenseDriver,MonitorSafety";
"EPS-SYS-008","EPS-STK-004","System","Safety","If vehicle state age exceeds 100 ms or vehicle context is invalid, the EPS shall enter Limited mode with absolute assistance <=2 N*m; if this persists for more than 5 s it shall enter Unavailable mode.","A-06: bounded temporary degraded assistance, never retained indefinitely.","Test","VT-08: test 100 ms age threshold and persistence through 5 s; limited bound applies within 50 ms of qualification loss and unavailability follows within 50 ms after persistence exceeds 5 s.","SenseVehicle,ArbitrateMode,LimitAssist";
"EPS-SYS-009","EPS-STK-006","System","Performance","While supply voltage is within 9 to 16 V and ambient temperature is within -40 to 105 degC, the EPS shall assess assistance availability against the declared power budget; outside this envelope it shall inhibit assistance.","A-02: illustrative low-voltage passenger-vehicle envelope; no promise of full assist at every corner.","Analysis and test","VT-09: sweep boundaries and outside points with power budgets; outside envelope is a critical resource condition invoking SYS-006.","AssessResources,ArbitrateMode,MonitorSafety";
"EPS-SYS-010","EPS-STK-006","System","Performance","The EPS shall keep consumed electrical power <=800 W continuously, permit <=1200 W for at most 10 s, and never exceed the declared available power budget.","A-07: illustrative resource contract; no device sizing implied.","Test","VT-10: request sustained high assistance and varying available power; peak interval <=10 s, subsequent consumption <=800 W, all consumption <=available budget.","AssessResources,LimitAssist,DeliverAssist";
"EPS-SYS-011","EPS-STK-004","System","Interface","The EPS shall use the same named, typed boundary contracts in the context, functional and logical architectures, with SI units except temperature in degC and positive torque and angle denoting left steering.","Prevent unit, orientation and interface drift between RFL views.","Inspection","VI-01: run verify_eps on all boundary names, directions, fields, units and dictionary references; review polarity convention.","SenseDriver,SenseVehicle,AssessResources,DeliverAssist,CommunicateStatus,ManageDiagnostics";
"EPS-SYS-012","EPS-STK-004","System","Interface","Every exchanged data contract shall provide validity, source timestamp in seconds on the agreed monotonic vehicle timebase, and a sequence identifier; invalid or non-monotonic data shall not authorize additional assistance.","A-08: common timebase and freshness semantics are vehicle integration obligations.","Inspection and test","VT-12: inspect metadata and inject invalid, repeated, reversed and future timestamps and non-advancing sequences; no increase of assist authorization is allowed.","SenseDriver,SenseVehicle,AssessResources,CommunicateStatus,ManageDiagnostics";
"EPS-SYS-013","EPS-STK-004","System","Interface","While the vehicle power state is awake, the EPS shall publish mode, fault category and delivered assist status at intervals <=100 ms and indicate changed availability within 100 ms.","A-09: vehicle/driver warning integration timing; bus actor relays indications.","Test","VT-13: measure periodic publication and time from mode change to boundary status; both <=100 ms including Unavailable mode.","CommunicateStatus,MonitorSafety,DeliverAssist";
"EPS-SYS-014","EPS-STK-005","System","Functional","The EPS shall accept read-only diagnostics in every awake mode, deny clear and self-check requests while assistance is permitted, and never allow a diagnostic request to authorize steering effort.","Protect driver authority during service access.","Test","VT-14: exercise all session codes in all modes; no service-induced assist and active clear/self-check are denied.","ManageDiagnostics,ArbitrateMode";
"EPS-SYS-015","EPS-STK-005","System","Interface","For each well-formed diagnostic request received while awake, the EPS shall return a correlated response within 500 ms, including denial or unsupported-request status when applicable.","A-09: bounded service response with unambiguous correlation.","Test","VT-15: verify RequestID echo and response <=500 ms for read, clear, self-check and unsupported session codes.","ManageDiagnostics";
"EPS-SYS-016","EPS-STK-001","System","Functional","After wake with stable valid resources, the EPS shall complete startup checks and publish an availability decision within 500 ms; assistance shall remain inhibited until checks pass.","A-10: illustrative startup target, including denied availability if checks fail.","Test","VT-16: wake under stable valid conditions and pass/fail checks; decision <=500 ms and no assistance before successful completion.","AssessResources,ArbitrateMode,MonitorSafety,CommunicateStatus";
"EPS-SYS-017","EPS-STK-002","System","Safety","After a critical fault, the EPS shall latch Unavailable mode until a new wake cycle and successful startup checks; an active-session diagnostic clear shall not restore assistance.","Prevent unexpected restoration following an unresolved fault.","Test","VT-17: remove fault and attempt active clear; no restoration until new wake and successful checks.","ArbitrateMode,MonitorSafety,ManageDiagnostics";
"EPS-SYS-018","EPS-STK-006","System","Interface","While delivering assistance, the EPS shall report nonnegative consumed power and dissipated heat and shall request no more power than its admissible resource envelope.","Abstract accounting at the EPS boundary without power-electronic or thermal implementation.","Analysis and test","VT-18: review exchange balance definitions and verify nonnegative reports and requested power <=admissible power under both assist directions.","AssessResources,LimitAssist,DeliverAssist";
"EPS-FUN-001","EPS-SYS-007","Derived functional","Safety","The EPS shall qualify driver torque, angle and rate against validity, age, finiteness and plausibility before using them to authorize assistance.","Reject unusable driver intent without prescribing redundant sensing.","Test","VF-01: invalid, nonfinite, age and declared plausibility failures propagate an unqualified estimate and critical fault.","SenseDriver,MonitorSafety";
"EPS-FUN-002","EPS-SYS-008","Derived functional","Functional","The EPS shall qualify vehicle speed in 0 to 70 m/s and qualify steering context for validity, finiteness and freshness before using it for assistance shaping.","A-11: illustrative supported speed envelope; unsupported speed is invalid vehicle context.","Test","VF-02: boundary speeds and nonfinite/invalid/stale data produce expected qualification and SYS-008 degraded behavior.","SenseVehicle";
"EPS-FUN-003","EPS-SYS-009","Derived functional","Functional","The EPS shall publish an admissible assist and power envelope based on qualified supply and ambient conditions and shall mark resources not ready outside the operating envelope.","Separate resource qualification from assistance calculation.","Test","VF-03: resource corners and invalid supply/ambient yield bounded or not-ready envelopes; invalid resources invoke SYS-006.","AssessResources,MonitorSafety";
"EPS-FUN-004","EPS-SYS-016","Derived functional","Functional","The EPS shall resolve exactly one of Off, Startup, Normal, Limited or Unavailable modes and permit assistance only in Normal or Limited after successful checks.","Make lifecycle and assistance permission explicit and exclusive.","Test","VF-04: cover wake, checks, enable, degradation, critical faults and shutdown; no conflicting mode/permission combinations.","ArbitrateMode";
"EPS-FUN-005","EPS-SYS-001","Derived functional","Functional","While assistance is permitted, the EPS shall derive a signed assist intent from qualified driver demand, qualified vehicle context and the accepted assistance profile, and request zero intent for neutral driver torque.","Defines assistance intent but deliberately omits detailed gains and control law.","Test","VF-05: vary signed demand, speed and profile; output direction is consistent with driver intent and neutral demand produces zero intent.","ComputeAssist";
"EPS-FUN-006","EPS-SYS-005","Derived functional","Performance","The EPS shall bound authorized assistance by the smallest applicable system, mode and resource magnitude limit and the normal slew limit unless safety inhibition requires faster removal.","Single conceptual envelope intersection prevents conflicting authority limits.","Test","VF-06: vary each competing bound; authorized magnitude obeys minimum and normal slew <=40 N*m/s; safety override meets SYS-006.","LimitAssist";
"EPS-FUN-007","EPS-SYS-006","Derived functional","Safety","When a safety inhibit is asserted, the EPS shall remove assist authorization irrespective of mode, assist intent or diagnostic state.","Overriding inhibition must not be bypassed by normal functions.","Test","VF-07: combine inhibit with every mode and intent sign; Enable is false and delivery converges to safe residual.","LimitAssist,DeliverAssist,MonitorSafety";
"EPS-FUN-008","EPS-SYS-004","Derived functional","Performance","The EPS shall report achieved assistance independently of requested intent and compare delivery against the authorized assistance envelope.","Expose delivery deviation to safety supervision without selecting actuation technology.","Test","VF-08: inject delivery deviation and lost capability; reported delivery differs from request and fault assessment responds.","DeliverAssist,MonitorSafety";
"EPS-FUN-009","EPS-SYS-006","Derived functional","Safety","The EPS shall detect a critical fault and assert overriding inhibition within 20 ms of fault occurrence, allowing at most a further 30 ms to reach the safe residual torque.","Allocated reaction budget: 20 ms assessment plus 30 ms delivery equals 50 ms system target.","Test","VF-09: instrument fault occurrence, inhibit and achieved residual; assessment <=20 ms and post-inhibit removal <=30 ms.","MonitorSafety,DeliverAssist";
"EPS-FUN-010","EPS-SYS-013","Derived functional","Interface","The EPS shall publish mode, retained fault category and achieved assistance even while assistance is inhibited, provided vehicle power is awake.","A fault shall not suppress its own availability report.","Test","VF-10: exercise Startup and Unavailable modes with awake supply; status still meets 100 ms publication requirement.","CommunicateStatus";
"EPS-FUN-011","EPS-SYS-014","Derived functional","Functional","The EPS shall retain fault occurrence records through a wake cycle and clear retained records only during an inactive permitted service session; clearing records shall not clear the critical-fault latch.","Separate diagnostic record management from restoration of assistance.","Test","VF-11: fault then wake and read; inactive clear removes records but not active critical latch; active clear is denied.","ManageDiagnostics,ArbitrateMode";
"EPS-FUN-012","EPS-SYS-012","Derived functional","Interface","The EPS shall reject future timestamps, backward timestamps and non-advancing sequence identifiers before using exchanged inputs to authorize an increase in assistance.","A-08: sequence reset is accepted only at a new awake session; sequence wrap requires session renewal.","Test","VF-12: inject future/backward timestamps and repeated/reversed sequence IDs on each input, plus valid session renewal; invalid data never increases permission.","SenseDriver,SenseVehicle,AssessResources,CommunicateStatus,ManageDiagnostics";
"EPS-FUN-013","EPS-SYS-008","Derived functional","Safety","During vehicle-context degradation, the EPS shall time persistence from first qualification loss, enforce the 2 N*m bound within 50 ms, and inhibit assistance within 50 ms after persistence exceeds 5 s.","Clarifies degraded-mode timing and safe transition.","Test","VF-13: inject stale vehicle state then restore before 5 s and persist beyond 5 s; verify bound, timer reset and inhibition deadlines.","SenseVehicle,ArbitrateMode,LimitAssist";
"EPS-FUN-014","EPS-SYS-010","Derived functional","Performance","The EPS shall account for peak-power duration and reduce its admissible power to <=800 W after 10 s above 800 W; another peak interval shall require 60 s continuously at or below 800 W.","A-07: illustrative recovery policy avoids repeated unrestricted peak bursts.","Test","VF-14: exercise 10 s high-power interval and recovery just below/equal to 60 s; no premature renewed peak permission.","AssessResources,LimitAssist,DeliverAssist";
"EPS-FUN-015","EPS-SYS-003","Derived functional","Performance","For a valid unsaturated demand change, the EPS shall budget at most 5 ms to input qualification, 5 ms to assistance intent and limiting, and 10 ms to delivery onset.","Allocated architectural onset budget sums to 20 ms without prescribing scheduling.","Analysis and test","VF-15: timing analysis and instrumented demand-to-onset test establish 5+5+10 ms stage budgets and <=20 ms end-to-end onset.","SenseDriver,ComputeAssist,LimitAssist,DeliverAssist";
"EPS-FUN-016","EPS-SYS-002","Derived functional","Safety","The EPS shall accept only defined vehicle enable/profile values and shall treat an invalid, stale or absent command older than 100 ms as disable, without converting any vehicle command into a steering torque request.","A-06: vehicle bus is a permission source, not a steering actor; disable removal uses normal slew unless critical fault exists.","Test","VF-16: invalid profiles, validity loss and age >100 ms disable assistance; no torque originates from command input.","CommunicateStatus,ArbitrateMode,ComputeAssist";
"EPS-FUN-017","EPS-SYS-015","Derived functional","Interface","The EPS shall preserve each accepted diagnostic request identifier in its response and explicitly report unsupported or denied sessions within the service response deadline.","No silent success for unsupported service requests.","Test","VF-17: inject supported/unsupported/denied requests and correlate IDs, results and <=500 ms response.","ManageDiagnostics";
"EPS-FUN-018","EPS-SYS-018","Derived functional","Interface","The EPS shall expose separate abstract exchanges for steering effect, driver feedback, electrical demand and thermal dissipation using the shared boundary contracts.","Mechanical and energy semantics are architectural contracts, not physical-domain connections.","Inspection and test","VF-18: inspect typed connectors and exercise nonzero assist cases with consistent signed torque and nonnegative power and heat reports.","DeliverAssist,AssessResources";
"EPS-FUN-019","EPS-SYS-017","Derived functional","Safety","Following a critical fault, the EPS shall retain overriding inhibition until wake reinitialization and successful qualification and startup checks, regardless of fault-record clearing.","Safety permission and diagnostic storage have distinct lifecycles.","Test","VF-19: clear records and remove fault without wake; inhibit persists; failed new startup retains inhibition.","MonitorSafety,ArbitrateMode,ManageDiagnostics";
"EPS-FUN-020","EPS-SYS-011","Derived functional","Interface","The EPS shall preserve the boundary contract field meanings, units, validity semantics and direction when refining functions into logical components.","Prevent logical refinement from silently changing the vehicle contract.","Inspection","VI-02: verify dictionary identity, boundary parity, connected typed ports and complete requirement/function/logical allocation paths.","SenseDriver,SenseVehicle,AssessResources,ArbitrateMode,ComputeAssist,LimitAssist,DeliverAssist,MonitorSafety,CommunicateStatus,ManageDiagnostics"
};
end