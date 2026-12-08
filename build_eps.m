function report = build_eps()
%BUILD_EPS Regenerate the draft EPS context, requirements and RFL package.
% Only the explicitly owned generated artifacts are replaced. No other loaded
% models/requirements are cleared. Do not edit generated artifacts in place.
root = fileparts(mfilename('fullpath'));
addpath(root,fullfile(root,'scripts'));
s = eps_catalog();
assert(~isempty(which('systemcomposer.createModel')), 'EPS:MissingProduct', ...
    'System Composer is required.');
assert(~isempty(which('slreq.new')), 'EPS:MissingProduct', ...
    'Requirements Toolbox is required; no text fallback is permitted.');
out = fullfile(root,'artifacts');
if ~isfolder(out), mkdir(out); end
old = pwd;
restore = onCleanup(@() cd(old));
cd(out);
% Fail safely rather than discard unsaved user changes to owned models.
for name = s.models
    if bdIsLoaded(name)
        assert(strcmp(get_param(name,'Dirty'),'off'), 'EPS:UnsavedModel', ...
            'Save or close modified model %s before regeneration.',name);
        close_system(name,0);
    end
end
loaded = slreq.find('Type','ReqSet');
loadedLinks = slreq.find('Type','LinkSet');
hasOwned = false;
allOwned = true;
for k = 1:numel(loaded)
    if strcmp(loaded(k).Name,'EPS_Requirements')
        assert(~loaded(k).Dirty,'EPS:UnsavedRequirements', ...
            'Save modified EPS requirements before regeneration.');
        hasOwned = true;
    else
        allOwned = false;
    end
end
for k = 1:numel(loadedLinks)
    [~,stem] = fileparts(loadedLinks(k).Artifact);
    if ismember(string(stem),["EPS_Requirements","EPS_Functional","EPS_Logical"])
        assert(~loadedLinks(k).Dirty,'EPS:UnsavedLinks','Save modified EPS links before regeneration.');
        hasOwned = true;
    else
        allOwned = false;
    end
end
if hasOwned
    assert(allOwned,'EPS:OtherRequirements', ...
        'Close unrelated requirement/link sets before regenerating an already loaded EPS package.');
    slreq.clear; % Guard above ensures no unrelated requirements are cleared.
end
if isfile(s.dictionary)
    dd = Simulink.data.dictionary.open(s.dictionary);
    assert(~dd.HasUnsavedChanges,'EPS:UnsavedDictionary','Save or discard EPS dictionary changes before rebuilding.');
    close(dd);
end
% Only generated files with these exact names may be overwritten.
owned = [s.models + ".slx", s.models + ".slmx", ...
    s.requirements, "EPS_Requirements.slmx", s.linkFiles];
for name = owned
    if isfile(name), delete(name); end
end
% Shared dictionary is deliberately outside each model, not copied per view.
if isfile(s.dictionary)
    dictionary = systemcomposer.openDictionary(s.dictionary);
    names = getInterfaceNames(dictionary);
    for k = 1:numel(names), removeInterface(dictionary,names{k}); end
else
    dictionary = systemcomposer.createDictionary(s.dictionary);
end
for k = 1:size(s.interfaces,1)
    intf = addInterface(dictionary,s.interfaces{k,1});
    fields = [s.interfaces{k,2}; {
        "Valid","boolean","","Producer validity; consumers also qualify freshness and plausibility";
        "Timestamp","double","s","Source sample time on agreed monotonic vehicle timebase";
        "Sequence","uint32","","Strictly advancing within an awake session; reset/wrap requires new session"}];
    for j = 1:size(fields,1)
        element = addElement(intf,fields{j,1});
        createOwnedType(element,'DataType',fields{j,2},'Dimensions','1', ...
            'Units',fields{j,3});
        setDescription(element.Type,fields{j,4});
    end
end
save(dictionary);
% 1. Context/boundary; 2. use cases are the equivalent diagram in docs.
context = buildContext(s,dictionary);
save(context);
% 3. Requirements precede refinement models; links are added after all exist.
reqSet = buildRequirements(s);
save(reqSet);
% 4. Functional view; 5. logical view, with identical EPS boundary.
functional = buildArchitecture(s,dictionary,false);
save(functional);
logical = buildArchitecture(s,dictionary,true);
save(logical);
% 6. Native Requirements Toolbox links, with documented downstream->upstream
% semantics: Implement for function->requirement, Refine for logical->function.
buildTraceability(s,reqSet,functional,logical);
save(reqSet);
sets = slreq.find('Type','LinkSet');
for k = 1:numel(sets)
    [~,stem] = fileparts(sets(k).Artifact);
    if startsWith(string(stem),'EPS_'), save(sets(k)); end
