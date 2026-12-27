function T=traceC3(r)
a=r.out_Dyn; v=@(x)x.Data(:);t=a.in.PLA.Time(:);
T=table(t);T.PLA=v(a.in.PLA);T.req=v(r.C2_Request);T.u=v(a.cntrl.Wfdmd);T.fuel=v(a.act.Wfact);
T.s=v(a.sen.T.T45sen);T.p=v(a.sen.P.Ps3sen);T.n=v(a.sen.N.N3sen);
T.T4=v(r.out_S4.Tt);T.T45=v(r.out_S45.Tt);T.air=v(r.out_S36.W);T.F=v(a.eng.Perf.Fnet);
T.code=v(a.cntrl.RegNum);T.Fan=v(a.eng.Shaft.N_Fan);T.HP=v(a.eng.Shaft.N_HPC);T.LP=v(a.eng.Shaft.N_LPC);
T.FSM=v(a.eng.SM.SMFan);T.LSM=v(a.eng.SM.SMLPC);T.HSM=v(a.eng.SM.SMHPC);
T.I=v(r.C2_I);T.Prop=v(r.C2_P);T.FF=v(r.C2_FF);
assert(all(isfinite(T{:,:}),'all')&&max(abs(diff(t)-.015))<1e-9)
end
