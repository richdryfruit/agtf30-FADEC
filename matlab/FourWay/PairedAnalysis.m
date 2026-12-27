here=fileparts(mfilename('fullpath'));
P=readtable(fullfile(here,'Performance.csv'),'TextType','string');
B=readtable(fullfile(here,'OriginalPerformance.csv'),'TextType','string');
assert(isequaln(P(P.Controller~="C1",:),B))
H=P(:,1:3); H.PairedIAE=nan(height(P),1); H.PeakDisturbanceRPM=H.PairedIAE; H.RiseOrFall_s=H.PairedIAE;H.Settle_s=H.PairedIAE;
for j=1:height(P)
 if P.Controller(j)=="RM" && any(P.Case(j)==["FastRef","SlowRef"]),continue,end
 A=load(fullfile(here,P.SourceRun(j)+".mat"));T=A.T;t=T.t;
 ix=find(P.Controller==P.Controller(j)&P.StartPLA==P.StartPLA(j)&P.EndPLA==P.EndPLA(j)&P.Loss_lbm_s==0);
 assert(isscalar(ix))
 U=load(fullfile(here,P.SourceRun(ix)+".mat")); assert(isequal(U.T.ref,T.ref))
 q=t>=20; delta=abs(T.e(q)-U.T.e(q));
 H.PairedIAE(j)=trapz(t(q),delta);H.PeakDisturbanceRPM(j)=max(delta);
 if P.Loss_lbm_s(j)==0
  z=(T.thrust-P.InitialThrust(j))/(P.CleanFinalThrust(j)-P.InitialThrust(j));
  H.RiseOrFall_s(j)=t(find(q&z>=.9,1))-t(find(q&z>=.1,1));
  last=find(q&abs(z-1)>.02,1,'last');
  if last<numel(t),H.Settle_s(j)=t(last+1)-20;end
 end
end
writetable(H,fullfile(here,'Paired.csv'))
disp(H(29:32,:))
