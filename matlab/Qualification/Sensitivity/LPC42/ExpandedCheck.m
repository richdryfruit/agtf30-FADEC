R=readtable('Runs.csv','TextType','string');B=readtable('../ReferenceScores.csv','TextType','string');
A=readtable('Grid.csv','TextType','string');ids=["C0","RM"];G=table;E=table;dt=.015;
D=load('../TR02_C0_1.mat');dn=abs(D.T.ref(end)-D.T.ref(1));df=abs(B.Target(3)-B.Initial(3));
assert(height(R)==480&&height(A)==60)
for i=1:height(R)
 r=R(i,:);k=str2double(extractAfter(r.Case,2));b=B(2*k-1,:);
 prefix="";if r.Grid<=9,prefix="../";elseif r.Grid<=21,prefix="../BO/";end;X=load(prefix+r.Case+"_"+ids(1+(r.ID=="C2-RM"))+"_"+r.Grid+".mat");T=X.T;
 assert(X.g==r.Grid&&X.k==k&&X.h==1+(r.ID=="C2-RM")&&isequal(X.G(X.g,1:2),[r.P r.I]))
 assert(all(isfinite(T{:,:}),'all')&&numel(T.t)==3334&&max(abs(T.t-(0:3333)'*dt))<1e-9&&all(ismember(T.code,0:7)))
 assert(max(abs(T.PLA-interp1([0 20 20.1 50],[b.From b.From b.To b.To],T.t)))<1e-8)
 assert(all(T.code(T.t>=15&T.t<20)==0))
 U=T(T.t>=20,:);t=U.t-20;c=U.code;d=abs(U.req-U.u);m=c~=0;
 assert(abs(nnz(m)*dt-r.LimitedSeconds)<1e-9&&abs(trapz(t,d)-r.GapArea)<1e-9&&abs(trapz(t,abs(U.e))-r.IAE)<1e-6)
 sn=abs(T.ref(end)-T.ref(1));sf=abs(b.Target-b.Initial);if k==7,sn=dn;sf=df;end
 bad=abs(U.e)>.02*sn|abs(U.F-b.Target)>.02*sf;
 settle=after(t,bad,15*(k>=7));
 start=find(m&[true;diff(c)~=0]);stop=find(m&[diff(c)~=0;true]);
 v=[max(d) max(d(~m)) nnz(diff([0;c])) numel(start) settle max(abs(U.e(t>=25)))/sn max(abs(U.F(t>=25)-b.Target))/sf nnz(c(t>=25)) min(T.FSM) min(T.LSM) min(T.HSM) max(T.T45) max(T.Fan) max(T.HP) min(T.p) max(T.p)];
 G=[G;array2table(v,'VariableNames',{'PeakGap','OffGap','Switches','Episodes','Recovery','TailN','TailF','TailLimited','FanMin','LPCMin','HPCMin','Hot','Speed1','Speed3','LowP','HighP'})];
 for j=1:numel(start)
  l=start(j);a=l:stop(j);rel=t(a(end))+dt;
  y=[c(l) t(l) rel numel(a)*dt sum(d(a))*dt max(d(a)) 2414-max(U.T45(a)) min(U.p(a))-120 790-max(U.p(a)) min(U.FSM(a)) min(U.LSM(a)) min(U.HSM(a)) after(t,bad,rel)];
  E=[E; r(:,1:5) array2table(y,'VariableNames',{'Code','Start','Release','Duration','Area','Peak','T45Reserve','Ps3LowReserve','Ps3HighReserve','FanSM','LPCSM','HPCSM','AfterRelease'})];
 end
end
R=[R G];writetable(R,'Measured.csv');writetable(E,'Events.csv')
function s=after(t,bad,z)
 j=find(t>=z&bad,1,'last');if isempty(j),s=0;elseif j==numel(t),s=Inf;else,s=t(j+1)-z;end
end