end
report = verify_eps();
fprintf('EPS draft package generated in %s\n',out);
% Keep the delivered context visible; all three models remain loaded.
open_system('EPS_Context');
end

function m = buildContext(s,d)
m = systemcomposer.createModel('EPS_Context');
linkDictionary(m,s.dictionary);
a = m.Architecture;
eps = addComponent(a,'EPS');
eps.Position = [560 180 880 900];
set_param(eps.SimulinkHandle,'Description', ...
    'EPS system boundary. Assistance only; mechanical manual steering path remains external.');
actors = unique(string(s.boundary(:,4)),'stable');
for k = 1:numel(actors)
    actor = addComponent(a,actors(k));
    row = mod(k-1,3); col = floor((k-1)/3);
    actor.Position = [80+1000*col 180+280*row 350+1000*col 350+280*row];
end
for k = 1:size(s.boundary,1)
    b = s.boundary(k,:);
    p = ensurePort(eps.Architecture,b{1},b{2},b{3},d);
    actor = componentNamed(a,b{4});
    if b{2} == "in", direction = "out"; else, direction = "in"; end
    ensurePort(actor.Architecture,b{1},direction,b{3},d);
    if b{2} == "in"
        connect(getPort(actor,b{1}),getPort(eps,p.Name));
    else
        connect(getPort(eps,p.Name),getPort(actor,b{1}));
    end
end
set_param('EPS_Context','Description', ...
    'DRAFT context. Typed data contracts represent information, effort and energy exchanges; no physical implementation.');
end

function rs = buildRequirements(s)
rs = slreq.new('EPS_Requirements');
attributes = {'Level','Category','VerificationMethod','VerificationProcedure','LifecycleStatus'};
for k = 1:numel(attributes), addAttribute(rs,attributes{k},'Edit'); end
byID = containers.Map('KeyType','char','ValueType','any');
for k = 1:size(s.req,1)
    row = s.req(k,:);
    if row{2} == "", parent = rs; else, parent = byID(char(row{2})); end
    req = add(parent,'Id',row{1},'Summary',row{5}, ...
        'Description',"Draft architectural requirement. Acceptance: " + row{8});
    req.Type = 'Functional';
    req.Rationale = row{6};
    req.Keywords = {'draft','EPS','RFL',char(row{3}),char(row{4})};
    setAttribute(req,'Level',row{3});
    setAttribute(req,'Category',row{4});
    setAttribute(req,'VerificationMethod',row{7});
    setAttribute(req,'VerificationProcedure',row{8});
    setAttribute(req,'LifecycleStatus','Draft - vehicle approval required');
    byID(char(row{1})) = req;
end
for k = 1:size(s.req,1)
    if s.req{k,2} ~= ""
        lnk = slreq.createLink(byID(char(s.req{k,1})),byID(char(s.req{k,2})));
        lnk.Type = 'Derive';
        lnk.Rationale = 'Lower-level obligation derives from the parent behavioral need.';
    end
end
end

function m = buildArchitecture(s,d,isLogical)
if isLogical, name = 'EPS_Logical'; else, name = 'EPS_Functional'; end
m = systemcomposer.createModel(name);
linkDictionary(m,s.dictionary);
a = m.Architecture;
for k = 1:size(s.boundary,1)
    ensurePort(a,s.boundary{k,1},s.boundary{k,2},s.boundary{k,3},d);
end
if isLogical
    groups = unique(string(s.functions(:,3)),'stable');
    for k = 1:numel(groups)
        group = addComponent(a,groups(k));
        group.Position = [350+550*mod(k-1,2) 100+570*floor((k-1)/2) ...
            730+550*mod(k-1,2) 560+570*floor((k-1)/2)];
        set_param(group.SimulinkHandle,'Description', ...
            'Logical responsibility grouping; no hardware/software assignment.');
    end
end
for k = 1:size(s.functions,1)
    f = s.functions(k,:);
    if isLogical
        group = componentNamed(a,f{3});
        c = addComponent(group.Architecture,f{4});
    else
        c = addComponent(a,f{1});
    end
    set_param(c.SimulinkHandle,'Description',f{2});
end
if isLogical
    for k = 1:size(s.extraLogical,1)
        row = s.extraLogical(k,:);
        group = componentNamed(a,row{1});
        c = addComponent(group.Architecture,row{2});
        set_param(c.SimulinkHandle,'Description',row{4});
    end
end
% Track bridge connections to avoid duplicate connectors for fan-out sources.
bridges = containers.Map('KeyType','char','ValueType','logical');
for k = 1:size(s.flows,1)
    row = s.flows(k,:);
    [src,sg] = endpoint(a,s,row{1},row{2},true,isLogical);
    [dst,dg] = endpoint(a,s,row{3},row{4},false,isLogical);
    route(a,src,sg,row{2},dst,dg,row{4},row{5},d,bridges);
