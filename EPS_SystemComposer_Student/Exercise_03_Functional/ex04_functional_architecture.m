function ex04_functional_architecture()
%EX04_FUNCTIONAL_ARCHITECTURE  Exercise 4 - Functional Architecture + Subsystems
%(STUDENT VERSION, ~80% complete)
%
% Requires: MATLAB R2024b (or later) with Simulink and System Composer installed.
%
% WHAT THIS SCRIPT BUILDS
%   A System Composer model "EPS_Functional" with the same 12 boundary ports
%   as EPS_Context, and TEN top-level functions derived from the requirements:
%     SenseDriverInput, SenseVehicleSpeed, AssessPowerAndThermal,
%     ManageOperatingMode, ComputeAssistTorque, LimitAssistTorque,
%     DeliverAssistTorque, MonitorSafety, CommunicateVehicleStatus,
%     ManageDiagnostics
%   All ten functions and all information flows between them ARE built below
%   -- this top-level functional architecture is complete.
%
%   One function is already decomposed into subsystems as a worked example:
%     ComputeAssistTorque -> BaseAssistMap, ProfileSelection, ReturnToCenterShaping
%
% YOUR LIVE TASK IN CLASS (the remaining ~20%)
%   DeliverAssistTorque is left as a single, non-decomposed function. Using
%   the SAME pattern just shown for ComputeAssistTorque, decompose
%   DeliverAssistTorque into subsystems during the session, for example:
%     TorqueCommandGeneration   (in: AuthorizedAssist, OperatingMode)
%     ActuationInterfaceControl (in: TorqueCommand, SafetyDecision -> out: SteeringEffect, AssistFeedback)
%     DeliveryHealthFeedback    (in: TorqueCommand -> out: PowerConsumption, HeatDissipation, DeliveryStatus)
%   The completed reference package shows one worked solution for this.

assert(~isempty(which('systemcomposer.createModel')), ...
    'System Composer is required to run this script.');
if bdIsLoaded('EPS_Functional')
    close_system('EPS_Functional',0);
end

model = systemcomposer.createModel('EPS_Functional');
arch  = model.Architecture;

%% Boundary ports (same contract as EPS_Context)
boundary = {
    'DriverTorqueAngle','in'; 'AssistFeedback','out';
    'VehicleSpeed','in';      'SteeringEffect','out';
    'PowerSupply','in';       'PowerConsumption','out';
    'NetworkCommand','in';    'NetworkStatus','out';
    'AmbientTemperature','in';'HeatDissipation','out';
    'DiagnosticRequest','in'; 'DiagnosticResponse','out'};
for k = 1:size(boundary,1)
    addPort(arch,boundary{k,1},boundary{k,2});
end

%% Ten top-level functions
names = ["SenseDriverInput","SenseVehicleSpeed","AssessPowerAndThermal", ...
    "ManageOperatingMode","ComputeAssistTorque","LimitAssistTorque", ...
    "DeliverAssistTorque","MonitorSafety","CommunicateVehicleStatus","ManageDiagnostics"];
for k = 1:numel(names)
    f = addComponent(arch,names(k));
    f.Position = [60+300*mod(k-1,5), 60+300*floor((k-1)/5), 280+300*mod(k-1,5), 220+300*floor((k-1)/5)];
end

function c = comp(name)
    c = lookup(model,Path="EPS_Functional/"+name);
end
function addPorts(name, inNames, outNames)
    c = comp(name);
    for i = 1:numel(inNames),  addPort(c.Architecture,inNames(i), 'in');  end
    for i = 1:numel(outNames), addPort(c.Architecture,outNames(i),'out'); end
end

