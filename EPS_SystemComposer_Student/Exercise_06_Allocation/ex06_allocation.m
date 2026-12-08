function ex06_allocation()
%EX06_ALLOCATION  Exercise 6 - Allocation Between Two Models (STUDENT VERSION, ~80% complete)
%
% Requires: MATLAB R2024b (or later) with Simulink and System Composer installed.
% Prerequisite: EPS_Functional.slx from Exercise_05_Variants must be present in
% this folder. The package-level scripts/run_all.m copies it here automatically.
%
% API validation: createAllocationSet/getScenario/allocate/save were run
% end-to-end in MATLAB R2024b Update 9. The generated allocation file is
% .mldatx in this release; open it in the Allocation Editor.
%
% WHAT THIS SCRIPT BUILDS
%   TWO independent models:
%     1. EPS_Functional.slx      (source - refined in prior exercise folders)
%     2. EPS_Hardware.slx        (target - a NEW, separate architecture model
%        with 5 hardware/ECU components): EPS_ECU, TorqueAngleSensorModule,
%        MotorPositionSensorModule, PowerStageModule, VehicleBusTransceiver
%   ...and an ALLOCATION SET "EPS_Functional_to_Hardware" linking the two
%   models, with 8 of the 10 functional allocations already made:
%     SenseDriverInput        -> TorqueAngleSensorModule
%     SenseVehicleSpeed       -> EPS_ECU
%     AssessPowerAndThermal   -> EPS_ECU
%     ManageOperatingMode     -> EPS_ECU
%     ComputeAssistTorque     -> EPS_ECU
%     LimitAssistTorque       -> EPS_ECU
%     MonitorSafety           -> EPS_ECU
%     CommunicateVehicleStatus-> VehicleBusTransceiver
%   Note EPS_ECU already receives SIX allocations (a many-to-one example).
%
% YOUR LIVE TASK IN CLASS (the remaining ~20%)
%   Using the Allocation Editor (open it with the command below), allocate
%   the two remaining functions:
%     ManageDiagnostics  -> VehicleBusTransceiver        (one-to-one)
%     DeliverAssistTorque-> PowerStageModule AND MotorPositionSensorModule
%                           (one-to-MANY - allocate it to both, to show that
%                           a single function can be realized by more than
%                           one hardware element)
%   To open the editor on the allocation set built by this script:
%       systemcomposer.allocation.open('EPS_Functional_to_Hardware.mldatx')
%   Or do it from the Command Window:
%       allocSet = systemcomposer.allocation.load('EPS_Functional_to_Hardware.mldatx');
%       scenario = getScenario(allocSet,"Scenario 1");
%       src = systemcomposer.loadModel('EPS_Functional');
%       tgt = systemcomposer.loadModel('EPS_Hardware');
%       allocate(scenario, lookup(src,Path='EPS_Functional/ManageDiagnostics'), ...
%                           lookup(tgt,Path='EPS_Hardware/VehicleBusTransceiver'));
%       save(allocSet);

assert(~isempty(which('systemcomposer.createModel')), ...
    'System Composer is required to run this script.');
assert(isfile('EPS_Functional.slx'), ...
    'Copy the Exercise_06_Variants/EPS_Functional.slx checkpoint here, or run scripts/run_all.m from the package root.');

%% Open the source model checkpoint from Exercise 6
if bdIsLoaded('EPS_Functional'), close_system('EPS_Functional',0); end
sourceModel = systemcomposer.loadModel(fullfile(pwd,'EPS_Functional.slx'));

%% Build the target model: EPS_Hardware (new, independent model)
if bdIsLoaded('EPS_Hardware'), close_system('EPS_Hardware',0); end
targetModel = systemcomposer.createModel('EPS_Hardware');
hwArch = targetModel.Architecture;

hwNames = ["EPS_ECU","TorqueAngleSensorModule","MotorPositionSensorModule", ...
    "PowerStageModule","VehicleBusTransceiver"];
hwDesc = [
    "Main electronic control unit: hosts sensing fusion, mode arbitration, assist computation and safety monitoring software."
    "Torque and angle sensing hardware mounted at the steering column."
    "Motor rotor position sensing hardware."
    "Power electronics / motor driver stage that delivers mechanical assist."
    "Vehicle network transceiver (CAN/bus physical and data-link hardware)."];
for k = 1:numel(hwNames)
    c = addComponent(hwArch,hwNames(k));
    c.Position = [60+320*mod(k-1,3), 60+260*floor((k-1)/3), 300+320*mod(k-1,3), 220+260*floor((k-1)/3)];
    set_param(c.SimulinkHandle,'Description',hwDesc(k));
end
Simulink.BlockDiagram.arrangeSystem(hwArch.SimulinkHandle,'FullLayout','true');
set_param('EPS_Hardware','Description', ...
    'DRAFT overview-level EPS hardware/ECU architecture, used as the allocation target for EPS_Functional.');
save(targetModel);
open_system('EPS_Hardware');

%% Create the allocation set between the two models
allocFile = 'EPS_Functional_to_Hardware';
existingSet = systemcomposer.allocation.AllocationSet.find(allocFile);
if ~isempty(existingSet), close(existingSet,true); end
uniqueToken = strrep(char(java.util.UUID.randomUUID()),'-','');
buildName = [allocFile '_' uniqueToken(1:24)];
existingSet = systemcomposer.allocation.AllocationSet.find(buildName);
if ~isempty(existingSet), close(existingSet,true); end
if isfile([buildName '.mldatx']), delete([buildName '.mldatx']); end
if isfile([allocFile '.mldatx']), delete([allocFile '.mldatx']); end
allocSet = systemcomposer.allocation.createAllocationSet(buildName, sourceModel, targetModel);
scenario = getScenario(allocSet,"Scenario 1");

function f = func(name)
    f = lookup(sourceModel,Path="EPS_Functional/"+name);
end
function h = hw(name)
    h = lookup(targetModel,Path="EPS_Hardware/"+name);
end

allocate(scenario, func("SenseDriverInput"),         hw("TorqueAngleSensorModule"));
allocate(scenario, func("SenseVehicleSpeed"),        hw("EPS_ECU"));
allocate(scenario, func("AssessPowerAndThermal"),    hw("EPS_ECU"));
allocate(scenario, func("ManageOperatingMode"),      hw("EPS_ECU"));
allocate(scenario, func("ComputeAssistTorque"),      hw("EPS_ECU"));
allocate(scenario, func("LimitAssistTorque"),        hw("EPS_ECU"));
allocate(scenario, func("MonitorSafety"),            hw("EPS_ECU"));
allocate(scenario, func("CommunicateVehicleStatus"), hw("VehicleBusTransceiver"));

% ManageDiagnostics and DeliverAssistTorque are intentionally left
% UNALLOCATED here - see header comment for the live task.

% AllocationSet.save uses its creation-time name/path. A package-unique
% temporary name prevents a parallel package set redirecting this save.
save(allocSet);
movefile([buildName '.mldatx'],[allocFile '.mldatx'],'f');
% Loading the renamed native file restores the canonical artifact name.
allocSet.Name = allocFile;
assert(isfile([allocFile '.mldatx']),'EPS:MissingAllocationSet', ...
    'R2024b did not create %s.mldatx.',allocFile);
fprintf('EPS_Hardware built and 8 of 10 functions allocated (student/80%% version).\n');
fprintf('Open the Allocation Editor to allocate ManageDiagnostics and DeliverAssistTorque live:\n');
fprintf('  systemcomposer.allocation.open(''%s.mldatx'')\n', allocFile);
end
