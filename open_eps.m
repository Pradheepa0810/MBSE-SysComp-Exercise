function open_eps()
%OPEN_EPS Load native artifacts and show the requirements/function trace view.
root = fileparts(mfilename('fullpath'));
addpath(fullfile(root,'scripts'));
s = eps_catalog();
out = fullfile(root,'artifacts');
addpath(out);
for name = ["EPS_Context","EPS_Functional","EPS_Logical"]
    systemcomposer.loadModel(fullfile(out,name+".slx"));
end
slreq.load(fullfile(out,'EPS_Requirements.slreqx'));
for name = s.linkFiles
    slreq.load(fullfile(out,name));
end
open_system('EPS_Context');
slreq.open(fullfile(out,'EPS_Requirements.slreqx'));
opts = slreq.getTraceabilityMatrixOptions;
opts.leftArtifacts = {fullfile(out,'EPS_Requirements.slreqx')};
opts.topArtifacts = {fullfile(out,'EPS_Functional.slx')};
slreq.generateTraceabilityMatrix(opts);
end