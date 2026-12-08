function report = verify_eps()
%VERIFY_EPS Inspect saved native artifacts and actual persisted trace links.
% Structural verification only: no behavioral requirement is claimed tested.
root = fileparts(mfilename('fullpath'));
addpath(root,fullfile(root,'scripts'));
s = eps_catalog();
out = fullfile(root,'artifacts');
old = pwd; restore = onCleanup(@() cd(old)); cd(out);
dictionary = systemcomposer.openDictionary(s.dictionary);
assert(numel(getInterfaceNames(dictionary)) == size(s.interfaces,1), ...
    'EPS:DictionaryCount','Unexpected dictionary interface count.');
for k = 1:size(s.interfaces,1)
    intf = getInterface(dictionary,s.interfaces{k,1});
    fields = [s.interfaces{k,2}; {
        "Valid","boolean","",""; "Timestamp","double","s",""; "Sequence","uint32","",""}];
    assert(numel(intf.Elements) == size(fields,1),'EPS:Fields','Interface fields changed.');
    for j = 1:size(fields,1)
        e = getElement(intf,fields{j,1});
        assert(~isempty(e) && strcmp(e.Type.DataType,fields{j,2}) && ...
            strcmp(e.Type.Units,fields{j,3}) && strcmp(e.Type.Dimensions,'1'), ...
            'EPS:FieldType','Contract field changed: %s.%s.',s.interfaces{k,1},fields{j,1});
    end
end
models = cell(1,3);
portCount = 0; connectorCount = 0;
for k = 1:3
    models{k} = systemcomposer.loadModel(s.models(k));
    assert(strcmp(get_param(s.models(k),'DataDictionary'),s.dictionary), ...
        'EPS:Dictionary','Architecture does not share the EPS dictionary.');
    [np,nc] = inspectArchitecture(models{k}.Architecture,dictionary,k ~= 1);
    portCount = portCount + np; connectorCount = connectorCount + nc;
end
assert(numel(models{1}.Architecture.Components) == 7,'EPS:Context','Expected EPS plus six actors.');
eps = models{1}.lookup('Path','EPS_Context/EPS');
for k = 1:size(s.boundary,1)
    b = s.boundary(k,:);
    ports = {getPort(eps,b{1}),getPort(models{2}.Architecture,b{1}), ...
        getPort(models{3}.Architecture,b{1})};
    for j = 1:3
        assert(~isempty(ports{j}) && startsWith(lower(string(ports{j}.Direction)),b{2}) && ...
            strcmp(ports{j}.InterfaceName,b{3}), ...
            'EPS:BoundaryParity','Boundary mismatch: %s.',b{1});
    end
end
assert(numel(eps.Ports) == size(s.boundary,1),'EPS:BoundaryCount','Unexpected EPS context port.');
assert(numel(models{2}.Architecture.Ports) == size(s.boundary,1) && ...
    numel(models{3}.Architecture.Ports) == size(s.boundary,1), ...
    'EPS:BoundaryCount','Unexpected refinement boundary port.');
rs = slreq.load(s.requirements);
reqs = find(rs,'Type','Requirement');
assert(numel(reqs) == size(s.req,1),'EPS:RequirementCount','Unexpected requirements count.');
for file = s.linkFiles
    assert(isfile(file),'EPS:MissingLinks','Missing persisted link set: %s.',file);
    slreq.load(file);
