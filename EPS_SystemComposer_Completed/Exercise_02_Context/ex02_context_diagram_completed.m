function ex02_context_diagram_completed()
%EX02_CONTEXT_DIAGRAM_COMPLETED  Exercise 2 - Context Diagram (COMPLETED / INSTRUCTOR REFERENCE, 100%)
%
% Requires: MATLAB R2024b (or later) with Simulink and System Composer installed.
%
% This is the fully-wired answer key for Exercise 2. The student version
% (same filename, in the Student package) builds four of six actors and
% leaves Environment and DiagnosticTool unconnected for the live session.
% This version wires all six actors, matching requirements R-001 through
% R-015 in EPS_Customer_Requirements.xlsx.

assert(~isempty(which('systemcomposer.createModel')), ...
    'System Composer is required to run this script.');

if bdIsLoaded('EPS_Context')
    close_system('EPS_Context',0);
end

model = systemcomposer.createModel('EPS_Context');
arch  = model.Architecture;

eps = addComponent(arch,'EPS');
eps.Position = [500 260 820 620];
set_param(eps.SimulinkHandle,'Description', ...
    'EPS system boundary (draft, overview level). Mechanical manual-steering path is assumed external.');

actorNames = ["Driver","VehicleDynamics","PowerSupplyNet","VehicleNetwork","Environment","DiagnosticTool"];
for k = 1:numel(actorNames)
    actor = addComponent(arch,actorNames(k));
    col = mod(k-1,3); row = floor((k-1)/3);
    actor.Position = [80+420*col, 60+620*row, 340+420*col, 220+620*row];
end

function wireActor(actorName, inPortName, outPortName)
    actor = lookup(model,Path="EPS_Context/"+actorName);
    addPort(eps.Architecture, inPortName, 'in');
    addPort(actor.Architecture, inPortName, 'out');
    connect(getPort(actor,inPortName), getPort(eps,inPortName));

    addPort(eps.Architecture, outPortName, 'out');
    addPort(actor.Architecture, outPortName, 'in');
    connect(getPort(eps,outPortName), getPort(actor,outPortName));
end

% 1) Driver: torque/angle demand in, assist feedback out  (R-001, R-003, R-012)
wireActor("Driver","DriverTorqueAngle","AssistFeedback");

% 2) VehicleDynamics: vehicle speed in, delivered steering effect out  (R-002)
wireActor("VehicleDynamics","VehicleSpeed","SteeringEffect");

% 3) PowerSupplyNet: supply voltage in, consumed power out  (R-006)
wireActor("PowerSupplyNet","PowerSupply","PowerConsumption");

% 4) VehicleNetwork: enable/profile command in, mode/fault status out (R-007, R-008, R-013)
wireActor("VehicleNetwork","NetworkCommand","NetworkStatus");

% 5) Environment: ambient temperature in, heat dissipation out (R-009, R-015)
wireActor("Environment","AmbientTemperature","HeatDissipation");

% 6) DiagnosticTool: service request in, service result out (R-011)
wireActor("DiagnosticTool","DiagnosticRequest","DiagnosticResponse");

Simulink.BlockDiagram.arrangeSystem(arch.SimulinkHandle,'FullLayout','true');
set_param('EPS_Context','Description', ...
    'DRAFT overview-level context diagram. All six actors wired (completed reference).');

save(model);
open_system('EPS_Context');
fprintf('EPS_Context built (completed/100%% reference).\n');
end
