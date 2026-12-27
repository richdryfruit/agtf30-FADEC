root=fileparts(mfilename('fullpath'));addpath(fullfile(root,'../C3'));InitC3
load(fullfile(here,'Fit.mat'),'coef','G')
ids=["C1","C2","IS","RM","C3"]; names=["C1","C2","C2-IS","C2-RM","C3"];
cases=["Clean","Clean62","Clean66","CleanDown","Hold","TO","FastClean","SlowClean","Nominal","Delay05","Delay2","Loss05","Loss15","Excess05","Excess10","Grid62","Grid66","Down","HoldLoss","TOloss","FastRef","SlowRef"];
match=[1:8 ones(1,7) 2:8];X=cell(22,5);M=table;P=table;L=table;
for k=1:22
 for h=1:5
 if any(k==[7 8 21 22])&&h<4,continue,end
 load(fullfile(root,cases(k)+"_"+ids(h)+".mat"),'r','loss','onset','RefTau','MWS')
 a=r.out_Dyn;v=@(x)x.Data(:);sig=@(n)v(r.logsout.get(n).Values);
 t=vTime(a.in.PLA);q=t>=20;pre=t>=15&t<20;last=t>=45;d=t>=onset&t<onset+15;z=t>=onset+15;
 T=table(t);T.PLA=v(a.in.PLA);T.F=v(a.eng.Perf.Fnet);T.e=sig('SpeedError');T.ref=v(a.cntrl.N1cReq);
 T.req=sig('C1_Req');T.I=sig('C1_I');T.u=v(a.cntrl.Wfdmd);T.fuel=v(a.act.Wfact);T.code=v(a.cntrl.RegNum);
 T.s=v(a.sen.T.T45sen);T.p=v(a.sen.P.Ps3sen);T.n=v(a.sen.N.N3sen);T.T4=v(r.out_S4.Tt);T.T45=v(r.out_S45.Tt);T.T5=v(r.out_S5.Tt);
 T.Fan=v(a.eng.Shaft.N_Fan);T.LP=v(a.eng.Shaft.N_LPC);T.HP=v(a.eng.Shaft.N_HPC);
 T.FSM=v(a.eng.SM.SMFan);T.LSM=v(a.eng.SM.SMLPC);T.HSM=v(a.eng.SM.SMHPC);
 T.Tmargin=v(a.cntrl.T45Lim);T.VBV=v(a.act.VBVact);T.VAFN=v(a.act.VAFNact);T.HPa=v(a.eng.Shaft.Ndot_HPC);T.LPa=v(a.eng.Shaft.Ndot_LPC);T.ratio=T.u./T.p;
 assert(all(isfinite(T{:,:}),'all')&&max(abs(sig('BeforeLoss')-loss*d-T.fuel))<1e-9&&all(diff(t)>0)&&all(MWS.Cntrl.Limit_En(:)))
 assert(all(v(a.in.MN)==0&v(a.in.Alt)==0&v(a.in.dT)==0))
 T.gov=T.req;
 if h==5
 T.gov=sig('Governed');T.fc=sig('Forecast45');assert(max(abs(T.gov-min(T.req,max(.74,T.req-max(0,T.fc-soft)/B(end)))))<1e-6)
 j=find(q&t<=30);u=T.u;
 A=[ones(size(j)) T.s(j-1) T.p(j-1) T.n(j-1) u(j-1) u(j-6) u(j-11) T.gov(j)];
 Y=[T.T4(j+10) T.T45(j+10)];pred=A*G;assert(max(abs(pred(:,2)-T.fc(j)-B(end)*(T.gov(j)-T.req(j))))<1e-5)
 J=[T.s T.p T.n u];sens=[ones(size(j)) J(j,:) J(j,:)-J(j-4,:)]*coef;
 T.pred=nan(size(t));T.pred(j+10)=pred(:,2);
 for mode=["Governor","Sensor"]
 if mode=="Governor",err=pred-Y;else,err=sens-Y;end
 P=[P;table(cases(k),mode,mean(abs(err(:,1))),mean(abs(err(:,2))),sqrt(mean(err(:,2).^2)),mean(err(:,2)),max(-err(:,2)),mean(abs(T.s(j)-Y(:,2))),soft,'VariableNames',{'Case','Model','MAE4','MAE45','RMSE45','Bias45','Under45','Hold45','Soft'})];
 end
 end
 X{k,h}=T;U=X{match(k),h};assert(isequal(U.t,t)&&isequal(U.ref,T.ref)&&isequal(U.PLA,T.PLA))
 if h>1&&~isempty(X{k,1}),assert(isequal(X{k,1}.PLA,T.PLA));end
 delta=abs(T.e-U.e);T.delta=delta;X{k,h}=T;
 rec=NaN;if loss~=0,jj=find(z&delta>1,1,'last');if isempty(jj),rec=0;elseif jj<numel(t)&&t(jj+1)<=t(end)-1,rec=t(jj+1)-onset-15;end,end
 hit=NaN;lo=NaN;hi=NaN;f5=NaN;
 if any(k==[6 20])
 assert(abs(a.cntrl.FnReq_calc.Data(end)-31745)<1e-5)
 ix=find(q&T.F>=30157.75,1);if ~isempty(ix),lo=t(ix-1)-20;hi=t(ix)-20;hit=interp1(T.F(ix-1:ix),t(ix-1:ix),30157.75)-20;end
 f5=interp1(t,T.F,25);
 end
 row=table(cases(k),names(h),T.PLA(1),T.PLA(end),loss,onset,RefTau,mean(T.F(pre)),mean(T.F(last)),trapz(t(q),abs(T.e(q))),trapz(t(q),delta(q)),max(delta(d)),trapz(t(z),delta(z)),max(delta(z)),rec,mean(T.e(last)),lo,hi,hit,f5,max(T.F(q)),nnz(T.code(q)~=0),nnz(T.req(q)-T.gov(q)>1e-8),trapz(t(q),T.fuel(q)),'VariableNames',{'Case','ID','From','To','Loss','Onset','Tau','Initial','Final','IAE','Paired','PulsePeak','RecoveryArea','RestorePeak','Recovery','FinalError','Prev','Hit','Interp','F5','Peak','Limited','Capped','Fuel'});
 for nm=["T4","T45","T5","Fan","LP","HP","p","HPa","LPa","VBV","VAFN","ratio","fuel","u","FSM","LSM","HSM","Tmargin"]
 val=T.(nm);row.("min"+nm)=min(val(q));row.("max"+nm)=max(val(q));
 end
 M=[M;row];b=[1;find(diff(T.code))+1];en=[b(2:end)-1;numel(t)];L=[L;table(repmat(cases(k),size(b)),repmat(names(h),size(b)),T.code(b),t(b),t(en),'VariableNames',{'Case','ID','Code','First','Last'})];
 end
 disp(cases(k))
end
save(fullfile(root,'Study.mat'),'M','P','L','X','names','cases','soft')
for nm=["M","P","L"],writetable(eval(nm),fullfile(root,nm+".csv"));end
function t=vTime(x),t=x.Time(:);end
