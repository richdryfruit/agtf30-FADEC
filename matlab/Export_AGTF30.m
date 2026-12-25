% Export the current AGTF30 run. Run from MATLAB after simulation, before setup.
exportCurrentAGTF30(fileparts(mfilename('fullpath')));

function exportCurrentAGTF30(root)
names = evalin('base','who');
names = names(startsWith(names,'out_') | ismember(names,{'MWS','logsout','tout','Input','out'}));
raw = struct;
for k=1:numel(names)
    v=evalin('base',names{k});
    if strcmp(names{k},'out') && ~isa(v,'Simulink.SimulationOutput'), continue; end
    raw.(names{k})=v;
end
if ~isfield(raw,'out_Dyn') && ~isfield(raw,'out')
    error('No out_Dyn or SimulationOutput named out in the base workspace.')
end
folder=tempname(root);
mkdir(folder)
fprintf('Export folder: %s\n',folder)
save(fullfile(folder,'Run.mat'),'-struct','raw','-v7.3')
fid=fopen(fullfile(folder,'Configuration.txt'),'wt');
assert(fid>=0,'Cannot write configuration.')
guard=onCleanup(@() fclose(fid));
fprintf(fid,'Export time %s (local)\nMATLAB %s\n',char(datetime('now')),version);
products=ver;
for j=1:numel(products)
    fprintf(fid,'%s %s\n',products(j).Name,products(j).Version);
end
model='AGTF30SysDyn';
if bdIsLoaded(model)
    for key=["FileName","Dirty","Solver","SolverType","FixedStep","StartTime","StopTime","SimulationStatus"]
        fprintf(fid,'%s = %s\n',key,string(get_param(model,key)));
    end
end
if isfield(raw,'MWS') && isfield(raw.MWS,'In')
    config=raw.MWS.In;
    for key=string(fieldnames(config))'
        v=config.(key);
        if isnumeric(v) || islogical(v)
            fprintf(fid,'MWS.In.%s = %s\n',key,mat2str(v,17));
        end
    end
    if isfield(config,'t') && ~isempty(config.t)
        fprintf(fid,'MWS.In.t(end) = %.17g s\n',config.t(end));
    end
end
if isfield(raw,'Input') && isstruct(raw.Input) && isfield(raw.Input,'UseExcel')
    fprintf(fid,'Input.UseExcel = %s\n',mat2str(raw.Input.UseExcel));
end
clear guard
paths=strings(0,1); times={}; values={};
for key=string(fieldnames(raw))'
    if ~ismember(key,["MWS","Input"]), collect(raw.(key),key); end
end
assert(~isempty(paths),'Raw MAT saved. No scalar timeseries found. Inspect Run.mat.')
stats=cell(numel(paths),8);
for j=1:numel(paths)
    t=times{j}; y=values{j};
    stats(j,:)={paths(j),numel(t),t(1),t(end),y(1),y(end),NaN,NaN};
    if all(isfinite(y)), stats(j,7:8)={min(y),max(y)}; end
