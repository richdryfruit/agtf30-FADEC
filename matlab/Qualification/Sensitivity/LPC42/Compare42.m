A=readtable('Candidates.csv','TextType','string');R=readtable('Assessment.csv','TextType','string');Q=readtable('Search42.csv');
sel=A.ID=="C2-RM";assert(max(abs(A{sel,{'J1','J2','J3','MinSlack','Pass'}}-Q{:,{'J1','J2','J3','MinSlack','Pass'}}),[],'all')<1e-8)
A.Tau=nan(height(A),1);A.FF=A.Tau;A.Residual=A.Tau;A{sel,{'Tau','FF','Residual'}}=Q{:,3:5};
A.Floor10=false(height(A),1);A.Band=A.Floor10;A.Practical=A.Band;A.Worst=strings(height(A),1);A.Shortfall=A.MinSlack;A.MinLPC=A.MinSlack;
for j=1:height(A)
 U=R(R.Key==A.Key(j),:);V=U{:,{'Reserve_1','Reserve_2','Reserve_3'}};[~,i]=min(V,[],'all');[k,l]=ind2sub(size(V),i);s=["Fan","LPC","HPC"];A.Worst(j)=U.Case(k)+" "+s(l);
 A.MinLPC(j)=min(U.LPCMin);
 A.Floor10(j)=all(U.Physical&U.Functional)&A.MinLPC(j)>=10;
 A.Practical(j)=A.Floor10(j)&all(V(:,[1 3])>=-1e-9,'all');
 V(5:7,2)=V(5:7,2)+.01;A.Band(j)=A.Floor10(j)&all(V>=-1e-9,'all');
end
A.Shortfall=[];A.Front=false(height(A),1);A.PilotFront=A.Front;
for j=1:height(A)
 d=A{:,5:7}-A{j,5:7};domin=all(d<=1e-10,2)&any(d< -1e-10,2);
 A.Front(j)=A.Pass(j)&&~any(domin&logical(A.Pass));
 A.PilotFront(j)=A.Floor10(j)&&~any(domin&A.Floor10);
end
writetable(A,'Comparison.csv')
f=figure('Visible','off','Position',[15 15 1300 610]);theme(f,'light');tl=tiledlayout(1,2,'TileSpacing','compact','Padding','compact');title(tl,'C4.2 training results   |   Lower is better');subtitle(tl,'Green = original margin gates passed   ·   Orange = reference floor missed   ·   Grey = earlier trials')
for j=1:2
 nexttile;hold on;grid on
 if j==1,x=A.J3;name='Mean response time / C0';else,x=A.J1;name='Mean speed IAE / C0';end
 y=A.J2;scatter(x(1:42),y(1:42),24,[.65 .68 .72],'filled');xline(1,':');yline(y(1),':')
 for i=[1 22 43:54]
 color=[.8 .31 .07];if A.Pass(i),color=[.02 .46 .37];end
 tag="G"+A.Grid(i);if i<=42,color=[.06 .25 .5];tag=A.ID(i);end
 scatter(x(i),y(i),64,color,'filled')
 if i<=42||ismember(A.Grid(i),[22 23 24 25])||A.Finalist(i),text(x(i)+.017,y(i)+.2,tag,'FontSize',9);end
 end
 xlabel(name);ylabel('Mean thrust overshoot (%)');ylim([0 15]);xlim([min(x)-.06 max(x)+.1])
end
exportgraphics(f,'Tradeoff42.png','Resolution',160);close(f)