addPorts("SenseDriverInput",      "DriverTorqueAngle",                                   "DriverEstimate");
addPorts("SenseVehicleSpeed",     "VehicleSpeed",                                        "VehicleEstimate");
addPorts("AssessPowerAndThermal", ["PowerSupply","AmbientTemperature"],                  "ResourceEnvelope");
addPorts("ManageOperatingMode",   ["NetworkCommand","VehicleEstimate","ResourceEnvelope","SafetyDecision","DiagnosticState"], "OperatingMode");
addPorts("ComputeAssistTorque",   ["DriverEstimate","VehicleEstimate","OperatingMode"],  "AssistDemand");
addPorts("LimitAssistTorque",     ["AssistDemand","ResourceEnvelope","SafetyDecision","OperatingMode"], "AuthorizedAssist");
addPorts("DeliverAssistTorque",   ["AuthorizedAssist","SafetyDecision","OperatingMode"], ["AssistFeedback","SteeringEffect","PowerConsumption","HeatDissipation","DeliveryStatus"]);
addPorts("MonitorSafety",         ["DriverEstimate","VehicleEstimate","AuthorizedAssist","DeliveryStatus"], ["SafetyDecision","HealthReport"]);
addPorts("CommunicateVehicleStatus", ["NetworkCommand","HealthReport","DeliveryStatus"],  "NetworkStatus");
addPorts("ManageDiagnostics",     ["DiagnosticRequest","HealthReport"],                   ["DiagnosticResponse","DiagnosticState"]);

%% Information flows: {sourceOwner, sourcePort, destOwner, destPort}
% "$" denotes the EPS_Functional boundary (root architecture ports above).
flows = {
 "$","DriverTorqueAngle","SenseDriverInput","DriverTorqueAngle";
 "$","VehicleSpeed","SenseVehicleSpeed","VehicleSpeed";
 "$","PowerSupply","AssessPowerAndThermal","PowerSupply";
 "$","AmbientTemperature","AssessPowerAndThermal","AmbientTemperature";
 "$","NetworkCommand","ManageOperatingMode","NetworkCommand";
 "$","NetworkCommand","CommunicateVehicleStatus","NetworkCommand";
 "$","DiagnosticRequest","ManageDiagnostics","DiagnosticRequest";
 "SenseDriverInput","DriverEstimate","ComputeAssistTorque","DriverEstimate";
 "SenseDriverInput","DriverEstimate","MonitorSafety","DriverEstimate";
 "SenseVehicleSpeed","VehicleEstimate","ComputeAssistTorque","VehicleEstimate";
 "SenseVehicleSpeed","VehicleEstimate","ManageOperatingMode","VehicleEstimate";
 "SenseVehicleSpeed","VehicleEstimate","MonitorSafety","VehicleEstimate";
 "AssessPowerAndThermal","ResourceEnvelope","ManageOperatingMode","ResourceEnvelope";
 "AssessPowerAndThermal","ResourceEnvelope","LimitAssistTorque","ResourceEnvelope";
 "ManageDiagnostics","DiagnosticState","ManageOperatingMode","DiagnosticState";
 "ManageOperatingMode","OperatingMode","ComputeAssistTorque","OperatingMode";
 "ManageOperatingMode","OperatingMode","LimitAssistTorque","OperatingMode";
 "ManageOperatingMode","OperatingMode","DeliverAssistTorque","OperatingMode";
 "ComputeAssistTorque","AssistDemand","LimitAssistTorque","AssistDemand";
 "LimitAssistTorque","AuthorizedAssist","DeliverAssistTorque","AuthorizedAssist";
 "LimitAssistTorque","AuthorizedAssist","MonitorSafety","AuthorizedAssist";
 "MonitorSafety","SafetyDecision","ManageOperatingMode","SafetyDecision";
 "MonitorSafety","SafetyDecision","LimitAssistTorque","SafetyDecision";
 "MonitorSafety","SafetyDecision","DeliverAssistTorque","SafetyDecision";
 "MonitorSafety","HealthReport","ManageDiagnostics","HealthReport";
 "MonitorSafety","HealthReport","CommunicateVehicleStatus","HealthReport";
 "DeliverAssistTorque","DeliveryStatus","MonitorSafety","DeliveryStatus";
 "DeliverAssistTorque","DeliveryStatus","CommunicateVehicleStatus","DeliveryStatus";
 "DeliverAssistTorque","AssistFeedback","$","AssistFeedback";
 "DeliverAssistTorque","SteeringEffect","$","SteeringEffect";
 "DeliverAssistTorque","PowerConsumption","$","PowerConsumption";
 "DeliverAssistTorque","HeatDissipation","$","HeatDissipation";
 "CommunicateVehicleStatus","NetworkStatus","$","NetworkStatus";
 "ManageDiagnostics","DiagnosticResponse","$","DiagnosticResponse"};

