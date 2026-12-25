InitStudy
load(fullfile(here,'LinearSweepData.mat'),'runs')
traces={runs{1}};
for h=1:2
 mdl=names{h}; MWS=initial;
 load_system(mdl)
 r=sim(mdl,'ReturnWorkspaceOutputs','on');
 a=r.out_Dyn; t=a.eng.Perf.Fnet.Time(:); y=a.eng.Perf.Fnet.Data(:);
 sig=@(n)reshape(r.logsout.get(n).Values.Data,[],1);
 e=sig('SpeedError'); weight=sig('Weight'); weighted=sig('WeightedError');
 I=r.C2_I.Data(:); req=r.C2_Request.Data(:); demand=a.cntrl.Wfdmd.Data(:); actual=a.act.Wfact.Data(:);
 code=a.cntrl.RegNum.Data(:); FF=r.C2_FF.Data(:); P=r.C2_P.Data(:);
 assert(isequal(t,results.C2.Time_s,a.act.Wfact.Time(:)) && isequal(a.in.PLA.Data(:),results.C2.PLA))
 assert(max(abs(req-(FF+(P+I))))<1e-10)
 T=table(t,y,e,I,P,FF,req,demand,actual,code,weight,weighted);
 if h==2
 T.expected=sig('Expected'); T.command=sig('Command'); T.residual=sig('Residual');
 assert(max(abs(e-T.command-T.residual))<1e-9)
 assert(max(abs(weighted-weight.*T.command-ResidualWeight*T.residual))<1e-9)
 else
 assert(max(abs(weighted-weight.*e))<1e-9)
 end
 assert(all(isfinite(T{:,:}),'all'))
 traces{h+1}=T;
 writetable(T,fullfile(here,[mdl '.csv']))
 close_system(mdl,0)
end
save(fullfile(here,'Study.mat'),'traces','RefTau','HalfErrorRPM','ResidualWeight')
PlotStudy

