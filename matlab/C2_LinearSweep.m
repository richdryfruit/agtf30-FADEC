dest=fileparts(mfilename('fullpath'));
src=getenv('AGTF30_ROOT');
addpath(src)
addpath(genpath(getenv('TMATS_LIBRARY')))
load(fullfile(src,'SimSetup','Eng_Bus.mat'))
load(fullfile(dest,'PLA60_64.mat'),'initial','C2_N1c','C2_Wf','results')
MWS=initial;
mdl='AGTF30SysDyn_C2';
assert(~bdIsLoaded(mdl))
load_system(mdl)
ports=get_param(getfullname(Simulink.ID.getHandle([mdl ':1203'])),'PortHandles');
set_param(ports.Outport(1),'DataLogging','on','DataLoggingNameMode','Custom','DataLoggingName','SpeedError')
% Two Ki factors are multiplied downstream. sqrt(beta) on each gives beta overall. Run from a fresh session. Changes exist only in memory.
try
par=get_param(getfullname(Simulink.ID.getHandle([mdl ':1209'])),'Parent');
scales={'alpha_P','beta_I'};
for n=1:2
    ip=find_system(par,'SearchDepth',1,'BlockType','Inport','Port',num2str(n+3));
    assert(numel(ip)==1)
    p=get_param(ip{1},'PortHandles');
    lineH=get_param(p.Outport(1),'Line');
    targets=get_param(lineH,'DstPortHandle');
    assert(all(targets>0))
    pos=get_param(ip{1},'Position');
    gainPath=[par '/' scales{n}];
    add_block('simulink/Math Operations/Gain',gainPath,'Gain','1','Position',pos+[45 0 45 0])
    g=get_param(gainPath,'PortHandles');
    delete_line(lineH)
    add_line(par,p.Outport(1),g.Inport(1),'autorouting','on')
    for dst=targets(:)'
        add_line(par,g.Outport(1),dst,'autorouting','on')
    end
end
alpha=ones(6,1); beta=[1;.75;.5;.25;.1;0];
Test=["C2-A";"C2-B";"C2-C";"C2-D";"C2-E";"C2-F"];
metrics=nan(6,6); runs=cell(6,1);
for h=1:6
    MWS=initial;
    set_param([par '/alpha_P'],'Gain',num2str(alpha(h)))
    set_param([par '/beta_I'],'Gain',sprintf('%.17g',sqrt(beta(h))))
    disp(Test(h))
    r=sim(mdl,'ReturnWorkspaceOutputs','on','SignalLogging','on','SignalLoggingName','logsout');
    a=r.out_Dyn; s=r.logsout.get('SpeedError').Values;
    t=s.Time(:); e=s.Data(:); y=a.eng.Perf.Fnet.Data(:);
    I=r.C2_I.Data(:); P=r.C2_P.Data(:); FF=r.C2_FF.Data(:);
    req=r.C2_Request.Data(:); demand=a.cntrl.Wfdmd.Data(:); code=a.cntrl.RegNum.Data(:);
    assert(isequal(t,results.C2.Time_s,a.eng.Perf.Fnet.Time(:),r.C2_I.Time(:),a.cntrl.RegNum.Time(:),a.cntrl.Wfdmd.Time(:),r.C2_Request.Time(:),r.C2_P.Time(:),r.C2_FF.Time(:)))
    assert(isequal(a.in.PLA.Data(:),results.C2.PLA))
    runs{h}=table(t,y,e,I,P,FF,req,demand,code);
    assert(all(isfinite(runs{h}{:,:}),'all'))
    if h==1, assert(isequal(y,results.C2.Thrust_lbf),'Baseline differs from saved C2.'); end
    if h==6, assert(all(I==0)); end
    b=mean(y(t>=15&t<20)); c=mean(y(t>=45)); assert(c>b)
    q=t>=20; x=(y(q)-b)/(c-b); tau=t(q)-20;
    rise=tau(find(x>=.9,1))-tau(find(x>=.1,1));
    last=find(abs(x-1)>.02,1,'last');
    settle=NaN;
    if isempty(last), settle=0; elseif last<numel(x), settle=tau(last+1); end
    metrics(h,:)=[100*max(0,max(x)-1),rise,settle,mean(e(t>=45)),max(I(q)),nnz(q & (code~=0 | req~=demand))];
    disp(metrics(h,:))
    save(fullfile(dest,'LinearSweepData.mat'),'runs','metrics','alpha','beta','Test')
end
close_system(mdl,0)
catch problem
    close_system(mdl,0)
    rethrow(problem)
end
summaryTable=[table(Test,alpha,beta) array2table(metrics,'VariableNames',{'Overshoot_pct','Rise_s','Settling_s','FinalError_rpm','PeakI_lbm_s','SelectorOrMismatchSamples'})];
disp(summaryTable)
writetable(summaryTable,fullfile(dest,'LinearSweepResults.csv'))
%% Plot saved runs (can also run this section alone)
dest=fileparts(mfilename('fullpath'));
load(fullfile(dest,'LinearSweepData.mat'),'runs','Test','beta','metrics')
f=figure('Color','w','Position',[60 60 1050 900]);
tiledlayout(3,1,'TileSpacing','compact')
fields={'y','I','e'};
labels={'Thrust (lbf)','Integral fuel (lbm/s)','Speed error (rpm)'};
for n=1:3
    nexttile
    hold on
    for h=1:6
        plot(runs{h}.t,runs{h}.(fields{n}),'LineWidth',1.6)
    end
    ylabel(labels{n})
    grid on
    xlim([19.8 30])
    if n==1
        title('PLA 60 to 64   |   Effective integral gain sensitivity')
        legend(Test+"   beta = "+string(beta),'Location','southeast','NumColumns',2)
        yline(mean(runs{1}.y(runs{1}.t>=45)),':','HandleVisibility','off')
    else
        yline(0,':')
    end
end
xlabel('Time (s)')
exportgraphics(f,fullfile(dest,'LinearSweep.png'),'Resolution',140)


