# EPS System Composer Workshop — backup recording script

**Total:** about 14–16 minutes of edited screen capture, plus short transitions.
Record each segment separately so a live-tool or AV failure does not interrupt the teaching sequence. Use the `EPS_SystemComposer_Completed` package for demonstrations; keep `EPS_SystemComposer_Student` gaps and live tasks for the in-room workshop.

## Opening and orientation — 45 seconds

**Show:** title slide, then agenda.

**Say:** “We will carry one familiar EPS example through requirements, context, use cases, functional architecture, stereotypes, variants and allocation. The workshop stays at Requirements and Functional in the RFLP sequence; Logical and Physical architecture are natural follow-on work.”

## Exercise 1 — Customer Requirements Review — 1 minute

**Click/show:** open `EPS_SystemComposer_Student/Exercise_01_Requirements/EPS_Customer_Requirements.xlsx`; show the ID, requirement and category columns and a handful of representative rows.

**Say:** “These are customer/system-level statements, not implementation requirements. There is no sensor technology, control law or ECU hardware in them yet. R-014 gives us the real column-versus-rack variation point; interface requirements seed the later communication and hardware discussion. As you read each item, ask whether it points to an external exchange, an internal function, or an actor goal.”

**End state:** spreadsheet visible with representative requirements and their categories.

## Exercise 2 — Context Diagram — 1 minute

**Click/run:** open `EPS_SystemComposer_Completed/Exercise_02_Context/EPS_Context.slx` in System Composer; use fit-to-view if needed.

**Say:** “The context is deliberately a black-box view. The EPS has a defined boundary and six outside actors: driver, vehicle dynamics, power supply, vehicle network, environment and diagnostic tool. Each actor has named inbound/outbound exchanges. Trace an exchange back to its customer requirement and notice how this view hides internal structure.”

**End state:** all six actors and the EPS boundary are visible with their connected ports.

## Exercise 3 — Use Case Diagram — 1 minute

**Click/show:** open `EPS_SystemComposer_Completed/Exercise_03_Use_Case/EPS_UseCase_Diagram_Completed.pptx` and show the whole slide.

**Say:** “Ask directly: why doesn't an architecture-modeling tool have native UML use-case notation, and is that a gap or appropriate scoping? Use it as a discussion opener about choosing the right notation for the right question, not as a limitation to apologize for. A use-case view complements the context view: it captures actor goals rather than interface exchanges. Connect each use case back to a requirement.”

**End state:** full use-case boundary, actors and associations visible; do not dwell on live edits in this fallback recording.

## Exercise 4 — Functional Architecture + Subsystems — 2 minutes

**Click/run:** open `EPS_SystemComposer_Completed/Exercise_04_Functional/EPS_Functional.slx`; show the top-level ten functions and flows; then open `ComputeAssistTorque` to show its child architecture.

**Say:** “This is the white-box ‘what the system does’ view, still independent of specific hardware or software. Notice the flows between the ten functions. `ComputeAssistTorque` is decomposed into `BaseAssistMap`, `ProfileSelection` and `ReturnToCenterShaping`. This illustrates recursive decomposition: the same pattern can be applied to another function, such as `DeliverAssistTorque`, in the student exercise.”

**End state:** first show the connected function-level model, then the three-child `ComputeAssistTorque` decomposition.

## Exercise 5 — Stereotypes — 1½ minutes

**Click/run:** show `EPS_SystemComposer_Completed/Exercise_05_Stereotypes/EPS_Profile.sccp` and its stereotype definitions in Profile Editor; then select a stereotyped function in that folder's `EPS_Functional.slx` and open its Property Inspector. In this R2024b setup, the generic Property Inspector lists component fields rather than the stereotype values, so use the queried value panel in `EPS_SystemComposer_Completed/Exercise_05_Stereotypes/screenshots/EPS_Profile_PropertyInspector_Applied.png` to report the applied stereotype and values accurately.

**Say:** “A profile defines reusable stereotypes. `SoftwareFunction` carries `ASIL_Level` and `ExecutionRate_ms`; `SoftwareSubsystem` carries `ASIL_Level`, `Owner` and `EstimatedEffort_PersonDays`. The function’s applied stereotype and values are model properties that can be queried and reused, unlike free text. The generic Property Inspector pane in this R2024b view does not display those custom stereotype attributes, so distinguish the selected component pane from the queried values shown beside it. The safety level varies with the function’s safety relevance; it should be grounded in requirements.”

**End state:** profile definitions, followed by one applied component’s stereotype/property values. If the inspector shows generic component properties only, switch to Profile Editor and report the stored applied values instead of implying they appeared in the pane.

## Exercise 6 — Variant Management — 1½ minutes

**Click/run:** open `EPS_SystemComposer_Completed/Exercise_06_Variants/EPS_Functional.slx`; open `ActuationMechanism`, show its choices and the active Column choice; switch to Rack if illustrating the alternative.

**Say:** “This is not ordinary decomposition. A variant component contains mutually exclusive alternatives behind one variation point. The requirement already calls for column- and rack-mounted actuation. The Completed model shows the Column choice and the developed Rack choice; the Student package intentionally leaves Rack empty for the live exercise.”

**End state:** show the variant node, both choices and active-choice status; if switching, return to Column afterward.

## Exercise 7 — Allocation Between Two Models — 1½ minutes

**Click/run:** open `EPS_SystemComposer_Completed/Exercise_07_Allocation/EPS_Functional_to_Hardware.mldatx` in Allocation Editor; show Scenario 1 and the functional/hardware rows and columns. Scroll if needed to show the lower allocation rows.

**Say:** “Allocation maps ‘what it does’ onto ‘what it runs on’ without editing either architecture model. Most functions map to the ECU, illustrating many-to-one allocation. `DeliverAssistTorque` maps to both the power stage and motor-position-sensor module, illustrating one-to-many allocation. The Student package deliberately leaves two functions unallocated for the exercise.”

**End state:** Allocation Editor visible with `DeliverAssistTorque` and its two targets, plus the distinct hardware targets.

## Close and takeaways — 45 seconds

**Show:** Key Takeaways slide, then Discussion.

**Say:** “Context and use cases are complementary black-box views; functional decomposition is recursive; stereotypes, variants and allocation add structured capabilities beyond decomposition. Logical and Physical architecture are the natural next step. Ask: what would those layers look like for your own teaching examples?”

## Optional segment — Building Your Own RFLP Example — 1 minute

**Show:** the new seven-point method slide.

**Say:** “Start with a system your audience knows, derive the diagrams from customer needs, demonstrate one decomposition and leave a similar task for participants, ground stereotypes and variants in real requirements, then split sibling models for allocation.”
