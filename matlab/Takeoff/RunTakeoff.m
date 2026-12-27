here=fileparts(mfilename('fullpath'));
src=getenv('AGTF30_ROOT');
addpath(src,here); addpath(fileparts(here))
addpath(genpath(getenv('TMATS_LIBRARY')))
load(fullfile(src,'SimSetup','Eng_Bus.mat'))
load(fullfile(here,'C2_SLS.mat'),'C2_N1c','C2_Wf')
base=load(fullfile(here,'../Takeoff/Start40.mat'),'MWS','out_Dyn');
initial=base.MWS; disp(initial.In.PLA);disp(initial.Cntrl.Limit_En)
for key=string(fieldnames(base.out_Dyn))'
 disp(key);disp(strjoin(fieldnames(base.out_Dyn.(key)),','))
end
HalfErrorRPM=57.1; RefTau=.685; ResidualWeight=1;
models={'AGTF30SysDyn_C1','AGTF30SysDyn_C2','AGTF30_C2_IS','AGTF30_C2_RM'};
ids=["C1","C2","IS","RM"];
assert(~any(cellfun(@bdIsLoaded,models)))
for h=1:4
 mdl=models{h};MWS=initial;disp(mdl);load_system(mdl)
 try
 tags={'SpeedError','Request','Integral'};
 for sid=[1203 1193 1209]
 p=get_param(getfullname(Simulink.ID.getHandle([mdl ':' num2str(sid)])),'PortHandles');
 set_param(p.Outport(1),'DataLogging','on','DataLoggingNameMode','Custom','DataLoggingName',tags{find([1203 1193 1209]==sid)})
 end
 r=sim(mdl,'ReturnWorkspaceOutputs','on','SignalLogging','on','SignalLoggingName','logsout');
 close_system(mdl,0)
 catch problem
 close_system(mdl,0);rethrow(problem)
 end
 save(fullfile(here,ids(h)+".mat"),'r')
 y=r.out_Dyn.eng.Perf.Fnet.Data(:);t=r.out_Dyn.eng.Perf.Fnet.Time(:);
 disp([mean(y(t>=15&t<20)) mean(y(t>=45)) max(y) y(find(t<=25,1,'last'))])
 if h==1,disp(isequal(y,base.out_Dyn.eng.Perf.Fnet.Data(:)));end
end
