function ex05_variants_completed()
%EX05_VARIANTS_COMPLETED  Exercise 5 - Variant Management (COMPLETED / INSTRUCTOR REFERENCE, 100%)
%
% Requires: MATLAB R2024b (or later) with Simulink and System Composer installed.
% Prerequisite: EPS_Functional.slx from Exercise_04_Stereotypes must be copied
% into this exercise folder. The package-level run_all.m does this automatically.
%
% API validation: makeVariant/addChoice/setActiveChoice were run end-to-end
% in MATLAB R2024b Update 9. If using another release and a call has a
% signature difference, use the Variant UI steps described below.
%
% This is the fully-built answer key for Exercise 5: both the
% "ColumnEPS_Actuation" and "RackEPS_Actuation" choices have internal
% content (the student version leaves RackEPS_Actuation empty for the
% live session).

assert(~isempty(which('systemcomposer.createModel')), ...
    'System Composer is required to run this script.');
assert(isfile('EPS_Functional.slx'), ...
    'Copy the prior EPS_Functional.slx checkpoint here, or run the package-level run_all.m.');

if bdIsLoaded('EPS_Functional'), close_system('EPS_Functional',0); end
model = systemcomposer.loadModel(fullfile(pwd,'EPS_Functional.slx'));
arch  = model.Architecture;

%% Add the "ColumnEPS_Actuation" component with internal content
col = addComponent(arch,"ColumnEPS_Actuation");
col.Position = [1400 60 1650 200];
addPort(col.Architecture,'AuthorizedAssist','in');
addPort(col.Architecture,'MechanicalAssist','out');
colChild = addComponent(col.Architecture,"ColumnActuatorControl");
addPort(colChild.Architecture,'AuthorizedAssist','in');
addPort(colChild.Architecture,'MechanicalAssist','out');
connect(col.Architecture,[],colChild);
connect(col.Architecture,colChild,[]);
set_param(col.SimulinkHandle,'Description','Column-type EPS actuation (steering-column-mounted motor/gearbox).');

limitAssist = lookup(model,Path='EPS_Functional/LimitAssistTorque');
connect(getPort(limitAssist,'AuthorizedAssist'), getPort(col,'AuthorizedAssist'));

%% Convert to a variant component with two choices
[variantComp, ~] = makeVariant(col);
variantComp.Name = "ActuationMechanism";
addChoice(variantComp,"RackEPS_Actuation");

%% Build out the Rack choice (the Exercise-5 "live" answer)
rack = lookup(model,Path='EPS_Functional/ActuationMechanism/RackEPS_Actuation');
addPort(rack.Architecture,'AuthorizedAssist','in');
addPort(rack.Architecture,'MechanicalAssist','out');
racCtrl = addComponent(rack.Architecture,"RackActuatorControl");
racFbk  = addComponent(rack.Architecture,"RackPositionFeedback");
addPort(racCtrl.Architecture,'AuthorizedAssist','in');
addPort(racCtrl.Architecture,'MechanicalAssist','out');
addPort(racFbk.Architecture,'MechanicalAssist','in');
addPort(racFbk.Architecture,'PositionStatus','out');
connect(rack.Architecture,[],racCtrl);
connect(getPort(racCtrl,'MechanicalAssist'), getPort(racFbk,'MechanicalAssist'));
connect(rack.Architecture,racCtrl,[]);
set_param(rack.SimulinkHandle,'Description','Rack-type EPS actuation (rack-mounted motor/belt drive, with position feedback).');

setActiveChoice(variantComp,"ColumnEPS_Actuation");

Simulink.BlockDiagram.arrangeSystem(arch.SimulinkHandle,'FullLayout','true');
set_param('EPS_Functional','Description', ...
    'DRAFT overview-level functional architecture with ActuationMechanism variant point (both Column and Rack fully built; Column active).');

save_system('EPS_Functional',[],'OverwriteIfChangedOnDisk',true);
open_system('EPS_Functional');
fprintf('ActuationMechanism variant point created (completed/100%% reference). Both choices built; active = ColumnEPS_Actuation.\n');
fprintf('To demonstrate switching: setActiveChoice(variantComp,"RackEPS_Actuation"); save(model);\n');
end
