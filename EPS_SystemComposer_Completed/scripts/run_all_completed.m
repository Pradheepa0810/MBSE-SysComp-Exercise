function run_all()
%RUN_ALL Build the Completed EPS package with outputs grouped by exercise.
% Run from EPS_SystemComposer_Completed after: addpath('scripts'); run_all

packageRoot = fileparts(fileparts(mfilename('fullpath')));
startingFolder = pwd;
restoreFolder = onCleanup(@() cd(startingFolder)); %#ok<NASGU>

fprintf('--- Exercise 2: Context Diagram (completed) ---\n');
runExercise(packageRoot,'Exercise_02_Context','ex02_context_diagram');

fprintf('\n--- Exercise 3: Functional Architecture (completed) ---\n');
runExercise(packageRoot,'Exercise_03_Functional','ex03_functional_architecture');

% Copy each checkpoint forward so subsequent exercises refine a local copy
% rather than overwriting the earlier exercise's architecture artifact.
copyFiles(packageRoot,'Exercise_03_Functional','Exercise_04_Stereotypes', ...
    {'EPS_Functional.slx'});
fprintf('\n--- Exercise 4: Stereotypes (completed) ---\n');
runExercise(packageRoot,'Exercise_04_Stereotypes','ex04_stereotypes');

copyFiles(packageRoot,'Exercise_04_Stereotypes','Exercise_05_Variants', ...
    {'EPS_Functional.slx','EPS_Profile.xml','EPS_Profile.sccp'});
fprintf('\n--- Exercise 5: Variants (completed) ---\n');
runExercise(packageRoot,'Exercise_05_Variants','ex05_variants');

copyFiles(packageRoot,'Exercise_05_Variants','Exercise_06_Allocation', ...
    {'EPS_Functional.slx','EPS_Profile.xml','EPS_Profile.sccp'});
fprintf('\n--- Exercise 6: Allocation (completed) ---\n');
runExercise(packageRoot,'Exercise_06_Allocation','ex06_allocation');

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
