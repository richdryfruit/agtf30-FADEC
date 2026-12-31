R=readtable('Assessment.csv','TextType','string');A=readtable('Candidates.csv','TextType','string');E=readtable('Events.csv','TextType','string');
blue=[.06 .31 .53];green=[.02 .47 .41];red=[.77 .24 .10];cols=[blue;green];cl=[blue;red;green];
f=figure('Visible','off','Position',[30 30 1300 675]);theme(f,'light');tl=tiledlayout(1,2,'Padding','compact','TileSpacing','compact');
title(tl,'AGTF30   |   Where protection took control');subtitle(tl,'All eight training maneuvers   ·   Each row is one gain pair   ·   Blank cells indicate PI authority throughout')
for j=1:2
 nexttile;hold on;axis ij;axis([.5 8.5 .5 18.5]);xticks(1:8);xticklabels("TR0"+(1:8));yticks(1:18);yticklabels(A.Key)
 if j==1,v=R.LimitedSeconds;title('Time under limiter control (s)');else,v=R.GapArea*1000;title('Integrated absolute fuel mismatch (10^{-3} lbm)');end
 for i=1:height(R)
 a=ceil(i/8);b=mod(i-1,8)+1;
 if v(i)>0
 color=cols(1+(a>9),:);p=.21+.79*v(i)/max(v);rectangle('Position',[b-.49 a-.48 .98 .96],'FaceColor',1-(1-color)*p,'EdgeColor','none');
 c='k';if p>.67,c='w';end
 text(b,a,sprintf('%.3f',v(i)),'HorizontalAlignment','center','Color',c,'FontSize',9)
 end
 end
 yline(9.5);grid on
end
exportgraphics(f,'Authority.png','Resolution',150);close(f)
f=figure('Visible','off','Position',[30 30 1270 750]);theme(f,'light');tl=tiledlayout(2,3,'Padding','compact','TileSpacing','compact');title(tl,'Protection episodes   |   Each point represents one uninterrupted selection')
codes=[1 2 6];lab=["Maximum Wf/Ps3","Maximum T45","Minimum Ps3"];
for j=1:6
 nexttile;hold on;grid on
 for l=1:3
 q=E.Code==codes(l);
 switch j
 case 1,x=E.Duration;y=E.Area;u='Duration (s)';v='Mismatch area (lbm)';
 case 2,x=E.Duration;y=E.AfterRelease;u='Duration (s)';v='Time to settle after release (s)';
 case 3,x=E.Ps3LowReserve;y=E.T45Reserve;u='Ps3 above minimum (psia)';v='T45 below maximum (°R)';
 case 4,x=E.Peak;y=E.FanSM;u='Peak mismatch (lbm/s)';v='Minimum fan margin (%)';
 case 5,x=E.Peak;y=E.LPCSM;v='Minimum LPC margin (%)';
 case 6,x=E.Peak;y=E.HPCSM;v='Minimum HPC margin (%)';
 end
 scatter(x(q),y(q),42,cl(l,:),'filled','MarkerFaceAlpha',.65)
 end
 xlabel(u);ylabel(v);
 if j==1,lg=legend(lab,'Orientation','horizontal');lg.Layout.Tile='south';end
end
exportgraphics(f,'Episodes.png','Resolution',145);close(f)
f=figure('Visible','off','Position',[30 30 1280 615]);theme(f,'light');tl=tiledlayout(1,2,'Padding','compact');title(tl,'C4 screening   |   18 gain pairs across eight training maneuvers')
nexttile;hold on;grid on
for j=1:2
 q=(1:9)+9*(j-1);scatter(A.J3(q),A.J1(q),35+14*A.J2(q),cols(j,:),'filled','MarkerFaceAlpha',.6)
end
xlabel('Mean response time / C0');ylabel('Mean IAE / C0');title('Bubble area increases with overshoot');legend('C0','C2-RM');xline(1,':');yline(1,':')
nexttile;barh(1:18,max(0,-A.MinSlack),'FaceColor',blue);yticks(1:18);yticklabels(A.Key);axis ij;ylim([.5 18.5]);xlabel('Largest shortfall (percentage points)');title('Worst surge margin relative to paired floor');grid on
exportgraphics(f,'Screen.png','Resolution',150);close(f)
f=figure('Visible','off','Position',[30 30 1350 880]);theme(f,'light');tl=tiledlayout(3,4,'Padding','compact','TileSpacing','compact');title(tl,'C2-RM   |   Original gains   ·   Shading marks limiter authority')
for j=1:3
 for k=3:6
 tag="TR0"+k;a=load("../"+tag+"_RM_1.mat");T=a.T;t=T.t-20;ep=E(E.Case==tag&E.ID=="C2-RM"&E.Grid==1,:);
 nexttile;hold on;grid on
 if j==1
 plot(t,T.req,'Color',blue,'LineWidth',1.5);plot(t,T.u,'--','Color',red,'LineWidth',1.4);ylabel('Fuel (lbm/s)');title(tag+"   |   "+lab(codes==ep.Code));xlim([-.15 1.5])
 if k==3,legend('Request','Demand','Location','southeast');end
 elseif j==2
 plot(t,T.req-T.u,'Color',green,'LineWidth',1.5);ylabel('Request − demand (lbm/s)');xlim([-.15 1.5])
 else
 plot(t,T.e,'Color',blue,'LineWidth',1.5);ylabel('Speed error (rpm)');xlabel('Time from command (s)');xlim([-.15 6])
 end
 xregion(ep.Start,ep.Release,'FaceColor',[.93 .57 .12],'FaceAlpha',.18,'HandleVisibility','off')
 end
end
exportgraphics(f,'Traces.png','Resolution',145);close(f)