end
if isLogical
    group = componentNamed(a,'Acquisition');
    src = componentNamed(group.Architecture,'DriverObservation');
    dst = componentNamed(group.Architecture,'DriverValidation');
    route(a,src,group,"Observed",dst,group,"Observed","DriverEstimate",d,bridges);
    group = componentNamed(a,'Supervision');
    src = componentNamed(group.Architecture,'FaultSupervisor');
    dst = componentNamed(group.Architecture,'SafetyGate');
    route(a,src,group,"Assessment",dst,group,"Assessment","SafetyDecision",d,bridges);
end
if isLogical
    for k = 1:numel(a.Components)
        arrange(a.Components(k).Architecture);
    end
else
    arrange(a);
end
set_param(name,'Description', ...
    'DRAFT non-executable architecture. Feedback connectors are causal information contracts, not implemented control loops.');
end

function [c,g] = endpoint(a,s,key,port,isSource,isLogical)
g = [];
if key == "$", c = []; return; end
if ~isLogical, c = componentNamed(a,key); return; end
idx = find(string(s.functions(:,1)) == key,1);
g = componentNamed(a,s.functions{idx,3});
name = s.functions{idx,4};
if key == "SenseDriver" && ~isSource, name = "DriverObservation"; end
if key == "MonitorSafety"
    if ~isSource || port == "Health", name = "FaultSupervisor"; end
end
c = componentNamed(g.Architecture,name);
end

function route(a,src,sg,sp,dst,dg,dp,type,d,bridges)
% Lift endpoints to their lowest shared parent through typed group ports.
if isempty(src)
    from = ensurePort(a,sp,"in",type,d);
else
    ensurePort(src.Architecture,sp,"out",type,d);
    from = getPort(src,sp);
end
if isempty(dst)
    to = ensurePort(a,dp,"out",type,d);
else
    ensurePort(dst.Architecture,dp,"in",type,d);
    to = getPort(dst,dp);
end
sameGroup = ~isempty(sg) && ~isempty(dg) && sg == dg;
if ~isempty(sg) && ~sameGroup
    name = string(src.Name) + "_" + sp;
    inner = ensurePort(sg.Architecture,name,"out",type,d);
    key = char("S/" + sg.Name + "/" + name);
    if ~isKey(bridges,key), connect(from,inner); bridges(key) = true; end
    from = getPort(sg,name);
end
if ~isempty(dg) && ~sameGroup
    name = string(dst.Name) + "_" + dp;
    inner = ensurePort(dg.Architecture,name,"in",type,d);
    key = char("D/" + dg.Name + "/" + name);
    if ~isKey(bridges,key), connect(inner,to); bridges(key) = true; end
    to = getPort(dg,name);
end
connect(from,to);
end

function p = ensurePort(a,name,direction,type,d)
p = getPort(a,name);
if isempty(p)
    p = addPort(a,name,direction);
    setInterface(p,getInterface(d,type));
else
    actualDirection = lower(string(p.Direction));
    assert(startsWith(actualDirection,direction) && strcmp(p.InterfaceName,type), ...
        'EPS:PortConflict','Conflicting port %s.',name);
end
end

function c = componentNamed(a,name)
idx = find(strcmp({a.Components.Name},char(name)),1);
assert(~isempty(idx),'EPS:MissingComponent','Missing component %s.',name);
c = a.Components(idx);
end

function arrange(a)
% Layout only: this never compiles or introduces implementation blocks.
Simulink.BlockDiagram.arrangeSystem(a.SimulinkHandle,'FullLayout','true');
end

function buildTraceability(s,rs,f,l)
for k = 1:size(s.req,1)
    req = find(rs,'Id',s.req{k,1});
    names = split(s.req{k,9},',');
    for j = 1:numel(names)
        c = componentNamed(f.Architecture,names(j));
        link = slreq.createLink(c.SimulinkHandle,req);
        link.Type = 'Implement';
        link.Rationale = 'Function is responsible for this architectural obligation; not behavioral verification evidence.';
    end
end
for k = 1:size(s.functions,1)
    row = s.functions(k,:);
    fc = componentNamed(f.Architecture,row{1});
    group = componentNamed(l.Architecture,row{3});
    lc = componentNamed(group.Architecture,row{4});
    refine(lc,fc);
    refine(group,fc);
end
for k = 1:size(s.extraLogical,1)
    row = s.extraLogical(k,:);
    group = componentNamed(l.Architecture,row{1});
    refine(componentNamed(group.Architecture,row{2}), ...
        componentNamed(f.Architecture,row{3}));
end
end

function refine(logical,functional)
link = slreq.createLink(logical.SimulinkHandle,functional.SimulinkHandle);
link.Type = 'Refine';
link.Rationale = 'Logical responsibility realizes/refines the allocated function; no physical realization implied.';
end