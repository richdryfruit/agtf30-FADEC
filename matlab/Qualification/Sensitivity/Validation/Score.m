B=readtable('Reference.csv','TextType','string');load('Histories.mat','X')
A=table(["C0";"C2-RM";"G22";"G24";"G39";"G35";"G36"],[0;1;22;24;39;35;36],'VariableNames',{'Key','Grid'});
R=table;dt=.015;
for j=1:7
 for k=1:10
 tag="VA"+compose("%02d",k);b=B(B.Case==tag&B.ID=="C0",:);
 D=load(tag+"_"+A.Grid(j)+".mat");T=D.T;
 assert(D.k==k+8&&D.g==A.Grid(j)&&all(isfinite(T{:,:}),'all')&&max(abs(T.t-(0:3333)'*dt))<1e-9&&all(ismember(T.code,0:7)))
 assert(max(abs(T.PLA-interp1([0 20 20.1 50],[b.From b.From b.To b.To],T.t)))<1e-8)
 if j<=2
 Z=X{k+8,j};assert(isequal(T.F,Z.F,T.F)&&isequal(T.e,Z.e)&&isequal(T.u,Z.u)&&isequal(T.code,Z.code))
 else
 C=load("job"+D.g+".mat");assert(isequal(C.G(D.g,:),D.G(D.g,:)))
 end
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
R.IaRatio=R.IAE./repmat(R.IAE(1:10),7,1);R.TimeRatio=R.Time./repmat(R.Time(1:10),7,1);
for j=1:7
 q=(j-1)*10+(1:10);a=q(1:5);d=q(6:10);
 A.J1(j)=mean(R.IaRatio(q));A.J2(j)=mean(R.Overshoot(a));A.J3(j)=mean(R.TimeRatio(a));A.DistIAE(j)=mean(R.IaRatio(d));A.DistRecovery(j)=mean(R.Recovery(d));A.LimitSec(j)=sum(R.LimitedSeconds(q));
end
S=["FanMin","LPCMin","HPCMin"];P=["LimitedSeconds","GapArea","PeakGap","Switches"];
R.Reserve=zeros(height(R),3);R.Excess=zeros(height(R),4);A.MinSlack=zeros(height(A),1);A.Pass=false(height(A),1);A.Flags=A.MinSlack;A.Matched=A.MinSlack;A.MaxRecovery=A.MinSlack;B=table;R.Witness=strings(height(R),1);
for k=1:10
 tag="VA"+compose("%02d",k);sel=R.Case==tag;base=sel&R.Grid<=1;
 floors=min(R{base,S},[],1);cap=max(R{base,P},[],1);
 B=[B;table(tag,'VariableNames',{'Case'}) array2table([floors cap],'VariableNames',cellstr([S P]))];
 R.Reserve(sel,:)=R{sel,S}-floors;
 R.Excess(sel,:)=max(0,R{sel,P}-cap);
end
R.Physical=R.Hot<=2414&R.Speed1<=2300&R.Speed3<=22500&R.LowP>=120&R.HighP<=790&all(R{:,S}>0,2);
R.Functional=R.TailN<=.02&R.TailF<=.02&R.TailLimited==0&(R.Case=="TR07"|isfinite(R.Time)&R.Time>0);
R.Slack=min(R.Reserve,[],2);
R.Pass=R.Physical&R.Functional&R.Slack>=-1e-9;
R.Over=any(R.Excess>1e-10,2);
for i=find(R.LimitedSeconds>0)'
 sel=R.Case==R.Case(i)&R.Pass;
 if R.Case(i)=="TR07",F="IAE";else,F=["IAE","Time","Overshoot"];end
 d=R{:,P}-R{i,P};f=R{:,F}-R{i,F};
 ok=sel&all(f<=1e-10,2)&all(d<=1e-10,2)&any(d< -1e-10,2);
 R.Witness(i)=strjoin(R.Key(ok),' | ');
end
R.Avoidable=R.Pass&R.Witness~="";
for i=1:height(A)
 q=R.Key==A.Key(i);assert(nnz(q)==10)
 A.MinSlack(i)=min(R.Slack(q));A.Pass(i)=all(R.Pass(q));A.Flags(i)=nnz(R.Over(q));A.Matched(i)=nnz(R.Avoidable(q));A.MaxRecovery(i)=max(R.Recovery(q));
end
A.BeatsC0=A.J1<1&A.J2<A.J2(1)&A.J3<1;
A.Class=repmat("D",height(A),1);A.Class(A.Pass)="A";A.Class(A.Pass&A.Flags>0)="B";A.Class(A.Pass&A.Matched>0)="C";
A.Finalist=A.Pass&A.BeatsC0&A.Matched==0&A.Flags==0;
writetable(B,'Budgets.csv');writetable(A,'Summary.csv');writetable(R,'Checks.csv')

function s=after(t,bad,z)
 j=find(t>=z&bad,1,'last');if isempty(j),s=0;elseif j==numel(t),s=Inf;else,s=t(j+1)-z;end
end

