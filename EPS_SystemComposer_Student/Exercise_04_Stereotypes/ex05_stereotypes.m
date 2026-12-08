function ex05_stereotypes()
%EX05_STEREOTYPES  Exercise 5 - Stereotypes on the Functional Architecture
%(STUDENT VERSION, ~80% complete)
%
% Requires: MATLAB R2024b (or later) with Simulink and System Composer installed.
% Prerequisite: EPS_Functional.slx from Exercise_04_Functional must be copied
% into this exercise folder. The package-level run_all.m does this automatically.
%
% WHAT THIS SCRIPT BUILDS
%   A profile "EPS_Profile" with two stereotypes:
%     SoftwareFunction  (applies to the 10 top-level functions)
%       properties: ASIL_Level (QM/A/B/C/D), ExecutionRate_ms
%     SoftwareSubsystem (applies to decomposed child subsystems)
%       properties: ASIL_Level, Owner, EstimatedEffort_PersonDays
%   The profile is applied to EPS_Functional, and the stereotypes are then
%   applied WITH property values to:
%     - 5 of the 10 top-level functions (SenseDriverInput, SenseVehicleSpeed,
%       AssessPowerAndThermal, ManageOperatingMode, ComputeAssistTorque)
%     - the 3 subsystems inside ComputeAssistTorque
%
% YOUR LIVE TASK IN CLASS (the remaining ~20%)
%   Apply the "SoftwareFunction" stereotype (with ASIL_Level and
%   ExecutionRate_ms values of your own choosing, informed by the
%   requirements) to the five remaining top-level functions:
%     LimitAssistTorque, DeliverAssistTorque, MonitorSafety,
%     CommunicateVehicleStatus, ManageDiagnostics
%   Use the Profile Editor / canvas Properties pane, or the Command Window:
%       model = systemcomposer.loadModel('EPS_Functional');
%       arch  = model.Architecture;
%       c = lookup(model,Path='EPS_Functional/MonitorSafety');
%       applyStereotype(c,'EPS_Profile.SoftwareFunction');
%       setProperty(c,'EPS_Profile.SoftwareFunction.ASIL_Level',"'D'");
%       setProperty(c,'EPS_Profile.SoftwareFunction.ExecutionRate_ms','5');
%       save(model);

assert(~isempty(which('systemcomposer.createModel')), ...
    'System Composer is required to run this script.');
assert(isfile('EPS_Functional.slx'), ...
    'Copy the Exercise_04_Functional/EPS_Functional.slx checkpoint here, or run the package-level run_all.m.');

if bdIsLoaded('EPS_Functional'), close_system('EPS_Functional',0); end
model = systemcomposer.loadModel(fullfile(pwd,'EPS_Functional.slx'));
arch  = model.Architecture;

%% Define the profile and its two stereotypes
existingProfile = systemcomposer.profile.Profile.find("EPS_Profile");
if ~isempty(existingProfile), close(existingProfile,true); end
if isfile('EPS_Profile.xml'), delete('EPS_Profile.xml'); end
if isfile('EPS_Profile.sccp'), delete('EPS_Profile.sccp'); end
profile = systemcomposer.profile.Profile.createProfile("EPS_Profile");

swFunc = addStereotype(profile,"SoftwareFunction",AppliesTo="Component");
addProperty(swFunc,"ASIL_Level",Type="string",DefaultValue="'QM'");
addProperty(swFunc,"ExecutionRate_ms",Type="double",DefaultValue="10");

swSub = addStereotype(profile,"SoftwareSubsystem",AppliesTo="Component");
addProperty(swSub,"ASIL_Level",Type="string",DefaultValue="'QM'");
addProperty(swSub,"Owner",Type="string",DefaultValue="'Controls Team'");
addProperty(swSub,"EstimatedEffort_PersonDays",Type="double",DefaultValue="5");

save(profile,pwd);
assert(isfile('EPS_Profile.xml'),'EPS:MissingProfile','R2024b did not create EPS_Profile.xml.');
% Profile.save uses .xml in R2024b. Keep the workshop's legacy filename as a
% byte-identical XML alias; Profile.load accepts this alias in R2024b.
copyfile('EPS_Profile.xml','EPS_Profile.sccp','f');
model.applyProfile("EPS_Profile");

function c = comp(path)
    c = lookup(model,Path="EPS_Functional/"+path);
end

%% Apply + set values for 5 of 10 top-level functions
funcNames = ["SenseDriverInput","SenseVehicleSpeed","AssessPowerAndThermal","ManageOperatingMode","ComputeAssistTorque"];
asil      = ["C","B","B","B","B"];
rateMs    = [5, 10, 20, 10, 5];
for k = 1:numel(funcNames)
    c = comp(funcNames(k));
    applyStereotype(c,'EPS_Profile.SoftwareFunction');
    setProperty(c,'EPS_Profile.SoftwareFunction.ASIL_Level', sprintf("'%s'",asil(k)));
    setProperty(c,'EPS_Profile.SoftwareFunction.ExecutionRate_ms', num2str(rateMs(k)));
end

%% Apply + set values for the 3 ComputeAssistTorque subsystems
subNames  = ["BaseAssistMap","ProfileSelection","ReturnToCenterShaping"];
subAsil   = ["B","QM","B"];
subOwner  = ["Controls Team","Controls Team","Controls Team"];
subEffort = [15, 5, 10];
for k = 1:numel(subNames)
    c = comp("ComputeAssistTorque/"+subNames(k));
    applyStereotype(c,'EPS_Profile.SoftwareSubsystem');
    setProperty(c,'EPS_Profile.SoftwareSubsystem.ASIL_Level', sprintf("'%s'",subAsil(k)));
    setProperty(c,'EPS_Profile.SoftwareSubsystem.Owner', sprintf("'%s'",subOwner(k)));
    setProperty(c,'EPS_Profile.SoftwareSubsystem.EstimatedEffort_PersonDays', num2str(subEffort(k)));
end

% LimitAssistTorque, DeliverAssistTorque, MonitorSafety, CommunicateVehicleStatus,
% ManageDiagnostics are intentionally left WITHOUT the stereotype applied -
% see header comment for the live task.

save_system('EPS_Functional',[],'OverwriteIfChangedOnDisk',true);
open_system('EPS_Functional');
fprintf('EPS_Profile created and partially applied (student/80%% version).\n');
fprintf('Select a stereotyped component and check the Property Inspector to see the values.\n');
end
