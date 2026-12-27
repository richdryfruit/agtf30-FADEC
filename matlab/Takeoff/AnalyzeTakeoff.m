here=fileparts(mfilename('fullpath'));
src=getenv('AGTF30_ROOT');
addpath(genpath(getenv('TMATS_LIBRARY')))
base=load(fullfile(here,'../Takeoff/Start40.mat'),'MWS','out_Dyn');
C=base.MWS.Cntrl;rating=C.Fn_mx(1,1);goal=.95*rating;
disp([rating goal C.N1_MAX C.N3_MAX C.Ps3_MAX C.T45_MAX C.T45_BET])
ids=["C1","C2","IS","RM"]; R=table; E=table; L=table; X=cell(4,1);
for h=1:4
 load(fullfile(here,ids(h)+".mat"),'r')
 a=r.out_Dyn;s=a.eng.Shaft; c=a.cntrl; m=a.eng.SM;
 t=a.eng.Perf.Fnet.Time(:); V=@(x)x.Data(:); sig=@(tag)V(r.logsout.get(tag).Values);
 T=table(t); T.PLA=V(a.in.PLA);T.Fnet=V(a.eng.Perf.Fnet);T.Fcmd=V(c.FnReq_calc);
 T.Nreq=V(c.N1cReq);T.Error=sig('SpeedError'); T.Req=sig('Request');T.I=sig('Integral');
 T.Demand=V(c.Wfdmd);T.Actual=V(a.act.Wfact);T.Code=V(c.RegNum);
 T.T4=V(r.out_S4.Tt);T.T45=V(r.out_S45.Tt);T.T5=V(r.out_S5.Tt);T.T45sen=V(a.sen.T.T45sen);T.T45Lim=V(c.T45Lim);
 T.Fan=V(s.N_Fan);T.LP=V(s.N_LPC);T.HP=V(s.N_HPC);
 T.LPacc=V(s.Ndot_LPC);T.HPacc=V(s.Ndot_HPC);
 T.FanSM=V(m.SMFan);T.LPCSM=V(m.SMLPC);T.HPCSM=V(m.SMHPC);
 T.Ps3=V(a.sen.P.Ps3sen);T.Ps3Min=V(c.Ps3Lim);T.WfPs3=T.Demand./T.Ps3;T.WfPs3Lim=V(c.WfqPs3Lim);
 T.VBV=V(a.act.VBVact);T.VAFN=V(a.act.VAFNact);T.VBVdmd=V(c.VBVdmd);T.VAFNdmd=V(c.VAFNdmd);
 T.FanSen=V(a.sen.N.N1sen);T.CoreSen=V(a.sen.N.N3sen);
 assert(all(isfinite(T{:,:}),'all') && all(diff(t)>0) && isequal(t,base.out_Dyn.eng.Perf.Fnet.Time(:)))
 assert(isequal(T.PLA,base.out_Dyn.in.PLA.Data(:)) && abs(T.Fcmd(end)-rating)<1e-6)
 assert(all(V(a.in.MN)==0 & V(a.in.Alt)==0 & V(a.in.dT)==0))
 if h>1,T.FF=V(r.C2_FF);end
 if h>2,T.Weight=sig('Weight');T.Weighted=sig('WeightedError');end
 if h==4,T.Command=sig('Command');T.Residual=sig('Residual');end
 X{h}=T;writetable(T,fullfile(here,ids(h)+"_history.csv"))
 y=T.Fnet;pre=t>=15&t<20;post=t>=20;deadline=post&t<=25;J=find(t<=25,1,'last');
 D=table(ids(h),'VariableNames',{'ID'}); D.Idle=mean(y(pre));D.IdleSpan=range(y(pre));D.IdlePct=100*D.Idle/rating;
 D.Final=mean(y(t>=45));D.Peak=max(y(post));D.LastBefore_s=t(J);D.LastBefore_lbf=y(J);D.MaxBy5=max(y(deadline));D.MaxRatingBy5=D.MaxBy5/.95;
 refs=[rating mean(base.out_Dyn.eng.Perf.Fnet.Data(t>=45)) 30000 28622];
 nm=["Schedule","Baseline","Class","HotDay"];
 for i=1:4
  ix=find(post&y>=.95*refs(i),1);br=[NaN NaN NaN];
  if ~isempty(ix),br=[t(ix-1)-20 t(ix)-20 interp1(y(ix-1:ix),t(ix-1:ix),.95*refs(i))-20];end
  D.(nm(i)+"Prev")=br(1);D.(nm(i)+"Hit")=br(2);D.(nm(i)+"Interp")=br(3);
 end
 D.Fuel5=trapz(t(deadline),T.Actual(deadline));D.FuelPost=trapz(t(post),T.Actual(post));
 D.ReqMismatch=max(abs(T.Req(post)-T.Demand(post)));D.LimitedSamples=nnz(T.Code(post)~=0);
 R=[R;D];
 for window=["Full","Pre","Five","Post","Final"]
 switch window
 case "Full",q=1:numel(t);case "Pre",q=find(pre);case "Five",q=find(deadline);case "Post",q=find(post);case "Final",q=find(t>=45);end
 fields=string(T.Properties.VariableNames(2:end))'; n=numel(fields);A=zeros(n,5);
 for j=1:n
 v=T.(fields(j));[lo,l]=min(v(q));[hi,u]=max(v(q));A(j,:)=[lo t(q(l)) hi t(q(u)) mean(v(q))];
 end
 E=[E;[table(repmat(ids(h),n,1),repmat(window,n,1),fields,'VariableNames',{'ID','Window','Signal'}),array2table(A,'VariableNames',{'Min','MinTime','Max','MaxTime','Mean'})]];
 end
 k=[1;find(diff(T.Code)~=0)+1]; z=[k(2:end)-1;numel(t)];
 L=[L;table(repmat(ids(h),numel(k),1),T.Code(k),t(k),t(z),z-k+1,'VariableNames',{'ID','Code','First','Last','Samples'})];
end
writetable(R,fullfile(here,'Timing.csv'));writetable(L,fullfile(here,'Selector.csv'));writetable(E,fullfile(here,'Protection.csv'));
PlotTakeoff
