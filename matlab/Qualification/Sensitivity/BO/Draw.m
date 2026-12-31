A=readtable('Results.csv','TextType','string');names=["C0","C2-RM"];cols=[.08 .32 .60;.02 .48 .37];fields=["J1","J2","J3"];labs=["Mean IAE / C0","Mean thrust overshoot (%)","Mean response time / C0"];
f=figure('Visible','off','Position',[50 50 1350 515]);theme(f,'light');tl=tiledlayout(1,3,'Padding','compact','TileSpacing','compact');
title(tl,'Training trade-offs   |   C0 in blue, C2-RM in green')
subtitle(tl,'Solid circles = feasible front    ·    Rings = original gains    ·    Crosses = excluded    ·    Smaller is better')
for j=1:3
 nexttile;hold on;grid on
 l=[1 3 1];r=[2 2 3];x=A.(fields(l(j)));y=A.(fields(r(j)));
 for h=1:2
 k=A.ID==names(h);c=cols(h,:);q=k&~A.Pass;scatter(x(q),y(q),50,.65*c+.35,'x','LineWidth',1.3)
 q=k&logical(A.Pass)&~A.Front;scatter(x(q),y(q),25,c,'s')
 q=k&logical(A.Front);scatter(x(q),y(q),77,c,'filled')
 q=k&A.Grid==1;scatter(x(q),y(q),165,c,'LineWidth',1.3)
 end
 xline(x(1),':');yline(y(1),':');xlabel(labs(l(j)));ylabel(labs(r(j)));axis padded
end
exportgraphics(f,'Pareto.png','Resolution',165);close(f)
f=figure('Visible','off','Position',[50 50 1220 780]);theme(f,'light');tl=tiledlayout(2,2,'Padding','compact','TileSpacing','compact');title(tl,'Search history   |   G01–G09 reused, G10–G21 selected by Bayesian optimization')
for h=1:2
 D=A(A.ID==names(h),:);c=cols(h,:);
 nexttile;hold on;grid on
 for j=1:3
 plot(D.Grid,D.(fields(j))/D.(fields(j))(1),'-o','MarkerSize',4,'LineWidth',1.2)
 end
 title(names(h)+"   |   Performance relative to own baseline");ylabel('Ratio');xline(9.5,'--');yline(1,':');xlim([1 21]);legend('IAE','Overshoot','Time','Location','best')
end
for h=1:2
 D=A(A.ID==names(h),:);c=cols(h,:);nexttile;hold on;grid on
 y=max(-D.MinSlack,1e-10);set(gca,'YScale','log')
 scatter(D.Grid,y,50,c,'filled');xline(9.5,'--');yline(1e-9,':','Floor tolerance');xlim([0 22]);ylim([5e-11 2]);title(names(h)+"   |   Margin shortfall");xlabel('Gain pair index');ylabel('Percentage points, clipped below 10^{-10}')
end
exportgraphics(f,'History.png','Resolution',145);close(f)
