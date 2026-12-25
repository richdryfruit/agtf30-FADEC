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

