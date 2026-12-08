# EPS System Composer package — verification notes

## Environment

- **MATLAB:** R2024b Update 9, version `24.2.0.3212159` (tested; not R2026a).
- **Simulink:** installed; `license('test','Simulink')` returned `1`.
- **System Composer:** installed (`systemcomposer.createModel` resolved); `license('test','System_Composer')` returned `1`.
- No other add-on was needed for these exercises.

## Execution result

Ran `addpath('scripts'); run_all` from each package root in MATLAB. The package
runner is in each `scripts` folder; exercise scripts and generated files now live
under `Exercise_01_Requirements` through `Exercise_07_Allocation`. Both runners
reached the final “All scripted exercises completed” output without errors.
MATLAB issued benign model-name-shadowing warnings because the parallel package
models share names and both were on the MATLAB path. Run one package at a time
with the sibling package removed from the MATLAB path to avoid those warnings.

Each runner copies `EPS_Functional.slx` forward between Exercises 4–7 so every
exercise has its own checkpoint and later exercises start from the prior stage.

### Completed package checks

- Context, functional, and hardware models in their respective exercise folders
  loaded and opened after generation.
- Context architecture: 12 connected boundary connectors for all six actors.
- All 10 top-level functions have `SoftwareFunction`; all three
  `ComputeAssistTorque` children have `SoftwareSubsystem`.
- `ActuationMechanism` has Column and Rack choices; Rack contains both expected
  children. `DeliverAssistTorque` contains the three expected child components.
- Native allocation set contains **11 allocations** across all 10 functions,
  including `DeliverAssistTorque` mapped to both `PowerStageModule` and
  `MotorPositionSensorModule`.
- `EPS_Profile.sccp` was loaded successfully and the profile stereotypes were
  present on the model elements. The Allocation Editor opened successfully from
  the native allocation artifact.

### Student package checks — intentional gaps preserved

- Context architecture has 8 connectors: Environment and DiagnosticTool remain
  unconnected.
- `DeliverAssistTorque` remains undecomposed; the worked
  `ComputeAssistTorque` decomposition remains intact.
- Five of ten top-level functions have `SoftwareFunction`; the three worked
  `ComputeAssistTorque` children retain `SoftwareSubsystem`.
- Rack variant choice remains empty; Column choice remains built and active.
- The allocation set has **8** relationships; `ManageDiagnostics` and
  `DeliverAssistTorque` remain unallocated.
- Student models and profile/allocation artifacts in the matching exercise
  folders loaded successfully after generation.

## Script fixes made (same API corrections in Student and Completed)

1. **Lookups:** replaced `lookup(architecture,'Path',...)` with the supported
   `lookup(model,Path=...)` form throughout Exercises 2, 4, 5, 6 and 7. Scripts
   that load an existing model now use its full path in the current package, so
   duplicate model basenames cannot redirect a load to the other package.
2. **Hierarchical functional ports:** direct connections between an outer
   component input and an inner component input (or output and output) failed
   direction checking. Subsystem boundary flows now use the System Composer
   architecture-level `connect(architecture,[],destinations,...)` and
   `connect(architecture,sources,[])` forms. Shared input fan-out explicitly
   enables `MultipleOutputConnectors=true`. Student `DeliverAssistTorque` was not
   decomposed to accommodate this correction.
3. **Variant-choice ports:** applied the same hierarchy-aware connection pattern
   inside Column and Rack choices. The Student Rack choice is still an empty
   placeholder. `makeVariant`, `addChoice`, `setActiveChoice`, `getChoices`, and
   `getActiveChoice` executed successfully without changing the assumed choice
   names.
4. **Stereotype defaults and repeatability:** R2024b requires `DefaultValue` for
   numeric stereotype properties to be an evaluable string (for example `"10"`),
   not a numeric MATLAB scalar. Exercises close an already-loaded `EPS_Profile`
   before replacing it and reload the package's functional model by full path.
   Model saving uses `save_system(...,'OverwriteIfChangedOnDisk',true)` to handle
   external OneDrive timestamp updates during the generated-model build.
5. **Allocation repeatability and path isolation:** the allocation APIs accepted
   model objects and function/component objects as sources and targets. Because
   the two packages use identical model and allocation names, a same-named set
   retained a save path from the other folder in a shared MATLAB session. Each
   run now saves under a unique temporary allocation-set identifier and renames
   the resulting native file to `EPS_Functional_to_Hardware.mldatx`. The editor
   opens this native file correctly. This leaves the Student and Completed
   artifacts in their respective folders even when both are run in one session.
6. **Current-release file extensions:** R2024b `Profile.save` writes
   `EPS_Profile.xml`, and `AllocationSet.save` writes `.mldatx`; it does not write
   `.sccp` or `.scaf`. `Profile.load` was tested successfully on a byte-identical
   `EPS_Profile.sccp` alias, so both scripts now retain the requested `.sccp`
   filename alongside the native XML. A `.scaf` copy is **not** emitted: the
   R2024b allocation loader rejects that extension. The supported native
   `EPS_Functional_to_Hardware.mldatx` opens in Allocation Editor. Scripts and
   `run_all.m` output messages use the supported format. The two package READMEs
   were intentionally not modified; their existing `.scaf` instructions should
   be updated separately if they are to document this R2024b package.

## Exercise-folder reorganization

Both packages now contain `Exercise_01_Requirements` through
`Exercise_07_Allocation`. Inputs, scripts and generated outputs are grouped with
their corresponding exercise. Root `scripts/run_all.m` orchestrates the sequence
and copies the functional model checkpoint forward between Exercises 4–7.
Completed screenshots are in the matching exercise's `screenshots` subfolder.
The Student and Completed package READMEs were updated to document this layout.

Screenshots are retained as delivered files in these folders:

- `EPS_SystemComposer_Completed/Exercise_02_Context/screenshots/`
- `EPS_SystemComposer_Completed/Exercise_04_Functional/screenshots/`
- `EPS_SystemComposer_Completed/Exercise_05_Stereotypes/screenshots/`
- `EPS_SystemComposer_Completed/Exercise_06_Variants/screenshots/`
- `EPS_SystemComposer_Completed/Exercise_07_Allocation/screenshots/`

The root backup recording script was updated to point to the reorganized assets.
The artifacts remain architectural teaching models; successful script execution
is not behavioral validation.
