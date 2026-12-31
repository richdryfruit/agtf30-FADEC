Score
f=figure('Visible','off','Position',[10 10 1240 740]);theme(f,'light')
L=tiledlayout(2,2,'Padding','compact');title(L,'Frozen validation   |   Lower is better','FontSize',18)
Y=[A.J1 A.J2 A.J3 A.LimitSec];labels=["Fan speed IAE / C0   |   all ten","Directional thrust overshoot (%)   |   clean","10–90% response time / C0   |   clean","Total protection time (s)   |   all ten"];
colors=[.15 .2 .3;.65 .38 .1;.42 .48 .62;.1 .45 .78;.72 .27 .35;.56 .41 .7;0 .52 .4];
for i=1:4
 nexttile;b=bar(Y(:,i),'FaceColor','flat','EdgeColor','none');b.CData=colors;xticks(1:7);xticklabels(A.Key);ylim([0 1.22*max(Y(:,i))]);yline(Y(1,i),'--');title(labels(i));grid on
 text(1:7,Y(:,i),compose('%.3f',Y(:,i)),'HorizontalAlignment','center','VerticalAlignment','bottom')
end
exportgraphics(f,'Results.png','Resolution',150);close(f)
f=figure('Visible','off','Position',[10 10 1380 1540]);theme(f,'light')
L=tiledlayout(5,2,'Padding','compact','TileSpacing','compact');title(L,'Thrust response   |   Seconds from PLA command   /   Shading marks fuel disturbance','FontSize',16)
for i=1:10
 nexttile;hold on
 for j=1:7
 D=load(R.Case(i)+"_"+A.Grid(j)+".mat");T=D.T;
 h(j)=plot(T.t-20,T.F/1000,'Color',colors(j,:),'LineWidth',1.6);
 end
 h(1).LineStyle='--';h(4).LineStyle='-.';h(6).LineStyle=':';grid on
 yline(R.Target(i)/1000,'k:');xlim([-.25 9]);ylabel('Thrust (klbf)');s="";
 if i>5,xlim([-.25 29]);xregion(R.Onset(i)-20,R.Onset(i)-5,'FaceColor',[.4 .55 .75],'FaceAlpha',.12);s=sprintf('   |   loss factor %+.0f%%',100*R.LossFraction(i));end
 title(sprintf('%s   PLA %d to %d%s',R.Case(i),R.From(i),R.To(i),s))
end
lg=legend(h,A.Key,'Orientation','horizontal');lg.Layout.Tile='south';exportgraphics(f,'Thrust.png','Resolution',145);close(f)
H=readtable('Assessment.csv','TextType','string');H.Reserve=H{:,["Reserve_1","Reserve_2","Reserve_3"]};
Q=table;
for j=3:7
 a=H(H.Key=="C2-RM-"+A.Key(j),:);d=R(R.Key==A.Key(j),:);
 for l=1:2
 if l==1,u=a;phase="Training";else,u=d;phase="Validation";end
 v=max(0,-min(u.Reserve,[],1));q=max(v);witness=0;
 if l==1,F=H;F.Reserve=H.Reserve;else,F=R;end
 for i=find(u.LimitedSeconds>0)'
 obj=["IAE","Time","Overshoot"];if u.Case(i)=="TR07",obj="IAE";end
 delta=F{:,P}-u{i,P};ok=F.Case==u.Case(i)&F.Physical&F.Functional&F.Slack>=-q-1e-9&all(F{:,obj}-u{i,obj}<=1e-10,2)&all(delta<=1e-10,2)&any(delta< -1e-10,2);
 witness=witness+any(ok);
 end
 Q=[Q;table(A.Key(j),phase,v(1),v(2),v(3),q,witness,'VariableNames',{'Controller','Set','Fan','LPC','HPC','Uniform','MatchedAfter'})];
 end
end
writetable(Q,'Relaxation.csv')
f=figure('Visible','off','Position',[10 10 1260 530]);theme(f,'light');L=tiledlayout(1,2);title(L,'Shortfall below paired reference minima   |   Percentage points','FontSize',16)
for l=1:2
 nexttile;b=bar(Q{l:2:end,3:5});xticklabels(A.Key(3:end));title(Q.Set(l));grid on;legend('Fan','LPC','HPC');end
exportgraphics(f,'Margins.png','Resolution',145);close(f)
