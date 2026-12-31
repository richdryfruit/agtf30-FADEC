Config
for h=1:2
 mdl=char(models(h));addLogs(mdl)
 for k=find(reuse=="")
 file=tags(k)+"_"+ids(h)+".mat";if isfile(file),continue,end
 trim="Trim"+from(k)+".mat";for w=1:150,if isfile(trim),break,end;pause(2);end
 load(trim,'MWS');MWS.In.PLA(1,4:end)=to(k);onset=20;loss=0;
 clear r;Simulink.sdi.clear;disp(file)
 r=sim(mdl,'ReturnWorkspaceOutputs','on');
 a=r.out_Dyn;v=@(x)x.Data(:);sig=@(n)v(r.logsout.get(n).Values);
 t=a.in.PLA.Time(:);T=table(t);T.PLA=v(a.in.PLA);T.F=v(a.eng.Perf.Fnet);T.ref=sig('N721');T.e=T.ref-sig('N722');
 T.req=sig('Request');T.u=v(a.cntrl.Wfdmd);T.fuel=v(a.act.Wfact);T.code=v(a.cntrl.RegNum);
 T.T4=v(r.out_S4.Tt);T.T45=v(r.out_S45.Tt);T.Fan=v(a.eng.Shaft.N_Fan);T.LP=v(a.eng.Shaft.N_LPC);T.HP=v(a.eng.Shaft.N_HPC);
 T.FSM=v(a.eng.SM.SMFan);T.LSM=v(a.eng.SM.SMLPC);T.HSM=v(a.eng.SM.SMHPC);T.p=v(a.sen.P.Ps3sen);
 assert(all(isfinite(T{:,:}),'all')&&numel(t)==3334&&T.PLA(1)==from(k)&&T.PLA(end)==to(k))
 assert(all(sig('Pulse')==0)&&all(MWS.Cntrl.Limit_En(:))&&all(v(a.in.MN)==0&v(a.in.Alt)==0&v(a.in.dT)==0))
 save(file,'T','MWS')
 end
 close_system(mdl,0)
end
