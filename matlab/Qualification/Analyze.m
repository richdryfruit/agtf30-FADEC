load Histories.mat
R=table;L=table;names=["C0","C2-RM"];
for k=1:18
 t=X{k,1}.t;q=find(t>=20);x=t-20;pre=t>=15&t<20;last=t>=45;
 if frac(k)==0,U=X{k,1};elseif k==7,U=hold0;elseif k==18,U=X{5,1};else,U=X{2,1};end
 f0=mean(U.F(pre));ft=mean(U.F(last));step=abs(ft-f0);
 for h=1:2
  T=X{k,h};ia=trapz(t(q),abs(T.e(q)));rise=NaN;t90=NaN;os=NaN;scaled=NaN;
  if from(k)~=to(k)
   w=(T.F(q)-f0)/(ft-f0);
   i=find(w>=.1,1);j=find(w>=.9,1);
   if ~isempty(j),t90=x(q(j));rise=t90-x(q(i));end
   os=100*max(0,max(w)-1);scaled=ia/abs(T.ref(end)-T.ref(1));
  end
  if h==1,den=ia;dr=rise;assert(den>0);end
  if frac(k)==0,assert(rise>0&&dr>0);end
  a=T.code(q);delta=abs(T.req(q)-T.u(q));assert(all(ismember(a,0:7)))
  metrics=[from(k) to(k) frac(k) starts(k) f0 ft mean(T.F(last)) range(T.F(pre)) range(T.F(last)) abs(mean(T.F(last))-ft) ia rise t90 os ia/den rise/dr scaled nnz(a~=0) nnz(diff(a)) max(delta) trapz(t(q),delta) max(T.T4(q)) max(T.T45(q)) max(T.Fan(q)) max(T.LP(q)) max(T.HP(q)) min(T.FSM(q)) min(T.LSM(q)) min(T.HSM(q)) min(T.p(q)) max(T.p(q))];
  keys={'From','To','LossFraction','Onset','Initial','Target','Final','PreSpan','TailSpan','FinalAbsError','IAE','Rise','T90','Overshoot','RatioIAE','RatioRise','ErrorPerRPM','LimitedSamples','Switches','PeakGap','GapArea','T4','T45','Fan','LP','HP','SMFan','SMLPC','SMHPC','MinPs3','MaxPs3'};
  row=[table(tags(k),names(h),origin(k),'VariableNames',{'Case','ID','Source'}) array2table(metrics,'VariableNames',keys)];
  R=[R;row];
  b=[1;find(diff(a))+1];en=[b(2:end)-1;length(a)];m=length(b);
  L=[L;table(repmat(tags(k),m,1),repmat(names(h),m,1),a(b),x(q(b)),x(q(en)),en-b+1,'VariableNames',{'Case','ID','Code','First','Last','Samples'})];
 end
end
writetable(R,'Scores.csv');writetable(L,'Authority.csv');
C=table;O=table;
for ds=["Training","Validation","AllClean","Disturbed"]
 train=startsWith(R.Case,'TR');clean=R.LossFraction==0;
 switch ds
 case "Training",sel=train;case "Validation",sel=~train;case "AllClean",sel=clean;case "Disturbed",sel=~clean;
 end
 for id=["C0","C2-RM","Pooled"]
  a=sel&(R.ID==id|id=="Pooled");d=a&clean;
  if ds=="Disturbed",d=a&isfinite(R.Rise);end
  if id~="Pooled"&&ds~="Disturbed"
   O=[O;table(ds,id,mean(R.RatioIAE(a)),mean(R.Overshoot(d)),mean(R.RatioRise(d)),max(R.RatioIAE(a)),max(R.Overshoot(d)),max(R.RatioRise(d)),'VariableNames',{'Set','ID','J1','J2','J3','Worst1','Worst2','Worst3'})];
  end
  for kind=["Raw","C0Ratio","PerRPM"]
   switch kind
    case "Raw",u=R.IAE(d);v=R.Rise(d);
    case "C0Ratio",u=R.RatioIAE(d);v=R.RatioRise(d);
    case "PerRPM",u=R.ErrorPerRPM(d);v=R.Rise(d);
   end
   n=numel(u);pr=NaN;sr=NaN;low=NaN;high=NaN;
   if range(u)>0&&range(v)>0&&all(isfinite([u;v]))
    pr=corr(u,v);sr=corr(u,round(v,10),'type','Spearman');labels=R.Case(d);l=unique(labels);r=nan(size(l));
    for j=1:length(l),f=labels~=l(j);r(j)=corr(u(f),v(f));end
    low=min(r);high=max(r);
   end
   C=[C;table(ds,id,kind,n,pr,sr,low,high,'VariableNames',{'Set','ID','Scaling','N','Pearson','Spearman','LOOmin','LOOmax'})];
  end
 end
end
disp(O);disp(C(C.ID~="Pooled"&C.Set~="Disturbed"&C.Scaling~="PerRPM",:))
writetable(C,'Correlations.csv');writetable(O,'Objectives.csv')
