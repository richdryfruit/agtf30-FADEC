root=fileparts(mfilename('fullpath'));load(fullfile(root,'Thermal.mat'))
for page=1:4
 f=figure('Visible','off','Color','w','Position',[20 20 1250 860]);theme(f,"light");tl=tiledlayout(3,2,'TileSpacing','compact','Padding','compact');
 if page==1
 title(tl,'01   |   Steady state and transient heating   ·   C2-RM')
 for n=1:6
 ax=nexttile;hold on;grid on
 if mod(n,2),v='T45';eq='eq45';else,v='T4';eq='eq4';end
 if n<=2
 plot(E.N1c_rpm,E.(v),'-o','LineWidth',2);xlabel('Corrected fan speed (rpm)');title([v ' at equilibrium   /   21 converged points'])
 else
 h=1+2*(n<=4);T=D{h};plot(T.x,T.(v),'LineWidth',2);plot(T.x,T.(eq),'--','LineWidth',2);xlim([-.1 2+4*(h==1)]);xlabel('Time from command (s)');title(labels(h));legend('Station','Equilibrium at current speed','Location','southeast')
 end
 ylabel([v ' (deg R)'])
 end
 elseif page<=3
 head=["","02   |   Idle to takeoff","03   |   PLA 60 to 64"];title(tl,head(page)+"   ·   C2-RM")
 for n=1:6
 ax=nexttile;hold on;grid on;h=(page-2)*2+2-mod(n,2);T=D{h};x=T.x;
 if n<3
 plot(x,T.T45,'LineWidth',2);plot(x,T.S,'--','LineWidth',2);plot(x,T.eq45,':','LineWidth',2.6);yline(lim,'-.','Color',[.7 .1 .2],'LineWidth',1.6);ylabel('T45 (deg R)');title(labels(h))
 if n==1,lg=legend('Station','Sensor','Equilibrium at current speed','Scheduled reference','Orientation','horizontal');lg.AutoUpdate="off";lg.Layout.Tile='north';end
 elseif n<5
 plot(x,T.F,'LineWidth',2);ylabel('Net thrust (lbf)');title('Thrust and fuel-control handover')
 if page==2,yline(30157.75,'--','95% target','LabelVerticalAlignment','bottom');xline(5,':');end
 else
 stairs(x,T.Code,'LineWidth',2);ylim([-.35 2.35]);yticks(0:2);yticklabels({'Speed PI','Fuel ratio','T45'});xlabel('Time from command (s)');title('Selected fuel controller')
 end
 xlim([-.25 20]);if mod(n,2)==0,xline(15,':','Restoration','LabelOrientation','horizontal');end
 b=find(x>=0&T.Code==2,1);if ~isempty(b),xline(x(b),'--','Color',[0 .48 .4]);end
 end
 else
 title(tl,'04   |   Forecast errors at target time and recovery from fuel loss')
 for n=1:6
 ax=nexttile;hold on;grid on;h=1+mod(n+1,2);if n>2,h=2+2*mod(n+1,2);end
 T=D{h};x=T.x;
 if n<=2
 plot(x,T.resC,'LineWidth',1.7);plot(x,T.resS,'LineWidth',1.6);ylabel('Actual minus predicted (deg R)');xlim([.15 10.15]);title(labels(h));xlabel('Time from command (s)');legend('Fuel proposal model','Sensor model','Location','southeast')
 elseif n<=4
 plot(x-15,[T.T45 T.S T.sensor],'LineWidth',1.9);if h==2,yline(lim,'-.','HandleVisibility','off');end;xlim([-.25 2]);ylabel('T45 (deg R)');title(labels(h)+"   /   restoration");legend('Station','Sensed','150 ms sensor forecast','Location','northeast','AutoUpdate','off')
 else
 plot(x-15,T.resC,'LineWidth',1.8);plot(x-15,T.resS,'LineWidth',1.8);ylabel('Actual minus predicted (deg R)');xlim([-.25 2]);title(labels(h)+"   /   restoration");legend('Fuel proposal model','Sensor model','Location','best')
 end
 if n>2,xline(0,':','HandleVisibility','off');xlabel('Time from fuel restoration (s)');end
 end
 end
 exportgraphics(f,fullfile(root,"Thermal"+page+".png"),'Resolution',150);exportgraphics(f,fullfile(root,'Figures.pdf'),'Append',page>1,'ContentType','vector');close(f)
end
