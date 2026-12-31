 r=sim(mdl,'ReturnWorkspaceOutputs','on');
 a=r.out_Dyn;v=@(x)x.Data(:);sig=@(n)v(r.logsout.get(n).Values);
 t=a.in.PLA.Time(:);T=table(t);T.PLA=v(a.in.PLA);T.F=v(a.eng.Perf.Fnet);T.ref=sig('N721');T.e=T.ref-sig('N722');
 T.req=sig('Request');T.u=v(a.cntrl.Wfdmd);T.fuel=v(a.act.Wfact);T.code=v(a.cntrl.RegNum);
 T.T4=v(r.out_S4.Tt);T.T45=v(r.out_S45.Tt);T.Fan=v(a.eng.Shaft.N_Fan);T.LP=v(a.eng.Shaft.N_LPC);T.HP=v(a.eng.Shaft.N_HPC);
 T.FSM=v(a.eng.SM.SMFan);T.LSM=v(a.eng.SM.SMLPC);T.HSM=v(a.eng.SM.SMHPC);T.p=v(a.sen.P.Ps3sen);
 T.pulse=sig('Pulse');assert(all(isfinite(T{:,:}),'all')&&abs(t(end)-cfg.t(end))<.016&&all(MWS.Cntrl.Limit_En(:)))
 assert(all(abs(v(a.in.MN)-cond(1))<1e-8&abs(v(a.in.Alt)-cond(2))<1e-6&abs(v(a.in.dT)-cond(3))<1e-8))
 assert(max(abs(T.PLA-interp1(cfg.t,cfg.PLA,t)))<1e-6)
 assert(max(abs(T.pulse-loss*(t>=onset&t<onset+15)))<1e-9)
 T.P=sig('A1204');T.I=sig('A1209');T.FF=sig('A1220');T.cmd=sig('A1229');T.res=sig('A1233');T.weighted=sig('A1235');T.weight=sig('A1236');
 assert(max(abs(T.e-T.cmd-T.res))<1e-8 && max(abs(T.weighted-T.res-T.weight.*T.cmd))<1e-8)
 assert(max(abs(T.req-T.P-T.I-T.FF))<1e-8)
 bp=[min(C2_N1c) max(C2_N1c)];save(file,'T','cond','bp','loss','onset')