end
writecell([{'Signal','Samples','First_s','Last_s','First','Last','Min','Max'};stats],fullfile(folder,'Signals.csv'))
save(fullfile(folder,'Traces.mat'),'paths','times','values','-v7.3')
% Use one output source. Prefer a populated SimulationOutput container.
prefix="";
if any(startsWith(paths,"out.out_Dyn.")), prefix="out."; end
keys=["Fnet","Wfdmd","FanSM","LPCSM","HPCSM","T4","T45","N1ref","N1c","Wfact","WfReq","Limiter","PLA","FanRPM","HpcRPM","LptRPM"];
exact=["out_Dyn.eng.Perf.Fnet","out_Dyn.cntrl.Wfdmd","out_Dyn.eng.SM.SMFan","out_Dyn.eng.SM.SMLPC","out_Dyn.eng.SM.SMHPC","out_S4.Tt","out_S45.Tt","","","","","","","out_FANmp.Nmech","out_HPCmp.Nmech","out_LPTmp.Nmech"];
aliases={[],[],[],[],[],[],[],["Nc1Req","N1cReq"],"N1c","Wfact","WfReq",["ActiveLimit","RegNum"],"PLA",[],[],[]};
S=struct; mapping=strings(numel(keys),2);
source=startsWith(paths,prefix+"out_Dyn.") | startsWith(paths,prefix+"logsout.");
for j=1:numel(keys)
    idx=find(paths==prefix+exact(j));
    if exact(j)==""
        idx=find(source & ismember(lower(regexprep(paths,'^.*\.','')),lower(aliases{j})));
    end
    mapping(j,:)=[keys(j),"UNAVAILABLE OR AMBIGUOUS"];
    if numel(idx)~=1, continue; end
    t=times{idx}; y=values{idx};
    if any(~isfinite([t;y])) || any(diff(t)<=0)
        mapping(j,2)="INVALID TIME OR DATA"; continue
    end
    S.(keys(j))=[t y]; mapping(j,2)=paths(idx);
end
writematrix(["Role","Source";mapping],fullfile(folder,'Mapping.csv'))
disp(mapping)
rows=cell(0,4);
for key=string(fieldnames(S))'
    a=S.(key);
    [lo,i]=min(a(:,2)); [hi,h]=max(a(:,2));
    rows(end+1,:)={key,"full minimum",lo,a(i,1)};
    rows(end+1,:)={key,"full maximum",hi,a(h,1)};
    if key=="Limiter"
        edges=[1;find(diff(a(:,2))~=0)+1;size(a,1)];
        intervals=[a(edges(1:end-1),2),a(edges(1:end-1),1),a(edges(2:end),1),diff(a(edges,1))];
        writetable(array2table(intervals,'VariableNames',{'Code','Start_s','End_s','Duration_s'}),fullfile(folder,'LimitCodes.csv'))
    end
end
writeResults(folder,rows)
groups={["PLA","N1ref","N1c","Fnet"],["WfReq","Wfdmd","Wfact","Limiter"],["T4","T45","FanSM","LPCSM","HPCSM"],["FanRPM","HpcRPM","LptRPM"]};
for j=1:numel(groups)
    list=groups{j}; list=list(isfield(S,cellstr(list)));
    if isempty(list), continue; end
    try
        f=figure('Visible','off','Position',[50 50 1100 950]);
        tiledlayout(numel(list),1)
        for key=list
            a=S.(key); nexttile; plot(a(:,1),a(:,2)); grid on
            ylabel(key,'Interpreter','none'); xlabel('Time (s)')
        end
        exportgraphics(f,fullfile(folder,sprintf('Plot%d.png',j)),'Resolution',150)
        close(f)
    catch err
        warning('%s',err.message)
    end
end
fprintf('For one confirmed step only. Leave blank to skip. Use actual logged times.\n')
answer=inputdlg({'Start of steady pre-step window (s)','Command change (s)','Start of steady final window (s)','End of comparison (s)'},'Verified windows');
if ~isempty(answer)
    w=str2double(answer(:));
    if any(~isfinite(w)) || any(diff(w)<=0)
        warning('Invalid windows. Only full-run results saved.')
    else
        save(fullfile(folder,'Windows.mat'),'w')
        rows=measure(S,w,rows);
        writeResults(folder,rows)
    end