end
reqIDs = string(s.req(:,1));
functionPaths = "EPS_Functional/" + string(s.functions(:,1));
logicalPaths = listComponents(models{3}.Architecture,"EPS_Logical");
RF = false(numel(reqIDs),numel(functionPaths));
FL = false(numel(functionPaths),numel(logicalPaths));
derivations = strings(0,2);
linkCount = 0;
sets = slreq.find('Type','LinkSet');
for k = 1:numel(sets)
    [~,stem] = fileparts(sets(k).Artifact);
    if ~ismember(string(stem),["EPS_Requirements","EPS_Functional","EPS_Logical"]), continue; end
    links = getLinks(sets(k));
    for j = 1:numel(links)
        link = links(j);
        assert(isResolved(link),'EPS:BrokenLink','Unresolved native link.');
        src = endpointName(source(link)); dst = endpointName(destination(link));
        switch string(link.Type)
            case "Implement"
                ri = find(reqIDs == dst); fi = find(functionPaths == src);
                assert(isscalar(ri) && isscalar(fi),'EPS:UnexpectedImplement','Unexpected implementation endpoint.');
                assert(~RF(ri,fi),'EPS:DuplicateLink','Duplicate requirement allocation.');
                RF(ri,fi) = true;
            case "Refine"
                fi = find(functionPaths == dst); li = find(logicalPaths == src);
                assert(isscalar(fi) && isscalar(li),'EPS:UnexpectedRefine','Unexpected logical refinement endpoint.');
                assert(~FL(fi,li),'EPS:DuplicateLink','Duplicate function allocation.');
                FL(fi,li) = true;
            case "Derive"
                derivations(end+1,:) = [src,dst]; %#ok<AGROW>
            otherwise
                error('EPS:UnexpectedLink','Unexpected link type %s.',link.Type);
        end
        linkCount = linkCount+1;
    end
