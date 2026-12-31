Config
X=cell(18,2);origin=strings(18,1);V=@(x)x.Data(:);
for k=find(reuse~="")
 if reuse(k)==""
  for h=1:2
   load(tags(k)+"_"+ids(h)+".mat",'T');X{k,h}=T;
  end
  origin(k)="New";
 else
  a=load("../Reference/"+reuse(k)+"_C0.mat");X{k,1}=a.T;
  a=load("../Five/"+reuse(k)+"_RM.mat",'r','MWS','loss','onset','RefTau');
  assert(a.RefTau==.685&&a.onset==starts(k)&&abs(a.loss-frac(k)*initial.In.WfIC)<1e-10&&all(a.MWS.Cntrl.Limit_En(:)))
  c=load("../Five/"+reuse(k)+"_C1.mat",'MWS','loss','onset');
  assert(isequal(c.MWS,a.MWS)&&c.loss==a.loss&&c.onset==a.onset)
  a1=a.r.out_Dyn;assert(all(V(a1.in.Alt)==0&V(a1.in.MN)==0&V(a1.in.dT)==0))
  if ~exist('old','var'),old=load('../Five/Study.mat','cases','X');end
  T=old.X{old.cases==reuse(k),4};X{k,2}=T(:,X{k,1}.Properties.VariableNames);
  assert(isequal(T.F,V(a1.eng.Perf.Fnet))&&isequal(T.e,V(a.r.logsout.get('SpeedError').Values)))
  origin(k)=reuse(k);
 end
 assert(isequal(X{k,1}.t,X{k,2}.t)&&isequal(X{k,1}.ref,X{k,2}.ref))
 for h=1:2
  T=X{k,h};t=T.t;assert(all(isfinite(T{:,:}),'all')&&numel(t)==3334&&max(abs(t-(0:3333)'*.015))<1e-10);
  assert(max(abs(T.PLA-interp1([0 20 20.1 50],[from(k) from(k) to(k) to(k)],t)))<1e-8)
 end
end
load('../Reference/Hold_C0.mat','T');hold0=T;
save('check.mat','X','hold0','from','to','origin','tags','starts','frac','ids')

