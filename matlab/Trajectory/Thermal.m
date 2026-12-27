root=fileparts(mfilename('fullpath'));addpath(genpath(getenv('TMATS_LIBRARY')))
load(fullfile(root,'../C3/Fit.mat'),'G','coef')
E=readtable(fullfile(root,'Equilibrium.csv'));assert(all(diff(E.N1c_rpm)>0))
keys=["TO","TOloss","Clean","Nominal"];labels=["Idle to takeoff","Takeoff with fuel loss","PLA 60 to 64","PLA 60 to 64 with loss"];
M=table;P=table;D=cell(1,4);
for h=1:4
 load(fullfile(root,'../Five',keys(h)+"_RM.mat"),'r','MWS')
 V=@(x)x.Data(:);a=r.out_Dyn;t=a.in.PLA.Time(:);x=t-20;
 T=table(x);T.Nc=V(r.out_FANmp.Nc);T.Ref=V(a.cntrl.N1cReq);T.T4=V(r.out_S4.Tt);T.T45=V(r.out_S45.Tt);T.S=V(a.sen.T.T45sen);T.F=V(a.eng.Perf.Fnet);T.Code=V(a.cntrl.RegNum);T.u=V(a.cntrl.Wfdmd);T.fuel=V(a.act.Wfact);T.req=V(r.C2_Request);
 C=MWS.Cntrl;assert(all(V(a.in.MN)==0&V(a.in.Alt)==0&V(a.in.dT)==0))
 lim=C.T45_BET;T.limit=lim+0*x;T.err=V(a.cntrl.T45Lim);
 assert(max(abs(T.err-(lim-T.S)*255/256))<.001)
 T.eq45=interp1(E.N1c_rpm,E.T45,T.Nc);T.eq4=interp1(E.N1c_rpm,E.T4,T.Nc);
 J=[T.S V(a.sen.P.Ps3sen) V(a.sen.N.N3sen) T.u];j=(12:height(T)-10)';
 A=[ones(size(j)) J(j-1,:) T.u(j-6) T.u(j-11) T.req(j)]*G;
 B=[ones(size(j)) J(j,:) J(j,:)-J(j-4,:)]*coef;
 T.cand=nan(size(x));T.sensor=T.cand;T.hold=T.cand;
 T.cand(j+10)=A(:,2);T.sensor(j+10)=B(:,2);T.hold(j+10)=T.S(j);
 T.resC=T.T45-T.cand;T.resS=T.T45-T.sensor;
 assert(all(isfinite(T{:,1:12}),'all'));D{h}=T;writetable(T,fullfile(root,keys(h)+".csv"))
 i=find(x>=0&x<15);z=find(x>=15);b=find(x>=0&T.Code==2,1);f=find(x>=0&T.F>=30157.75,1);
 if ~isempty(b),disp([x(b) T.T45(b) T.S(b) T.F(b) mean(T.Code(i)==2)]);end
 if ~isempty(f),disp([x(f) T.T45(f) T.S(f)]);end
 for phase=1:2
 q=i;if phase==2,q=z;end
 [peak,k]=max(T.T45(q));k=q(k);[sp,l]=max(T.S(q));l=q(l);
 [gap,g]=max(T.T45(q)-T.S(q));g=q(g);
 row=table(keys(h),phase,peak,x(k),T.S(k),sp,x(l),gap,x(g),max(T.T45(q)-T.eq45(q),[],'omitnan'),max(T.T4(q)),max(T.F(q)),nnz(T.Code(q)==2),sum(T.Code(q)==2)/numel(q),T.resC(k),T.resS(k),'VariableNames',{'Case','Phase','Peak45','Time','SensorAtPeak','PeakSensor','SensorTime','MaxGap','GapTime','AboveEq','Peak4','PeakF','Count2','Share2','CandidateResidualAtPeak','SensorResidualAtPeak'});
 M=[M;row];
 end
 for phase=1:3
 qs={find(x>=.15&x<=10.15),find(x>=15&x<16),find(x>=15&x<25)};q=qs{phase};
 for model=["cand","sensor","hold"]
 e=T.T45(q)-T.(model)(q);P=[P;table(keys(h),phase,model,mean(abs(e)),max(e),min(e),'VariableNames',{'Case','Phase','Model','MAE','MaxResidual','MinResidual'})];
 end
 end
end
writetable(M,fullfile(root,'Summary.csv'));writetable(P,fullfile(root,'Forecast.csv'));save(fullfile(root,'Thermal.mat'),'D','E','lim','labels')
