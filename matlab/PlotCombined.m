here=fileparts(mfilename('fullpath'));
load(fullfile(here,'Combined.mat'))
B=load(fullfile(here,'Study.mat'));
R=traces{3}; t=R.t; a=t>=20&t<35; b=t>=35; m=[];
f=figure('Color','w','Position',[50 50 1040 940]); tiledlayout(4,1,'TileSpacing','compact')
cs=[0.12 .33 .65;.84 .36 .07;0 .52 .40];
ax1=nexttile;hold on
ax2=nexttile;hold on
for h=1:3
 T=traces{h}; U=B.traces{h}; assert(isequal(t,U.t,T.t))
 e=T.e; y=T.thrust;
 base=mean(U.y(t>=15&t<20)); goal=mean(U.y(t>=45));
 ia=@(x,ix)trapz(t(ix),abs(x(ix)));
 m(h,:)=[ia(U.e,a) ia(e,a) ia(e-U.e,a) ia(e,b) max(-e(a)) max(-e(b)) 100*(max(y(a))-goal)/(goal-base) max(y(b))-goal nnz(T.code~=0|T.req~=T.demand)];
 plot(ax1,t,y,'Color',cs(h,:),'LineWidth',1.7)
 plot(ax2,t,e,'Color',cs(h,:),'LineWidth',1.7)
end
D=array2table(m,'VariableNames',{'CleanIAE','CombinedIAE','PairedDifferenceArea','RestoreIAE','AboveTargetRPM','ReboundRPM','ThrustOvershootPct','RestoreExcessLbf','SelectorSamples'},'RowNames',cellstr(ids));
writetable(D,fullfile(here,'CombinedMetrics.csv'),'WriteRowNames',true);disp(D)
legend(ax1,'C2','C2-IS','C2-RM','Location','southeast','Orientation','horizontal')
ylabel(ax1,'Thrust (lbf)');ylabel(ax2,'Speed error (rpm)')
title(ax1,'PLA 60 to 64   |   Fuel loss from 20 to 35 s')
nexttile;plot(t,[R.command R.residual R.e],'LineWidth',1.6);legend('Command','Residual','Total','Orientation','horizontal');ylabel('RM error (rpm)')
nexttile;plot(t,[R.command.*R.weight R.residual R.weighted],'LineWidth',1.6);legend('Weighted command','Residual','Sum','Orientation','horizontal');ylabel('RM input (rpm)');xlabel('Time (s)')
for ax=findall(f,'Type','axes')'
 xlim(ax,[19.5 44]);grid(ax,'on');xline(ax,20,':','HandleVisibility','off');xline(ax,35,':','HandleVisibility','off')
end
exportgraphics(f,fullfile(here,'Combined.png'),'Resolution',130)
Q=B.traces{3};assert(max(abs(Q.command-R.command))<1e-9)
disp(max(abs(R.command+R.residual-R.e)))
disp([max(R.command(a)) max(R.residual(a)) min(R.residual(a)) max(abs(R.command(b)))])
disp(R( find(t>=20.1,1),:))
g=figure('Color','w','Position',[30 30 980 660]);tiledlayout(2,1)
nexttile;plot(t,[R.command R.residual R.e],'LineWidth',1.8);legend('Command','Residual','Total');ylabel('Speed error (rpm)');title('C2-RM   |   Acceleration under fuel loss')
nexttile;plot(t,[Q.residual R.residual R.residual-Q.residual],'LineWidth',1.8);legend('Undisturbed residual','Combined residual','Difference');ylabel('Residual (rpm)');xlabel('Time (s)')
for ax=findall(g,'Type','axes')',grid(ax,'on');xlim(ax,[19.9 25]);yline(ax,0,':','HandleVisibility','off');end
exportgraphics(g,fullfile(here,'CombinedDetail.png'),'Resolution',130)

