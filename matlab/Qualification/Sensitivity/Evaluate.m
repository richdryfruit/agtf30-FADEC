% Run from Sensitivity after all StudyRun batches. Scores.csv is the frozen reference.
B=readtable('ReferenceScores.csv','TextType','string');R=table;A=table;C=table;
ids=["C0","RM"];names=["C0","C2-RM"];
for h=1:2
 for g=1:9
 for k=1:8
 b=B(2*k-1,:);D=load(b.Case+"_"+ids(h)+"_"+g+".mat");T=D.T;
 assert(D.g==g&&D.k==k&&D.h==h);G=D.G;
 t=T.t;q=t>=20;z=t(q);ia=trapz(z,abs(T.e(q)));rise=NaN;os=NaN;
 if k~=7
 w=(T.F(q)-b.Initial)/(b.Target-b.Initial);
 i=find(w>=.1,1);j=find(w>=.9,1);assert(~isempty(i)&&~isempty(j))
 rise=z(j)-z(i);os=100*max(0,max(w)-1);
 end
 if g==1
 bb=B(2*k-2+h,:);assert(abs(ia-bb.IAE)<1e-5 && (k==7||abs(rise-bb.Rise)<1e-8))
 end
 gap=abs(T.req(q)-T.u(q));L=T.code(q)~=0;
 values=[g G(g,:) ia rise os ia/b.IAE rise/b.Rise nnz(L)*.015 trapz(z,gap) max(T.T4(q)) max(T.T45(q)) max(T.Fan(q)) max(T.LP(q)) max(T.HP(q)) min(T.FSM(q)) min(T.LSM(q)) min(T.HSM(q)) min(T.p(q)) max(T.p(q)) abs(mean(T.F(t>=45))-b.Target)];
 keys={'Grid','P','I','IAE','Time','Overshoot','IaRatio','TimeRatio','LimitedSeconds','GapArea','T4','T45','Fan','LP','HP','FanSM','LPCSM','HPCSM','MinPs3','MaxPs3','TailError'};
 R=[R;table(names(h),b.Case,'VariableNames',{'ID','Case'}) array2table(values,'VariableNames',keys)];
 end
 U=R(end-7:end,:);d=1:6;
 vals=[g G(g,:) mean(U.IaRatio) mean(U.Overshoot(d)) mean(U.TimeRatio(d)) mean(U.IaRatio(d)) sum(U.LimitedSeconds) sum(U.GapArea) max(U.Overshoot(d)) max(U.IaRatio) max(U.TimeRatio(d)) U.IaRatio(7:8)'];
 A=[A;table(names(h),'VariableNames',{'ID'}) array2table(vals,'VariableNames',{'Grid','P','I','J1','J2','J3','CleanIAE','LimitSec','GapArea','PeakOS','WorstIAE','WorstTime','Hold','Combined'})];
 end
 for k=[1:6 8 9 10]
 if k<9
 tag=B.Case(2*k-1);D=R(R.ID==names(h)&R.Case==tag,:);x=D.IAE;y=D.Time;
 else
 D=A(A.ID==names(h),:);x=D.J1;y=D.J3;tag="Objectives";
 if k==10,x=D.CleanIAE;tag="CleanMean";end
 end
 y=round(y,10);r=corr(x,y);rho=corr(x,y,'Type','Spearman');
 dx=x-x';dy=y-y';opposed=nnz(triu(dx.*dy<0));ties=nnz(triu(dy==0,1));
 C=[C;table(names(h),tag,r,rho,opposed,ties,'VariableNames',{'ID','Case','Pearson','Spearman','OpposedPairs','TimeTies'})];
 end
end
writetable(R,'Runs.csv');writetable(A,'Grid.csv');writetable(C,'Correlation.csv');disp(C)
