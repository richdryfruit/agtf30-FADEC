R=table;
for j=1:54
 if ~isfile("E"+j+"_2.mat"),continue,end
 C=load("E"+j+"_1.mat");t=C.T.t;F=C.T.F;
 levels=[mean(F(t>=18&t<20)),mean(F(t>=38&t<40))];
 for h=1:2
 D=load("E"+j+"_"+h+".mat");T=D.T;assert(isequal(t,T.t)&&isequal(T.ref,C.T.ref))
 for k=1:2
 start=20*k;u=T(t>=start&t<start+20,:);r=u.t-start;
 f0=levels(k);f1=levels(3-k);df=abs(f1-f0);dn=range(T.ref(t>=18));w=(u.F-f0)/(f1-f0);i=find(w>=.1,1);z=find(w>=.9,1);rt=NaN;if ~isempty(z)&&z>i,rt=r(z)-r(i);end
 v=T(t>=start-2&t<start,:);n=r>=15;
 x=[j h k D.cond f0 f1 mean(u.F(n)) trapz(r,abs(u.e)) rt 100*max(0,max(w)-1) nnz(u.code~=0)*.015 max(abs(v.F-f0))/df max(abs(v.e))/dn max(abs(u.F(n)-f1))/df max(abs(u.e(n)))/dn nnz(u.code(n)) min(u.FSM) min(u.LSM) min(u.HSM) max(u.T45) max(u.T4) max(u.HP) max(u.LP) max(u.Fan) min(u.p) max(u.p) min(u.ref) max(u.ref) min(D.bp) max(D.bp) mean(u.fuel(n)) max(abs(u.req-u.u))];
 R=[R;array2table(x,'VariableNames',strsplit('ID Model Leg Mach Alt dT StartF TargetF EndF IAE Time Peak Limit PreF PreN TailF TailN TailCode FanSM LPCSM HPCSM T45 T4 HP LP Fan Pmin Pmax RefMin RefMax BPmin BPmax EndFuel Gap'))];
 end
 end
end
R.Ramp=ismember(R.ID,[4 5 22 23 40 41]);R.Out=R.RefMin<R.BPmin|R.RefMax>R.BPmax;
R.Settled=R.PreF<=.02&R.PreN<=.02;
R.Functional=R.TailF<=.02&R.TailN<=.02&R.TailCode==0&isfinite(R.Time)&R.Time>0;
R.Physical=R.T45<=2414&R.HP<=22500&R.Fan<=2300&R.Pmin>=120&R.Pmax<=790&min(R{:,19:21},[],2)>0;
writetable(R,'Envelope.csv')
A=R(R.Model==1,:);G=R(R.Model==2,:);p=A.Settled&G.Settled&A.Functional&G.Functional;
disp([height(A) nnz(p) nnz(A.Physical) nnz(G.Physical) nnz(G.Out)])
disp([mean(G.IAE(p)./A.IAE(p)),mean(G.Time(p)./A.Time(p)),mean(G.Peak(p)),mean(A.Peak(p))])
