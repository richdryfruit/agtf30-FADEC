root=fileparts(mfilename('fullpath'));load(fullfile(root,'Study.mat'))
load(fullfile(root,'../C3/Fit.mat'),'G','coef')
Z=table;A=table;colors=[.18 .32 .6;.92 .46 .06;.63 .18 .39;.02 .58 .49;.32 .14 .54];
for k=1:22
 for h=1:5
 T=X{k,h};if isempty(T),continue,end
 t=T.t;j=find(t>=20&t<=30);u=T.u;
 pred=[ones(size(j)) T.s(j-1) T.p(j-1) T.n(j-1) u(j-1) u(j-6) u(j-11) T.gov(j)]*G;
 J=[T.s T.p T.n u];sens=[ones(size(j)) J(j,:) J(j,:)-J(j-4,:)]*coef;
 Y=T.T45(j+10);e=pred(:,2)-Y;T.pred=nan(size(t));T.pred(j+10)=pred(:,2);X{k,h}=T;
 Z=[Z;table(cases(k),names(h),mean(abs(e)),mean(e),max(0,max(-e)),mean(abs(sens(:,2)-Y)),mean(abs(T.s(j)-Y)),mean(abs(pred(:,1)-T.T4(j+10))),mean(abs(sens(:,1)-T.T4(j+10))),'VariableNames',{'Case','ID','MAE45','Bias','Under','Sensor','Persistence','MAE4','Sensor4'})];
 if h==5||ismember(k,[6 20]),writetable(T,fullfile(root,cases(k)+"_"+names(h)+".csv"));end
 q=t>=20;pre=t>=15&t<20;fin=t>=45;
 f0=mean(T.F(pre));ft=mean(X{k,1+3*isempty(X{k,1})}.F(fin));
 if any(k==[20 6]),ft=31745;end
 rise=NaN;os=NaN;
 if T.PLA(1)~=T.PLA(end)
 w=(T.F-f0)/(ft-f0);a=find(q&w>=.1,1);b=find(q&w>=.9,1);
 if ~isempty(b),rise=t(b)-t(a);end
 os=100*max(0,max(w(q))-1);
 end
 A=[A;table(cases(k),names(h),rise,os,min(T.fuel(q)),max(T.req(q)-T.gov(q)),mean(T.gov(fin)),mean(T.req(fin)),'VariableNames',{'Case','ID','Rise','Overshoot','MinFuel','Cut','FinalGov','FinalReq'})];
 end
end
writetable(Z,fullfile(root,'Transfer.csv'));writetable(A,fullfile(root,'Response.csv'))
for page=1:3
 f=figure('Visible','off','Color','w','Position',[0 0 1200 840]);tl=tiledlayout(3,2,'TileSpacing','compact');
 if page==1,ks=[6 20 6 20 6 20];fs=["F","F","T45","T45","HSM","HSM"];units=["Thrust (lbf)","T45 (deg R)","HPC margin (%)"];head="Idle to takeoff   |   Clean (left) and fuel loss (right)";
 elseif page==2,ks=[1 9 19 9 18 15];fs=["e","e","delta","delta","delta","delta"];units=["Speed error (rpm)","Departure (rpm)","Departure (rpm)"];head="Speed tracking and absolute departure from the matched clean run";
 else,ks=[1 3 9 15 6 20];head="C3   |   Forecast aligned to measured station temperature at target time";end
 title(tl,head)
 for n=1:6
 nexttile;hold on;grid on;k=ks(n);title(cases(k))
 if page==3
 T=X{k,5};plot(T.t-20,[T.T45 T.pred],'LineWidth',1.6);yline(soft,'--');ylabel('T45 (deg R)');xlim([-.15 10]);labels=["Station","Forecast","Soft target"];
 else
 for h=1:5
 T=X{k,h};st='-';if h==4||h==5,st='--';end
 plot(T.t-20,T.(fs(n)),st,'Color',colors(h,:),'LineWidth',1.65)
 end
 labels=names;ylabel(units(ceil(n/2)));xlim([-.2 25])
 if page==1&&n<=2,yline(30157.75,'--');xline(5,':');end
 if mod(n,2)==0||page==2&&n>=3,xline(15,':');end
 end
 if n==1,lg=legend(labels,'Orientation','horizontal');lg.Layout.Tile='north';end
 if n>4,xlabel('Elapsed time (s)');end
 end
 exportgraphics(f,fullfile(root,"Chart"+page+".png"),'Resolution',145);close(f)
end
