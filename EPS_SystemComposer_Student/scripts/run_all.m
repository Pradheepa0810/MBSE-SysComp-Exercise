function run_all()
%RUN_ALL Build the Student package with one generated output per exercise.
% Run from EPS_SystemComposer_Student after: addpath('scripts'); run_all

packageRoot = fileparts(fileparts(mfilename('fullpath')));
startingFolder = pwd;
restoreFolder = onCleanup(@() cd(startingFolder)); %#ok<NASGU>

fprintf('--- Exercise 2: Context Diagram (student) ---\n');
runExercise(packageRoot,'Exercise_02_Context','ex02_context_diagram');

fprintf('\n--- Exercise 4: Functional Architecture (student) ---\n');
runExercise(packageRoot,'Exercise_04_Functional','ex04_functional_architecture');

% Each exercise gets its own model file. Pass forward a copy of the prior
% exercise's model so later exercises refine the same architecture without
% overwriting the previous exercise's checkpoint.
copyFiles(packageRoot,'Exercise_04_Functional','Exercise_05_Stereotypes', ...
    {'EPS_Functional.slx'});
fprintf('\n--- Exercise 5: Stereotypes (student) ---\n');
runExercise(packageRoot,'Exercise_05_Stereotypes','ex05_stereotypes');

copyFiles(packageRoot,'Exercise_05_Stereotypes','Exercise_06_Variants', ...
    {'EPS_Functional.slx','EPS_Profile.xml','EPS_Profile.sccp'});
fprintf('\n--- Exercise 6: Variants (student) ---\n');
runExercise(packageRoot,'Exercise_06_Variants','ex06_variants');

copyFiles(packageRoot,'Exercise_06_Variants','Exercise_07_Allocation', ...
    {'EPS_Functional.slx','EPS_Profile.xml','EPS_Profile.sccp'});
fprintf('\n--- Exercise 7: Allocation (student) ---\n');
runExercise(packageRoot,'Exercise_07_Allocation','ex07_allocation');

fprintf('\nAll scripted exercises completed. Outputs are stored in their matching Exercise_XX folders.\n');
end

function runExercise(packageRoot,folderName,functionName)
exerciseFolder = fullfile(packageRoot,folderName);
scriptPath = fullfile(exerciseFolder,[functionName,'.m']);
assert(isfile(scriptPath),'EPS:MissingExerciseScript', ...
    'Exercise script not found: %s',scriptPath);
wasOnPath = any(strcmp(strsplit(path,pathsep),exerciseFolder));
addpath(exerciseFolder,'-begin');
oldFolder = pwd;
cd(exerciseFolder);
try
    eval(['clear ',functionName]);
    feval(functionName);
catch exception
    cd(oldFolder);
    if ~wasOnPath, rmpath(exerciseFolder); end
    rethrow(exception);
end
cd(oldFolder);
if ~wasOnPath, rmpath(exerciseFolder); end
end

function copyFiles(packageRoot,sourceFolder,destinationFolder,fileNames)
sourceRoot = fullfile(packageRoot,sourceFolder);
destinationRoot = fullfile(packageRoot,destinationFolder);
for k = 1:numel(fileNames)
    sourceFile = fullfile(sourceRoot,fileNames{k});
    assert(isfile(sourceFile),'EPS:MissingStageInput', ...
        'Required output from %s is missing: %s',sourceFolder,sourceFile);
    copyfile(sourceFile,fullfile(destinationRoot,fileNames{k}),'f');
end
end
