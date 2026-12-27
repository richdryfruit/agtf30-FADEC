f=figure('Visible','off','Color','w','Position',[10 10 1280 1080]);
tl=tiledlayout(4,2,'TileSpacing','compact');title(tl,'AGTF30   |   Idle to takeoff     ·     Sea level, static, standard day')
names=["C1","C2","C2-IS","C2-RM"];styles=["-","-","-",":"];clr=[.1 .3 .65;.95 .48 .05;.7 .1 .28;.05 .15 .19];
fields=["Fnet","Fnet","T4","T45","FanSM","LPCSM","HPCSM","Code"];
labels=["Net thrust (lbf)","Five-second deadline (lbf)","Combustor exit (deg R)","HPT exit (deg R)","Fan margin (%)","LPC margin (%)","HPC margin (%)","Fuel selector"];
for j=1:8
 ax=nexttile;hold on;grid on;title(labels(j))
 for h=1:4
 plot(X{h}.t-20,X{h}.(fields(j)),styles(h),'Color',clr(h,:),'LineWidth',1.9)
 end
 if j==1,lg=legend(names,'Orientation','horizontal');lg.Layout.Tile='north';end
 xlim([-.25 10]);if j<=2,yline(goal,'--','30157.75');end
 if j==2,xlim([4.8 5.2]);ylim([29500 30900]);end
 if j==8,yticks(0:2);yticklabels({'Speed','Fuel ratio','T45'});ylim([-.3 2.3]);end
 xline(5,'--');if j>=7,xlabel('Time since lever movement (s)');end
end
exportgraphics(f,fullfile(here,'Takeoff.png'),'Resolution',150);close(f)
