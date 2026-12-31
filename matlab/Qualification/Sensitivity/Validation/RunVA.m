Config
dest=fullfile(root,'Sensitivity','Validation');cache=fullfile(dest,"worker"+worker);
if ~isfolder(cache),mkdir(cache);end
cd(cache);addpath(dest);load(fullfile(root,'Histories.mat'),'X')
jobs={[0 36],[1 22],[24 39],[35 39]};
for g=jobs{worker}
 h=1+(g>0);mdl=char(models(h));if g==36,mdl='AGTF30_C42_G36';end
 addLogs(mdl)
 G=[1 1 .685 1 1];RefTau=.685;ResidualWeight=1;
 if g>1
 load(fullfile(dest,"job"+g+".mat"),'G')
 assert(all(G(g,1:2)==1));RefTau=G(g,3);ff=G(g,4);ResidualWeight=G(g,5);
 tab=getfullname(Simulink.ID.getHandle([mdl ':1220']));
 if g==36,assert(contains(get_param(tab,'Table'),'0.575'));else,set_param(tab,'Table','MWS.In.WfIC+ff*(C2_Wf-MWS.In.WfIC)');end
 end
 ks=9:18;if g==39,ks=ks(worker-2:2:end);end
 for k=ks
 if from(k)==60,MWS=initial;else,load(fullfile(root,"Trim"+from(k)+".mat"),'MWS');end
 MWS.In.PLA(1,4:end)=to(k);onset=starts(k);loss=frac(k)*initial.In.WfIC;
 file=fullfile(dest,tags(k)+"_"+g+".mat");if isfile(file),continue,end
 clear sig a r;disp(file)
 r=sim(mdl,'ReturnWorkspaceOutputs','on');
 a=r.out_Dyn;v=@(x)x.Data(:);sig=@(n)v(r.logsout.get(n).Values);
 t=a.in.PLA.Time(:);T=table(t);T.PLA=v(a.in.PLA);T.F=v(a.eng.Perf.Fnet);T.ref=sig('N721');T.e=T.ref-sig('N722');
 T.req=sig('Request');T.u=v(a.cntrl.Wfdmd);T.fuel=v(a.act.Wfact);T.code=v(a.cntrl.RegNum);
 T.T4=v(r.out_S4.Tt);T.T45=v(r.out_S45.Tt);T.Fan=v(a.eng.Shaft.N_Fan);T.LP=v(a.eng.Shaft.N_LPC);T.HP=v(a.eng.Shaft.N_HPC);
 T.FSM=v(a.eng.SM.SMFan);T.LSM=v(a.eng.SM.SMLPC);T.HSM=v(a.eng.SM.SMHPC);T.p=v(a.sen.P.Ps3sen);
 assert(all(isfinite(T{:,:}),'all')&&numel(t)==3334&&T.PLA(1)==from(k)&&T.PLA(end)==to(k))
 assert(max(abs(sig('Pulse')-loss*(t>=onset & t<onset+15)))<1e-10&&all(MWS.Cntrl.Limit_En(:))&&all(v(a.in.MN)==0&v(a.in.Alt)==0&v(a.in.dT)==0))
 B=X{k,h};assert(isequal(B.ref,T.ref)&&isequal(B.PLA,T.PLA))
 if g<2,disp(max(abs(T.F-B.F)));end
 save('tmp.mat','T','G','g','k','h','loss','onset');movefile('tmp.mat',file);
 end
 close_system(mdl,0)
end