end
zipfile=[folder '.zip'];
zip(zipfile,{'*'},folder)
fprintf('Export ready: %s\n',zipfile)
    function collect(x,path)
        if isa(x,'timeseries') && isnumeric(x.Data) && isreal(x.Data) && ~isempty(x.Time) && numel(x.Time)==numel(x.Data)
            paths(end+1,1)=path;
            times{end+1}=double(x.Time(:)); values{end+1}=double(x.Data(:));
        elseif isstruct(x) && isscalar(x)
            for field=string(fieldnames(x))'
                collect(x.(field),path+"."+field)
            end
        elseif isa(x,'Simulink.SimulationOutput')
            for field=reshape(string(who(x)),1,[])
                collect(get(x,char(field)),path+"."+field)
            end
        elseif isa(x,'Simulink.SimulationData.Dataset')
            for n=1:numElements(x)
                item=getElement(x,n);
                if isa(item,'Simulink.SimulationData.Signal')
                    collect(item.Values,path+".item"+n+"."+string(item.Name))
                end
            end
        end
    end
end
function rows=measure(S,w,rows)
for j=1:4
    rows(end+1,:)={"Window","boundary "+j,w(j),w(j)};
end
for key=string(fieldnames(S))'
    a=S.(key); t=a(:,1); y=a(:,2);
    if t(1)>w(1) || t(end)<w(4), continue; end
    pre=t>=w(1)&t<w(2); post=t>=w(2)&t<=w(4); tail=t>=w(3)&t<=w(4);
    if nnz(pre)<2 || nnz(tail)<2, continue; end
    b=mean(y(pre)); c=mean(y(tail)); u=t(post); v=y(post);
    rows(end+1,:)={key,"initial mean",b,NaN};
    rows(end+1,:)={key,"final mean",c,NaN};
    [lo,i]=min(v); [hi,h]=max(v);
    rows(end+1,:)={key,"post minimum",lo,u(i)};
    rows(end+1,:)={key,"post maximum",hi,u(h)};
    if ismember(key,["Fnet","N1c"]) && c~=b
        z=(v-b)/(c-b);
        i=find(z>=0.1,1); h=find(z>=0.9,1);
        if ~isempty(i) && ~isempty(h)
            rows(end+1,:)={key,"10-90 rise or fall s",u(h)-u(i),NaN};
        end
        last=find(abs(z-1)>0.02,1,'last');
        if isempty(last), last=0; end
        if last<numel(u) && u(last+1)<=w(3)
            rows(end+1,:)={key,"2 percent settling s",u(last+1)-w(2),NaN};
        else
            rows(end+1,:)={key,"settling unconfirmed",NaN,NaN};
        end
        rows(end+1,:)={key,"overshoot percent",100*max(0,max(z)-1),NaN};
    elseif key=="Wfact"
        rows(end+1,:)={key,"fuel lbm",trapz(u,v),NaN};
        rows(end+1,:)={key,"integration start and end s",u(1),u(end)};
    end
end
if isfield(S,'N1ref') && isfield(S,'N1c') && isequal(S.N1ref(:,1),S.N1c(:,1))
    t=S.N1c(:,1); sel=t>=w(2)&t<=w(4);
    if t(1)>w(2) || t(end)<w(4) || nnz(sel)<2, return; end
    u=t(sel); e=S.N1ref(sel,2)-S.N1c(sel,2);
    if nnz(u>=w(3))<2, return; end
    rows(end+1,:)={"Error","integration start and end s",u(1),u(end)};
    rows(end+1,:)={"Error","final mean rpm",mean(e(u>=w(3))),NaN};
    rows(end+1,:)={"Error","IAE",trapz(u,abs(e)),NaN};
    rows(end+1,:)={"Error","ISE",trapz(u,e.^2),NaN};
    rows(end+1,:)={"Error","ITAE",trapz(u,(u-w(2)).*abs(e)),NaN};
end
end
function writeResults(folder,rows)
save(fullfile(folder,'Metrics.mat'),'rows')
fid=fopen(fullfile(folder,'Metrics.csv'),'wt');
guard=onCleanup(@() fclose(fid));
fprintf(fid,'Signal,Metric,Value,Time_s\n');
for j=1:size(rows,1)
    fprintf(fid,'%s,%s,%.17g,%.17g\n',rows{j,:});
end
end


