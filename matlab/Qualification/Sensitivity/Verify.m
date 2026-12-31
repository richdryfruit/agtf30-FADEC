% Independent checks on the saved training histories against the archived references.
load('../Histories.mat','X','ids','tags','from','to','frac')
V=table;
for h=1:2
 for k=1:8
  B=X{k,h};
  for g=1:9
   D=load(tags(k)+"_"+ids(h)+"_"+g+".mat");T=D.T;
   assert(isequal(T.t,B.t)&&isequal(T.PLA,B.PLA)&&isequal(T.ref,B.ref)&&all(isfinite(T{:,:}),'all'))
   assert(all(ismember(T.code,0:7)))
   if g==1
    V=[V;table(tags(k),ids(h),max(abs(T.F-B.F)),max(abs(T.e-B.e)),max(abs(T.u-B.u)),nnz(T.code~=B.code),'VariableNames',{'Case','ID','MaxThrustDiff','MaxSpeedErrorDiff','MaxDemandDiff','AuthorityMismatches'})];
   end
  end
 end
end
disp(V);writetable(V,'Replay.csv')
