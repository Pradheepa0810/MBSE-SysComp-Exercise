function ex05_variants()
%EX05_VARIANTS  Exercise 5 - Variant Management (STUDENT VERSION, ~80% complete)
%
% Requires: MATLAB R2024b (or later) with Simulink and System Composer installed.
% Prerequisite: EPS_Functional.slx from Exercise_04_Stereotypes must be copied
% into this exercise folder. The package-level run_all.m does this automatically.
% The Exercise 4 DeliverAssistTorque gap may remain as authored by the student.
%
% API validation: makeVariant/addChoice/setActiveChoice were run end-to-end
% in MATLAB R2024b Update 9. If using another release and a call has a
% signature difference, use the Profile/Variant UI steps described below.
%
% WHAT THIS SCRIPT BUILDS
%   A new top-level component "ActuationMechanism" in EPS_Functional,
%   representing the physical actuation variation point for EPS (column-type
%   vs rack-type, per requirement R-014). It is converted to a VARIANT
%   COMPONENT with:
%     - Choice 1 "ColumnEPS_Actuation": fully built, set as the ACTIVE choice
%     - Choice 2 "RackEPS_Actuation": added as an EMPTY placeholder choice
%
% YOUR LIVE TASK IN CLASS (the remaining ~20%)
%   Build out the internal content of "RackEPS_Actuation" (e.g. add a child
%   component "RackActuatorControl" and a second child
%   "RackPositionFeedback"), then demonstrate switching the active choice:
%       setActiveChoice(variantComp,"RackEPS_Actuation");
%       save(model);
%   Reopen the canvas and show the audience that the diagram now displays
%   the Rack content instead of the Column content.

assert(~isempty(which('systemcomposer.createModel')), ...
    'System Composer is required to run this script.');
assert(isfile('EPS_Functional.slx'), ...
    'Copy the prior EPS_Functional.slx checkpoint here, or run the package-level run_all.m.');

if bdIsLoaded('EPS_Functional'), close_system('EPS_Functional',0); end
model = systemcomposer.loadModel(fullfile(pwd,'EPS_Functional.slx'));
arch  = model.Architecture;

%% Add the "ColumnEPS_Actuation" component with a small amount of internal content
col = addComponent(arch,"ColumnEPS_Actuation");
col.Position = [1400 60 1650 200];
addPort(col.Architecture,'AuthorizedAssist','in');
addPort(col.Architecture,'MechanicalAssist','out');
child = addComponent(col.Architecture,"ColumnActuatorControl");
addPort(child.Architecture,'AuthorizedAssist','in');
addPort(child.Architecture,'MechanicalAssist','out');
connect(col.Architecture,[],child);
connect(col.Architecture,child,[]);
set_param(col.SimulinkHandle,'Description','Column-type EPS actuation (steering-column-mounted motor/gearbox).');

% Tie it into the rest of the architecture so it is not a dangling island:
limitAssist = lookup(model,Path='EPS_Functional/LimitAssistTorque');
connect(getPort(limitAssist,'AuthorizedAssist'), getPort(col,'AuthorizedAssist'));

%% Convert to a variant component with two choices
[variantComp, ~] = makeVariant(col);
variantComp.Name = "ActuationMechanism";
addChoice(variantComp,"RackEPS_Actuation");   % added empty - build it out live
setActiveChoice(variantComp,"ColumnEPS_Actuation");

Simulink.BlockDiagram.arrangeSystem(arch.SimulinkHandle,'FullLayout','true');
set_param('EPS_Functional','Description', ...
    'DRAFT overview-level functional architecture with ActuationMechanism variant point (Column active; Rack left empty for live build).');

save_system('EPS_Functional',[],'OverwriteIfChangedOnDisk',true);
open_system('EPS_Functional');
fprintf('ActuationMechanism variant point created (student/80%% version). Active choice: ColumnEPS_Actuation.\n');
fprintf('Build out RackEPS_Actuation live, then call setActiveChoice to switch.\n');
end
