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
r=sim(mdl,'ReturnWorkspaceOutputs','on','SignalLogging','on','SignalLoggingName','logsout');
save(fullfile(dest,'C2raw.mat'),'r')
disp(r.who)
a=r.out_Dyn;
s=r.logsout.get('SpeedError').Values;
t=s.Time(:); e=s.Data(:);
F=r.C2_FF.Data(:); P=r.C2_P.Data(:); I=r.C2_I.Data(:);
u=r.C2_Request.Data(:); y=a.eng.Perf.Fnet.Data(:);
assert(isequal(t,r.C2_FF.Time(:),r.C2_P.Time(:),r.C2_I.Time(:),r.C2_Request.Time(:),a.eng.Perf.Fnet.Time(:),results.C2.Time_s))
b=mean(y(t>=15&t<20)); c=mean(y(t>=45)); [pk,j]=max(y);
k=find(t>=20.1&e<=0,1); [~,m]=max(I);
T=table(t,F,P,I,u,e,y);
format long g
disp(T([find(t<20,1,'last') find(t>=20.1,1) m find(t>20&y>=c,1) k j end],:))
disp([b c pk 100*(pk-c)/(c-b) max(abs(u-(F+(P+I)))) max(abs(y-results.C2.Thrust_lbf))])
writetable(T,fullfile(dest,'C2terms.csv'))

MWS=initial;
blk=getfullname(Simulink.ID.getHandle([mdl ':1209']));
disp(blk)
par=get_param(blk,'Parent');
ph=get_param(blk,'PortHandles');
delete_line(get_param(ph.Inport(1),'Line'))
add_block('simulink/Sources/Constant',[par '/DiagnosticZero'],'Value','0','SampleTime','MWS.In.Ts')
add_line(par,'DiagnosticZero/1',[get_param(blk,'Name') '/1'])
r2=sim(mdl,'ReturnWorkspaceOutputs','on');
close_system(mdl,0)
assert(all(r2.C2_I.Data(:)==0))
save(fullfile(dest,'C2noI.mat'),'r2')

figure('Color','w','Position',[40 40 980 940])
tiledlayout(4,1,'TileSpacing','compact')
nexttile
plot(t,[F u],'LineWidth',1.7)
legend('C2 FF','Total request','Location','southeast')
ylabel('Fuel (lbm/s)')
title('C2    |    PLA 60 to 64')
nexttile
plot(t,[P I P+I],'LineWidth',1.6)
legend('C2 P','C2 I','P + I')
ylabel('Correction (lbm/s)')
nexttile
plot(t,e,'LineWidth',1.6)
ylabel('N1c error (rpm)')
yline(0)
nexttile
plot(t,y,'LineWidth',1.7)
hold on
if exist('r2','var')
z=r2.out_Dyn.eng.Perf.Fnet.Data(:);
plot(t,z,'--','LineWidth',1.6)
legend('C2','Diagnostic with I disabled','Location','southeast')
d=mean(z(t>=45)); disp([max(z) d 100*(max(z)-d)/(d-mean(z(t>=15&t<20)))])
end
yline(c,':')
ylabel('Net thrust (lbf)')
xlabel('Simulation time (s)')
for ax=findall(gcf,'Type','axes')'
xlim(ax,[19.8 26])
grid(ax,'on')
xline(ax,t(k),'--','Color',[0 .5 .3])
xline(ax,t(j),'--','Color',[.8 .2 .2])
end
exportgraphics(gcf,fullfile(dest,'C2terms.png'),'Resolution',130)

