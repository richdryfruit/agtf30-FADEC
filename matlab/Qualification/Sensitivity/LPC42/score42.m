function row=score42(id,g)
B=readtable('../ReferenceScores.csv');F=readtable('../Protection/Budgets.csv');
M=zeros(8,3);lp=Inf;sl=Inf;other=true;
for k=1:8
 D=load("TR0"+k+"_"+id+"_"+g+".mat");T=D.T;b=B(2*k-1,:);q=T.t>=20;t=T.t(q);tail=T.t>=45;
 M(k,1)=trapz(t,abs(T.e(q)))/b.IAE;
 if k~=7
 sn=abs(T.ref(end)-T.ref(1));sf=abs(b.Target-b.Initial);
 if k==2,dn=sn;df=sf;end
 w=(T.F(q)-b.Initial)/(b.Target-b.Initial);M(k,2)=100*max(0,max(w)-1);
 i=find(w>=.1,1);j=find(w>=.9,1);assert(~isempty(j)&&j>i)
 M(k,3)=(t(j)-t(i))/b.Rise;
 else,sn=dn;sf=df;end
 low=min([T.FSM T.LSM T.HSM]);lp=min(lp,low(2));sl=min(sl,min(low-F{k,2:4}));
 other=other&&all(low>0)&&max(T.T45)<=2414&&max(T.Fan)<=2300&&max(T.HP)<=22500&&min(T.p)>=120&&max(T.p)<=790&&all(T.code(tail)==0)&&max(abs(T.e(tail)))<=.02*sn&&max(abs(T.F(tail)-b.Target))<=.02*sf;
end
row=array2table([D.G(g,:) mean(M(:,1)) mean(M(1:6,2:3)) sl double(other&&sl>=-1e-9) double(other) lp],'VariableNames',{'P','I','Tau','FF','Residual','J1','J2','J3','MinSlack','Pass','Other','LPC'});
end