end
for k = 1:numel(reqIDs)
    req = find(rs,'Id',reqIDs(k));
    assert(~isempty(req) && ~isempty(req.Rationale) && ~isempty(req.Description), ...
        'EPS:RequirementMetadata','Missing statement metadata.');
    assert(contains(string(getAttribute(req,'LifecycleStatus')),'Draft') && ...
        ~isempty(getAttribute(req,'VerificationMethod')) && ...
        ~isempty(getAttribute(req,'VerificationProcedure')), ...
        'EPS:VerificationMetadata','Missing draft or verification metadata.');
    expected = ismember(string(s.functions(:,1)),split(s.req{k,9},','));
    assert(isequal(RF(k,:),expected'),'EPS:RequirementAllocation','Allocation differs for %s.',reqIDs(k));
    if s.req{k,2} ~= ""
        assert(any(derivations(:,1) == reqIDs(k) & derivations(:,2) == s.req{k,2}), ...
            'EPS:Derivation','Missing parent derivation for %s.',reqIDs(k));
    end
end
assert(size(derivations,1) == sum(string(s.req(:,2)) ~= ""), ...
    'EPS:DerivationCount','Unexpected derivation links.');
% Exact logical allocation expectations, including responsibility groupings.
expectedFL = false(size(FL));
for k = 1:size(s.functions,1)
    row = s.functions(k,:);
    expectedFL(k,logicalPaths == "EPS_Logical/"+row{3}) = true;
    expectedFL(k,logicalPaths == "EPS_Logical/"+row{3}+"/"+row{4}) = true;
end
for k = 1:size(s.extraLogical,1)
    row = s.extraLogical(k,:);
    fi = string(s.functions(:,1)) == row{3};
    expectedFL(fi,logicalPaths == "EPS_Logical/"+row{1}+"/"+row{2}) = true;
end
assert(isequal(FL,expectedFL),'EPS:LogicalAllocation','Logical refinement allocations differ from catalog.');
assert(all(any(RF,2)) && all(any(RF,1)),'EPS:OrphanRequirement','Orphan requirements or unjustified functions.');
assert(all(any(FL,2)) && all(any(FL,1)),'EPS:OrphanFunction','Unallocated functions or unjustified logical elements.');
RL = double(RF)*double(FL) > 0;
assert(all(any(RL,2)) && all(any(RL,1)),'EPS:BrokenChain','Incomplete RFL path.');
% Exports are computed from real slreq links, not assumed from the catalog.
writeMatrix(fullfile(out,'matrix_requirements_functions.csv'),reqIDs,string(s.functions(:,1)),RF);
writeMatrix(fullfile(out,'matrix_functions_logical.csv'),string(s.functions(:,1)),logicalPaths,FL);
writeMatrix(fullfile(out,'matrix_requirements_logical.csv'),reqIDs,logicalPaths,RL);
chains = strings(0,3);
for r = 1:numel(reqIDs)
    for f = find(RF(r,:))
        for l = find(FL(f,:))
            chains(end+1,:) = [reqIDs(r),functionPaths(f),logicalPaths(l)]; %#ok<AGROW>
        end
    end
end
writetable(array2table(chains,'VariableNames',{'RequirementID','Function','LogicalElement'}), ...
    fullfile(out,'trace_chains.csv'));
writetable(cell2table(s.req,'VariableNames',{'ID','ParentID','Level','Category', ...
    'Statement','Rationale','VerificationMethod','VerificationProcedure','AllocatedFunctions'}), ...
    fullfile(out,'requirements_catalog.csv'));
report = struct('MATLABVersion',version,'RequirementCount',numel(reqIDs), ...
    'FunctionCount',numel(functionPaths),'LogicalElementCount',numel(logicalPaths), ...
    'InterfaceCount',size(s.interfaces,1),'TypedPortCount',portCount, ...
    'ConnectorCount',connectorCount,'NativeLinkCount',linkCount, ...
    'RFLChainCount',size(chains,1),'OrphanRequirements',0,'UnallocatedFunctions',0, ...
    'UnjustifiedLogicalElements',0,'StructuralChecksPassed',true, ...
    'BehavioralRequirementsTested',false);
fid = fopen(fullfile(out,'verification_report.json'),'w');
assert(fid >= 0,'EPS:Report','Cannot create report.');
closer = onCleanup(@() fclose(fid));
fprintf(fid,'%s\n',jsonencode(report,'PrettyPrint',true));
disp(report);
end

function [np,nc] = inspectArchitecture(a,d,recurse)
np = 0; nc = numel(a.Connectors);
if recurse
    for k = 1:numel(a.Ports)
        checkPort(a.Ports(k),d); np = np+1;
    end
end
for k = 1:numel(a.Components)
    c = a.Components(k);
    for j = 1:numel(c.Ports)
        checkPort(c.Ports(j),d); np = np+1;
    end
    if recurse && ~isempty(c.Architecture.Components)
        [p,n] = inspectArchitecture(c.Architecture,d,true);
        np = np+p; nc = nc+n;
    end
end
for k = 1:numel(a.Connectors)
    c = a.Connectors(k);
    assert(strcmp(c.SourcePort.InterfaceName,c.DestinationPort.InterfaceName), ...
        'EPS:ConnectorType','Connector type mismatch.');
end
end

function checkPort(p,d)
assert(~isempty(p.InterfaceName) && ~isempty(p.Interface), ...
    'EPS:UntypedPort','Untyped port %s.',p.Name);
assert(p.Connected,'EPS:DisconnectedPort','Disconnected port %s.',p.Name);
canonical = getInterface(d,p.InterfaceName);
assert(~isempty(canonical) && strcmp(p.Interface.UUID,canonical.UUID), ...
    'EPS:InterfaceIdentity','Port does not reference the canonical shared interface.');
end

function names = listComponents(a,prefix)
names = strings(1,0);
for k = 1:numel(a.Components)
    c = a.Components(k); path = prefix+"/"+c.Name;
    names(end+1) = path; %#ok<AGROW>
    names = [names,listComponents(c.Architecture,path)]; %#ok<AGROW>
end
end

function value = endpointName(info)
obj = slreq.structToObj(info);
if isa(obj,'slreq.Requirement') || isa(obj,'slreq.Reference')
    value = string(obj.Id);
elseif isnumeric(obj)
    value = string(getfullname(obj));
elseif ischar(obj) || isstring(obj)
    value = string(obj);
    if ~contains(value,'/') && contains(value,':')
        value = string(Simulink.ID.getFullName(value));
    end
elseif isprop(obj,'SimulinkHandle')
    value = string(getfullname(obj.SimulinkHandle));
else
    error('EPS:EndpointType','Unsupported native link endpoint type %s.',class(obj));
end
end

function writeMatrix(file,rowNames,colNames,values)
% Preserve full logical paths as column labels rather than mangling names.
writecell([{'ID'},cellstr(colNames(:)');cellstr(rowNames(:)),num2cell(double(values))],file);
end