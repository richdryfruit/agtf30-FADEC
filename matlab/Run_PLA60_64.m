% Run as a script from a fresh MATLAB session with the saved C1/C2 models.
dest = fileparts(mfilename('fullpath'));
src = getenv('AGTF30_ROOT');
models = ["AGTF30SysDyn_C1","AGTF30SysDyn_C2"];
for name = [models,"AGTF30_eng","AGTF30SysSS"]
    assert(~bdIsLoaded(name),'Start a fresh session before running this comparison.')
end
addpath(genpath(getenv('TMATS_LIBRARY')))
addpath(src)
lookup = fullfile(dest,'C2_SLS.mat');
if ~isfile(lookup), lookup=fullfile(src,'C2_Data','C2_SLS.mat'); end
if ~isfile(lookup), lookup=fullfile(src,'slprj','C2_Data','C2_SLS.mat'); end
load(lookup,'C2_N1c','C2_Wf')
cfg = struct('UseExcel',0,'LoadBus',1,'ICPoint','auto','Alt',0,'MN',0,'dT',0,...
    'N1ManEn',0,'WfManEn',0,'VBVManEn',0,'VAFNManEn',0);
cfg.t = [0 10 20 20.1 50];
cfg.PLA = [60 60 60 64 64];
previous = pwd;
cd(src)
try
    MWS = AGTF30.setup_simulation(cfg);
catch problem
    cd(previous)
    rethrow(problem)
end
cd(previous)
assert(abs(MWS.In.WfIC-C2_Wf(PLAindex(C2_N1c,MWS.In.ssNc1)))<1e-6,'Check initial trim.')
initial = MWS;
results=struct;
for model=models
    MWS=initial;
    load_system(model)
    controller=getfullname(Simulink.ID.getHandle([char(model) ':1193']));
    ports=get_param(controller,'PortHandles');
    set_param(ports.Outport(1),'DataLogging','on','DataLoggingNameMode','Custom','DataLoggingName','SpeedRequestFuel')
    runData=sim(model,'ReturnWorkspaceOutputs','on','SignalLogging','on','SignalLoggingName','logsout');
    close_system(model,0)
    a=runData.out_Dyn;
    req=runData.logsout.get('SpeedRequestFuel').Values;
    sel=a.cntrl.RegNum;
    demand=a.cntrl.Wfdmd;
    thrust=a.eng.Perf.Fnet;
    t=sel.Time(:);
    assert(isequal(t,req.Time(:),demand.Time(:),thrust.Time(:),a.in.PLA.Time(:)))
    r=table(t,a.in.PLA.Data(:),a.cntrl.N1cReq.Data(:),req.Data(:),demand.Data(:),sel.Data(:),thrust.Data(:),...
        'VariableNames',{'Time_s','PLA','N1cReq','Request','Demand','Code','Thrust_lbf'});
    assert(all(isfinite(r{:,:}),'all') && all(diff(t)>0))
    id=char(extractAfter(model,'Dyn_'));
    results.(id)=r;
    fprintf('%s: time and selector code at each change\n',id)
    disp(r([true;diff(r.Code)~=0],:))
    fprintf('Max mismatch %.12g, samples with nonzero code after 20 s: %d\n',max(abs(r.Request-r.Demand)),nnz(r.Code(t>=20)))
    writetable(r,fullfile(dest,[id '_PLA60_64.csv']))
end
save(fullfile(dest,'PLA60_64.mat'),'results','cfg','initial','C2_N1c','C2_Wf')
f=figure('Color','w','Position',[100 100 1100 1050]);
tiledlayout(4,1)
nexttile
plot(results.C1.Time_s,results.C1.Thrust_lbf,results.C2.Time_s,results.C2.Thrust_lbf,'LineWidth',1.7)
ylabel('Thrust (lbf)')
title('PLA 60 to 64   |   Net thrust')
legend('C1','C2','Location','southeast')
grid on
xlim([19 28])
for id=["C1","C2"]
    r=results.(id);
    nexttile
    plot(r.Time_s,r.Request,'LineWidth',2)
    hold on
    plot(r.Time_s,r.Demand,'--','LineWidth',1.3)
    ylabel('Fuel (lbm/s)')
    title(id+"   |   Fuel request and selected demand")
    legend('Request','Selected demand','Location','southeast')
    grid on
    xlim([19 28])
end
nexttile
stairs(results.C1.Time_s,results.C1.Code,'LineWidth',2)
hold on
stairs(results.C2.Time_s,results.C2.Code,'--','LineWidth',1.5)
xlim([19 28])
grid on
ylabel('RegNum')
xlabel('Simulation time (s)')
legend('C1','C2')
title('Selector history   |   0 = speed controller, 1-7 = limiter')
for ax=reshape(findall(f,'Type','axes'),1,[]), ax.Toolbar.Visible='off'; end
exportgraphics(f,fullfile(dest,'PLA60_64.png'),'Resolution',140)
function idx=PLAindex(n,target)
[gap,idx]=min(abs(n-target));
assert(gap<1e-5)
end


