function ex04_stereotypes_completed()
%EX04_STEREOTYPES_COMPLETED  Exercise 4 - Stereotypes on the Functional Architecture
%(COMPLETED / INSTRUCTOR REFERENCE, 100%)
%
% Requires: MATLAB R2024b (or later) with Simulink and System Composer installed.
% Prerequisite: EPS_Functional.slx from Exercise_03_Functional must be copied
% into this exercise folder. The package-level run_all.m does this automatically.
%
% This is the fully-stereotyped answer key for Exercise 4. All 10 top-level
% functions and the 3 ComputeAssistTorque subsystems carry stereotype
% property values (the student version leaves 5 top-level functions
% unstereotyped for the live session).

assert(~isempty(which('systemcomposer.createModel')), ...
    'System Composer is required to run this script.');
assert(isfile('EPS_Functional.slx'), ...
    'Copy the Exercise_03_Functional/EPS_Functional.slx checkpoint here, or run the package-level run_all.m.');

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

%% Apply + set values for ALL 10 top-level functions
funcNames = ["SenseDriverInput","SenseVehicleSpeed","AssessPowerAndThermal", ...
    "ManageOperatingMode","ComputeAssistTorque","LimitAssistTorque", ...
    "DeliverAssistTorque","MonitorSafety","CommunicateVehicleStatus","ManageDiagnostics"];
asil      = ["C","B","B","B","B","D","D","D","QM","QM"];
rateMs    = [5, 10, 20, 10, 5, 5, 1, 5, 50, 100];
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

save_system('EPS_Functional',[],'OverwriteIfChangedOnDisk',true);
open_system('EPS_Functional');
fprintf('EPS_Profile created and fully applied (completed/100%% reference).\n');
end
