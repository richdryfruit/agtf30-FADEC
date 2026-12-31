homeR=pwd;addpath(homeR,fullfile(homeR,'../Qualification'));Config
addpath(fullfile(root,'Sensitivity/LPC42'))
tmp=fullfile(tempdir,"abl"+worker);if ~isfolder(tmp),mkdir(tmp);end
cd(tmp);mdl='AGTF30_C42_G36';addLogs(mdl)
sid=@(n)getfullname(Simulink.ID.getHandle([mdl ':' num2str(n)]));
for n=[1204 1209 1220 1229 1233 1235 1236]
 ph=get_param(sid(n),'PortHandles');set_param(ph.Outport(1),'DataLogging','on','DataLoggingNameMode','Custom','DataLoggingName',sprintf('A%d',n));
end
orig=get_param(sid(1236),'Expr');lut=get_param(sid(1220),'Table');assert(contains(lut,'0.575'));
g=worker-7;wt=ismember(g,[3 4]);ff=ismember(g,[2 4]);
if ~wt,set_param(sid(1236),'Expr','1+0*u');end
if ~ff,set_param(sid(1220),'Table','MWS.In.WfIC+0*C2_Wf');end

cfg.t=[0 10 20 20.1 40 40.1 60];cfg.PLA=[60 60 60 64 64 60 60];loss=0;onset=20;
for j=[1 6 28 54]
 load(fullfile(homeR,"trim"+j+".mat"),'MWS','cond')
 file=fullfile(homeR,"B"+j+"_"+g+".mat");if isfile(file),continue,end
 disp(file);captureA
end
