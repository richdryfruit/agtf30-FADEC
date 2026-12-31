homeR=pwd;addpath(homeR,fullfile(homeR,'../Qualification'));Config
addpath(fullfile(root,'Sensitivity/LPC42'))
tmp=fullfile(tempdir,"abl"+worker);if ~isfolder(tmp),mkdir(tmp);end
cd(tmp);mdl='AGTF30_C42_G36';addLogs(mdl)
sid=@(n)getfullname(Simulink.ID.getHandle([mdl ':' num2str(n)]));
for n=[1204 1209 1220 1229 1233 1235 1236]
 ph=get_param(sid(n),'PortHandles');set_param(ph.Outport(1),'DataLogging','on','DataLoggingNameMode','Custom','DataLoggingName',sprintf('A%d',n));
end
orig=get_param(sid(1236),'Expr');lut=get_param(sid(1220),'Table');assert(contains(lut,'0.575'));
g=worker;wt=ismember(g,[3 4]);ff=ismember(g,[2 4]);
if ~wt,set_param(sid(1236),'Expr','1+0*u');end
if ~ff,set_param(sid(1220),'Table','MWS.In.WfIC+0*C2_Wf');end
cond=[0 0 0];cfg.t=[0 10 20 20.1 50];
for i=cases
 k=i+8;if i==11||i==13,k=16;elseif i>=12,k=18;end
 if from(k)==60,MWS=initial;else,load(fullfile(root,"Trim"+from(k)+".mat"),'MWS');end
 MWS.In.PLA(1,4:end)=to(k);cfg.PLA=MWS.In.PLA(1,:);onset=starts(k);loss=frac(k)*initial.In.WfIC;
 if ismember(i,[11 12]),loss=0;elseif i>=13,onset=25;end
 file=fullfile(homeR,"A"+i+"_"+g+".mat");if isfile(file),continue,end
 disp(file);captureA
end
