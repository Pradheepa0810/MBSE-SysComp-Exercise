function ex03_functional_architecture_completed()
%EX03_FUNCTIONAL_ARCHITECTURE_COMPLETED  Exercise 3 - Functional Architecture + Subsystems
%(COMPLETED / INSTRUCTOR REFERENCE, 100%)
%
% Requires: MATLAB R2024b (or later) with Simulink and System Composer installed.
%
% This is the fully-decomposed answer key for Exercise 3. Both
% ComputeAssistTorque and DeliverAssistTorque are decomposed into
% subsystems (the student version leaves DeliverAssistTorque for the
% live session).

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

%% Decompose ComputeAssistTorque into subsystems
cat = comp("ComputeAssistTorque");
subNames = ["BaseAssistMap","ProfileSelection","ReturnToCenterShaping"];
for k = 1:numel(subNames)
    s = addComponent(cat.Architecture,subNames(k));
    s.Position = [60+280*(k-1), 60, 260+280*(k-1), 180];
end
bam = lookup(model,Path="EPS_Functional/ComputeAssistTorque/BaseAssistMap");
ps  = lookup(model,Path="EPS_Functional/ComputeAssistTorque/ProfileSelection");
rtc = lookup(model,Path="EPS_Functional/ComputeAssistTorque/ReturnToCenterShaping");
addPort(bam.Architecture,'DriverEstimate','in');
addPort(bam.Architecture,'VehicleEstimate','in');
addPort(bam.Architecture,'BaseAssist','out');
addPort(ps.Architecture,'OperatingMode','in');
addPort(ps.Architecture,'ProfileGain','out');
addPort(rtc.Architecture,'VehicleEstimate','in');
addPort(rtc.Architecture,'BaseAssist','in');
addPort(rtc.Architecture,'ProfileGain','in');
addPort(rtc.Architecture,'AssistDemand','out');

connect(cat.Architecture,[],[bam,ps,rtc],MultipleOutputConnectors=true);
connect(getPort(bam,'BaseAssist'), getPort(rtc,'BaseAssist'));
connect(getPort(ps,'ProfileGain'), getPort(rtc,'ProfileGain'));
connect(cat.Architecture,rtc,[]);
Simulink.BlockDiagram.arrangeSystem(cat.Architecture.SimulinkHandle,'FullLayout','true');
set_param(cat.SimulinkHandle,'Description', ...
    'Decomposed into BaseAssistMap / ProfileSelection / ReturnToCenterShaping.');

%% Decompose DeliverAssistTorque into subsystems (the Exercise-3 "live" answer)
dat = comp("DeliverAssistTorque");
subNames2 = ["TorqueCommandGeneration","ActuationInterfaceControl","DeliveryHealthFeedback"];
for k = 1:numel(subNames2)
    s = addComponent(dat.Architecture,subNames2(k));
    s.Position = [60+280*(k-1), 60, 260+280*(k-1), 180];
end
tcg = lookup(model,Path="EPS_Functional/DeliverAssistTorque/TorqueCommandGeneration");
aic = lookup(model,Path="EPS_Functional/DeliverAssistTorque/ActuationInterfaceControl");
dhf = lookup(model,Path="EPS_Functional/DeliverAssistTorque/DeliveryHealthFeedback");
addPort(tcg.Architecture,'AuthorizedAssist','in');
addPort(tcg.Architecture,'OperatingMode','in');
addPort(tcg.Architecture,'TorqueCommand','out');
addPort(aic.Architecture,'TorqueCommand','in');
addPort(aic.Architecture,'SafetyDecision','in');
addPort(aic.Architecture,'SteeringEffect','out');
addPort(aic.Architecture,'AssistFeedback','out');
addPort(dhf.Architecture,'TorqueCommand','in');
addPort(dhf.Architecture,'PowerConsumption','out');
addPort(dhf.Architecture,'HeatDissipation','out');
addPort(dhf.Architecture,'DeliveryStatus','out');

connect(dat.Architecture,[],[tcg,aic,dhf],MultipleOutputConnectors=true);
connect(getPort(tcg,'TorqueCommand'), getPort(aic,'TorqueCommand'));
connect(getPort(tcg,'TorqueCommand'), getPort(dhf,'TorqueCommand'));
connect(dat.Architecture,[aic,dhf],[]);
Simulink.BlockDiagram.arrangeSystem(dat.Architecture.SimulinkHandle,'FullLayout','true');
set_param(dat.SimulinkHandle,'Description', ...
    'Decomposed into TorqueCommandGeneration / ActuationInterfaceControl / DeliveryHealthFeedback.');

Simulink.BlockDiagram.arrangeSystem(arch.SimulinkHandle,'FullLayout','true');
set_param('EPS_Functional','Description', ...
    'DRAFT overview-level functional architecture. Both ComputeAssistTorque and DeliverAssistTorque decomposed (completed reference).');

save(model);
open_system('EPS_Functional');
fprintf('EPS_Functional built (completed/100%% reference).\n');
end
