# EPS System Composer Workshop — Completed Reference

This answer-key package follows the same six-exercise sequence as the Student package. **Exercise 3 is Functional Architecture**; the former Use Case exercise has been removed. Each exercise's model outputs, profiles, and screenshots are grouped in that exercise's folder. MATLAB `.m` source scripts remain local-only and are intentionally excluded from Git.

## Exercise sequence and key artifacts

1. [Requirements](../EPS_SystemComposer_Completed/Exercise_01_Requirements/): `EPS_Customer_Requirements_completed.xlsx`.
2. [Context](../EPS_SystemComposer_Completed/Exercise_02_Context/): `EPS_Context_completed.slx`.
3. [Functional Architecture](../EPS_SystemComposer_Completed/Exercise_03_Functional/): `EPS_Functional_03_completed.slx`.
4. [Stereotypes](../EPS_SystemComposer_Completed/Exercise_04_Stereotypes/): `EPS_Functional_04_completed.slx` and `profile_ex_04_completed.xml` (`.sccp` alias also provided).
5. [Variants](../EPS_SystemComposer_Completed/Exercise_05_Variants/): `EPS_Functional_05_completed.slx` with Column and Rack choices.
6. [Allocation](../EPS_SystemComposer_Completed/Exercise_06_Allocation/): `EPS_Functional_completed.slx`, `EPS_Hardware_completed.slx`, `profile_ex_06_completed.xml`, and `EPS_Functional_to_Hardware_completed.mldatx`.

All model and profile artifacts beneath this package use the `_completed` suffix. SLX checkpoint names follow the upstream repository convention. Legacy source entry points remain local-only; `.m` files are intentionally excluded from Git.

Every model-based exercise has its own uniquely named profile: `profile_ex_02_completed`, `profile_ex_03_completed`, `profile_ex_04_completed`, `profile_ex_05_completed`, and `profile_ex_06_completed`. Each stereotype has a distinct, non-grey component-header color for visual identification. The Exercise 6 profile is applied to both the functional and hardware models. Profiles are saved as `.xml` with a `.sccp` compatibility alias. Stereotypes classify architecture elements; they do not imply executable behavior or validation. ASIL values remain illustrative, not an ASIL determination.

## Regenerate

Use MATLAB R2024b or later with Simulink and System Composer to inspect the prebuilt models and profiles. The MATLAB `.m` authoring scripts are local-only and are not tracked in Git. The requirements spreadsheet is a manual review artifact, and the allocation set uses `.mldatx` in R2024b.

## Scope

These are architectural teaching references, not executable steering behavior or behavioral verification. Stereotype ASIL values are illustrative placeholders, not an ASIL determination. Hardware allocation expresses responsibility and does not establish hardware feasibility.
