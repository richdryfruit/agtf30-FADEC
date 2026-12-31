A=readtable('Grid.csv','TextType','string');R=readtable('Runs.csv','TextType','string');C=readtable('Correlation.csv','TextType','string');
id=["C0","C2-RM"];col=[.05 .32 .54;.02 .45 .37];lab=["Mean IAE / C0","Mean thrust overshoot (%)","Mean time / C0","Limiter time, total (s)"];
fields=["J1","J2","J3","LimitSec"];ticks=[.8 1 1.2];
f=figure('Visible','off','Position',[30 30 1370 685]);theme(f,'light')
tl=tiledlayout(2,4,'TileSpacing','compact','Padding','compact');title(tl,'Training grid   |   Lower values are darker   ·   Outlined cell = original gains')
for h=1:2
 D=A(A.ID==id(h),:);
 for j=1:4
 nexttile;v=D.(fields(j));m=v([6 4 8;2 1 3;7 5 9]);imagesc(ticks,ticks,m);axis xy square;hold on
 colormap(gca,[linspace(col(h,1),.95,256)' linspace(col(h,2),.97,256)' linspace(col(h,3),.99,256)'])
 for n=1:3
 for p=1:3
 c='k';if m(n,p)<min(v)+.4*range(v),c='w';end
 text(ticks(p),ticks(n),sprintf('%.3f',m(n,p)),'HorizontalAlignment','center','Color',c,'FontWeight','bold')
 end
 end
 rectangle('Position',[.902 .902 .196 .196],'EdgeColor',[.94 .48 .05],'LineWidth',2.5)
 xticks(ticks);yticks(ticks);title(lab(j));xlabel('Kp multiplier');ylabel(id(h)+"   |   Ki multiplier")
 end
end
subtitle(tl,'IAE and limiter time use all eight maneuvers. Overshoot and time use the six clean commands. Each panel has its own scale.')
exportgraphics(f,'Sensitivity.png','Resolution',150);close(f)
f=figure('Visible','off','Position',[30 30 1350 1250]);theme(f,'light')
tl=tiledlayout(4,4,'TileSpacing','compact','Padding','compact');title(tl,'Same command, different gains   |   Corrected speed IAE versus thrust response time')
subtitle(tl,'Each dot is one gain pair. Orange ring = original gains. TR08 includes a fuel loss. TR07 has no thrust step.')
for h=1:2
 for j=1:8
 nexttile(tl,(h-1)*8+j);hold on;grid on;z=C(8*(h-1)+h-1+j,:);
 if j<8
 D=R(R.ID==id(h)&R.Case==z.Case,:);x=D.Time;y=D.IAE;
 xlabel('10–90% time (s)');ylabel('IAE (rpm s)')
 else
 D=A(A.ID==id(h),:);x=D.J3;y=D.J1;xlabel('Mean time / C0');ylabel('Mean IAE / C0')
 end
 scatter(x,y,45,col(h,:),'filled');scatter(x(1),y(1),100,[.95 .43 .05],'LineWidth',2)
 title(id(h)+"    "+z.Case+sprintf('    r = %.2f',z.Pearson))
 end
end
exportgraphics(f,'Tradeoffs.png','Resolution',150);close(f)
