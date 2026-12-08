function ex02_context_diagram()
%EX02_CONTEXT_DIAGRAM  Exercise 2 - Context Diagram (STUDENT VERSION, ~80% complete)
%
% Requires: MATLAB R2024b (or later) with Simulink and System Composer installed.
%
% WHAT THIS SCRIPT BUILDS
%   A System Composer model "EPS_Context" with:
%     - One component "EPS" representing the system boundary
%     - Six actor components around it: Driver, VehicleDynamics, PowerSupplyNet,
%       VehicleNetwork, Environment, DiagnosticTool
%     - FOUR of those six actors are already wired to EPS with named ports:
%         Driver, VehicleDynamics, PowerSupplyNet, VehicleNetwork
%     - TWO actors are placed on the canvas but deliberately left UNCONNECTED:
%         Environment, DiagnosticTool
%   This reflects requirements R-006, R-007, R-008, R-011, R-012, R-015 from
%   EPS_Customer_Requirements.xlsx.
%
% YOUR LIVE TASK IN CLASS (the remaining ~20%)
%   With the instructor, add the two missing exchanges so the context diagram
%   matches the pattern already shown for the other four actors:
%     1. On "EPS", add port "AmbientTemperature" (in)  <-> Environment
%        On "EPS", add port "HeatDissipation"    (out) <-> Environment
%     2. On "EPS", add port "DiagnosticRequest"  (in)  <-> DiagnosticTool
%        On "EPS", add port "DiagnosticResponse" (out) <-> DiagnosticTool
%   Use the System Composer canvas (drag a port from the component boundary)
%   or the Command Window, e.g.:
%
%       model  = systemcomposer.loadModel('EPS_Context');
%       arch   = model.Architecture;
%       eps    = lookup(model,Path='EPS_Context/EPS');
%       env    = lookup(model,Path='EPS_Context/Environment');
%       addPort(eps.Architecture,'AmbientTemperature','in');
%       addPort(env.Architecture,'AmbientTemperature','out');
%       connect(getPort(env,'AmbientTemperature'),getPort(eps,'AmbientTemperature'));
%       % ... repeat for HeatDissipation (EPS->Environment) and the
%       % DiagnosticTool pair (DiagnosticRequest in, DiagnosticResponse out)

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

% --- Six actors around the boundary (all placed; only four wired below) ---
actorNames = ["Driver","VehicleDynamics","PowerSupplyNet","VehicleNetwork","Environment","DiagnosticTool"];
for k = 1:numel(actorNames)
    actor = addComponent(arch,actorNames(k));
    col = mod(k-1,3); row = floor((k-1)/3);
    actor.Position = [80+420*col, 60+620*row, 340+420*col, 220+620*row];
end

% --- Helper: wire one actor <-> EPS with an inbound and an outbound port ---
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

% --- Environment and DiagnosticTool are intentionally left unconnected here ---
% (R-009, R-010, R-011, R-015 -> add these live, see header comment above)

Simulink.BlockDiagram.arrangeSystem(arch.SimulinkHandle,'FullLayout','true');
set_param('EPS_Context','Description', ...
    'DRAFT overview-level context diagram. 4 of 6 actors wired; Environment and DiagnosticTool left for live completion.');

save(model);
open_system('EPS_Context');
fprintf('EPS_Context built (student/80%% version). Open System Composer canvas to finish Environment and DiagnosticTool.\n');
end
