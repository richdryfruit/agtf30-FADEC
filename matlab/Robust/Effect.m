folder="Reference/";
B=readtable(folder+"Reference.csv",'TextType','string');
A=table(["Neither";"FF only";"Weight only";"G36"],(1:4)','VariableNames',{'Key','Grid'});
R=table;dt=.015;
for j=1:4
 for k=1:10
 tag="VA"+compose("%02d",k);b=B(B.Case==tag&B.ID=="C0",:);
 D=load("A"+k+"_"+j+".mat");T=D.T;
 Z=load(folder+tag+"_36.mat");assert(isequal(T.ref,Z.T.ref))
 if j==4,assert(max(abs(T.F-Z.T.F))<1e-6),end
 if j<3,assert(max(abs(T.weighted-T.e))<1e-8);end
 if j==1||j==3,assert(range(T.FF)<1e-10);end

 U=T(T.t>=20,:);t=U.t-20;c=U.code;d=abs(U.req-U.u);m=c~=0;
 w=(U.F-b.Initial)/(b.Target-b.Initial);
 a=find(w>=.1,1);z=find(w>=.9,1);rt=Inf;if ~isempty(z),rt=t(z)-t(a);end
 sn=abs(T.ref(end)-T.ref(1));sf=abs(b.Target-b.Initial);
 bad=abs(U.e)>.02*sn|abs(U.F-b.Target)>.02*sf;
 settle=after(t,bad,(b.Onset-20+15)*(k>5));
 v=[trapz(t,abs(U.e)) rt 100*max(0,max(w)-1) nnz(m)*dt trapz(t,d) max(d) nnz(diff([0;c])) settle max(abs(U.e(t>=25)))/sn max(abs(U.F(t>=25)-b.Target))/sf nnz(c(t>=25)) min(T.FSM) min(T.LSM) min(T.HSM) max(T.T45) max(T.Fan) max(T.HP) min(T.p) max(T.p) max(T.T4) max(T.LP) nnz(T.code(T.t>=15&T.t<20))];
 R=[R;A(j,:) b(:,[1 4:9]) array2table(v,'VariableNames',{'IAE','Time','Overshoot','LimitedSeconds','GapArea','PeakGap','Switches','Recovery','TailN','TailF','TailLimited','FanMin','LPCMin','HPCMin','Hot','Speed1','Speed3','LowP','HighP','T4','LP','PreLimited'})];
 end
end
base=readtable(folder+"Checks.csv",'TextType','string');base=base(base.Key=="C0",:);
R.IaRatio=R.IAE./repmat(base.IAE,4,1);R.TimeRatio=R.Time./repmat(base.Time,4,1);
for j=1:4
 q=(j-1)*10+(1:10);a=q(1:5);d=q(6:10);
 A.J1(j)=mean(R.IaRatio(q));A.J2(j)=mean(R.Overshoot(a));A.J3(j)=mean(R.TimeRatio(a));A.DistIAE(j)=mean(R.IaRatio(d));A.DistRecovery(j)=mean(R.Recovery(d));A.LimitSec(j)=sum(R.LimitedSeconds(q));
end
R.Physical=R.Hot<=2414&R.Speed1<=2300&R.Speed3<=22500&R.LowP>=120&R.HighP<=790&min(R{:,{'FanMin','LPCMin','HPCMin'}},[],2)>0;
R.Functional=R.TailN<=.02&R.TailF<=.02&R.TailLimited==0&isfinite(R.Time)&R.Time>0;
writetable(R,'AblationCases.csv');writetable(A,'Ablation.csv')
X=A{:,3:end};L=[-1 1 0 0;0 0 -1 1;-1 0 1 0;0 -1 0 1;1 -1 -1 1];
W=array2table(L*X,'VariableNames',A.Properties.VariableNames(3:end));W.Contrast=["FF alone";"FF with weighting";"Weight alone";"Weight with FF";"Interaction"];writetable(W,'Contrasts.csv')
f=figure('Visible','off','Position',[10 10 1180 720]);theme(f,'light');l=tiledlayout(2,3,'TileSpacing','compact');title(l,'Ablation   |   Identical PI schedules and protection logic')
labs=["IAE / C0","Clean overshoot (%)","Clean response time / C0","Disturbed IAE / C0","Mean recovery (s)","Protection time (s)"];
for k=1:6,nexttile;bar(X(:,k),'FaceColor',[.05 .46 .48]);xticks(1:4);xticklabels(A.Key);title(labs(k));grid on;end
exportgraphics(f,'Ablation.png','Resolution',130)
function s=after(t,bad,z)
 j=find(t>=z&bad,1,'last');if isempty(j),s=0;elseif j==numel(t),s=Inf;else,s=t(j+1)-z;end
end



