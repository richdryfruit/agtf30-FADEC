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
par=get_param(getfullname(Simulink.ID.getHandle([mdl ':1209'])),'Parent');
ip=find_system(par,'SearchDepth',1,'BlockType','Inport','Port','5');
p=get_param(ip{1},'PortHandles');
set_param(p.Outport(1),'DataLogging','on','DataLoggingNameMode','Custom','DataLoggingName','KiRaw')
r=sim(mdl,'ReturnWorkspaceOutputs','on','SignalLogging','on','SignalLoggingName','logsout');
ki=r.logsout.get('KiRaw').Values;
disp(size(ki.Data)); disp(ki.Data(1:6))
close_system(mdl,0)
load(fullfile(dest,'SweepData.mat'))
format long g
for h=1:6
 R=runs{h}; j=find(R.t>=20.10,1); ix=R.t>=20; tt=R.t(ix)-20; ee=R.e(ix);
 disp([h (R.I(j+1)-R.I(j))/(0.015*R.e(j)) trapz(tt,abs(ee)) max(abs(ee)) mean(R.y(R.t>=45)) R.e(end)])
end
compareRuns

