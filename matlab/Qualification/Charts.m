R=readtable('Scores.csv','TextType','string');C=readtable('Correlations.csv','TextType','string');
load Histories.mat
blue=[.09 .32 .57];green=[0 .48 .41];orange=[.8 .32 .04];cols=[blue;green];
f=figure('Visible','off','Position',[10 10 1330 520]);theme(f,'light')
tl=tiledlayout(1,3,'Padding','compact','TileSpacing','compact');title(tl,'AGTF30   |   Clean commands     ·     T = training     V = validation')
for j=1:3
 nexttile;hold on;grid on
 if j<3,id=namesLocal(j);else,id="C2-RM";end
 D=R(R.ID==id & R.LossFraction==0,:);train=startsWith(D.Case,'TR');
 if j<3,u=D.Rise;v=D.IAE;name=id;kind="Raw";xlabel('10–90% rise or fall time (s)');ylabel('Speed IAE (rpm s)');
 else,u=D.RatioRise;v=D.RatioIAE;name="C2-RM relative to C0";kind="C0Ratio";xlabel('Time ratio');ylabel('IAE ratio');end
 z=C.ID==id & C.Scaling==kind;
 title(name);subtitle(sprintf('Pearson r    T %.2f    V %.2f',C.Pearson(z&C.Set=="Training"),C.Pearson(z&C.Set=="Validation")))
 for m=1:2
 if m==1,sel=train;col=blue;mark='o';else,sel=~train;col=orange;mark='d';end
 scatter(u(sel),v(sel),55,col,mark,'filled')
 end
 dx=range(u);dy=range(v);xlim([min(u)-.08*dx max(u)+.22*dx]);ylim([min(v)-.09*dy max(v)+.13*dy])
 for m=1:height(D)
 y=.03;near=find(abs(u-u(m))<.11*dx&abs(v-v(m))<.07*dy);
 if numel(near)>1,y=.053*(2*find(near==m)-numel(near)-1);end
 text(u(m)+.022*dx,v(m)+y*dy,extractBefore(D.Case(m),2)+extractAfter(D.Case(m),2),'FontSize',9)
 end
end
exportgraphics(f,'Correlation.png','Resolution',155);close(f)
f=figure('Visible','off','Position',[10 10 1180 1070]);theme(f,'light')
tl=tiledlayout(3,1,'Padding','compact');title(tl,'AGTF30   |   Clean training and validation commands')
keep=find(frac==0);fields=["IAE","Rise","Overshoot"];units=["Corrected speed IAE (rpm s)","Thrust rise or fall time (s)","Directional thrust overshoot (%)"];
for j=1:3
 nexttile;M=reshape(R.(fields(j)),2,[])';p=bar(M(keep,:));p(1).FaceColor=blue;p(2).FaceColor=green;grid on;xticks(1:11);xticklabels(tags(keep)+"  "+from(keep)+"→"+to(keep));xtickangle(20);xline(6.5,':');title(units(j));if j==1,legend('C0','C2-RM','Location','northwest');end
end
exportgraphics(f,'Performance.png','Resolution',130);close(f)
f=figure('Visible','off','Position',[10 10 1320 1220]);theme(f,'light')
tl=tiledlayout(6,3,'TileSpacing','compact','Padding','compact');title(tl,'Thrust (lbf) against time from command (s)  |  C0 blue, C2-RM green, common target dotted')
for k=1:18
 nexttile;hold on;grid on;title(tags(k)+"    PLA "+from(k)+" → "+to(k))
 for h=1:2
 T=X{k,h};plot(T.t-20,T.F,'Color',cols(h,:),'LineWidth',1.5)
 end
 yline(R.Target(2*k),':');if frac(k)==0,xlim([-.2 8]);else,xlim([-.2 26]);xline(starts(k)-5,':','Color',orange);end
end
exportgraphics(f,'Traces.png','Resolution',130);close(f)
function id=namesLocal(j),s=["C0","C2-RM"];id=s(j);end