for k = 1:size(flows,1)
    if flows{k,1} == "$", srcPort = getPort(arch,flows{k,2});
    else, srcPort = getPort(comp(flows{k,1}),flows{k,2}); end
    if flows{k,3} == "$", dstPort = getPort(arch,flows{k,4});
    else, dstPort = getPort(comp(flows{k,3}),flows{k,4}); end
    connect(srcPort,dstPort);
end

%% Worked example: decompose ComputeAssistTorque into subsystems
cat = comp("ComputeAssistTorque");
subNames = ["BaseAssistMap","ProfileSelection","ReturnToCenterShaping"];
for k = 1:numel(subNames)
    s = addComponent(cat.Architecture,subNames(k));
    s.Position = [60+280*(k-1), 60, 260+280*(k-1), 180];
end
addPort(lookup(model,Path="EPS_Functional/ComputeAssistTorque/BaseAssistMap").Architecture,'DriverEstimate','in');
addPort(lookup(model,Path="EPS_Functional/ComputeAssistTorque/BaseAssistMap").Architecture,'VehicleEstimate','in');
addPort(lookup(model,Path="EPS_Functional/ComputeAssistTorque/BaseAssistMap").Architecture,'BaseAssist','out');
addPort(lookup(model,Path="EPS_Functional/ComputeAssistTorque/ProfileSelection").Architecture,'OperatingMode','in');
addPort(lookup(model,Path="EPS_Functional/ComputeAssistTorque/ProfileSelection").Architecture,'ProfileGain','out');
addPort(lookup(model,Path="EPS_Functional/ComputeAssistTorque/ReturnToCenterShaping").Architecture,'VehicleEstimate','in');
addPort(lookup(model,Path="EPS_Functional/ComputeAssistTorque/ReturnToCenterShaping").Architecture,'BaseAssist','in');
addPort(lookup(model,Path="EPS_Functional/ComputeAssistTorque/ReturnToCenterShaping").Architecture,'ProfileGain','in');
addPort(lookup(model,Path="EPS_Functional/ComputeAssistTorque/ReturnToCenterShaping").Architecture,'AssistDemand','out');

bam = lookup(model,Path="EPS_Functional/ComputeAssistTorque/BaseAssistMap");
ps  = lookup(model,Path="EPS_Functional/ComputeAssistTorque/ProfileSelection");
rtc = lookup(model,Path="EPS_Functional/ComputeAssistTorque/ReturnToCenterShaping");

connect(cat.Architecture,[],[bam,ps,rtc],MultipleOutputConnectors=true);
connect(getPort(bam,'BaseAssist'), getPort(rtc,'BaseAssist'));
connect(getPort(ps,'ProfileGain'), getPort(rtc,'ProfileGain'));
connect(cat.Architecture,rtc,[]);
Simulink.BlockDiagram.arrangeSystem(cat.Architecture.SimulinkHandle,'FullLayout','true');
set_param(cat.SimulinkHandle,'Description', ...
    'Worked example: decomposed into BaseAssistMap / ProfileSelection / ReturnToCenterShaping.');

% DeliverAssistTorque is intentionally left NOT decomposed - see header comment.
dat = comp("DeliverAssistTorque");
set_param(dat.SimulinkHandle,'Description', ...
    'TODO (live, class exercise): decompose into subsystems using the pattern shown for ComputeAssistTorque.');

Simulink.BlockDiagram.arrangeSystem(arch.SimulinkHandle,'FullLayout','true');
set_param('EPS_Functional','Description', ...
    'DRAFT overview-level functional architecture. ComputeAssistTorque decomposed; DeliverAssistTorque left for live decomposition.');

save(model);
open_system('EPS_Functional');
fprintf('EPS_Functional built (student/80%% version). Decompose DeliverAssistTorque live.\n');
end
