dest=fileparts(mfilename('fullpath'));addpath(fullfile(dest,'../..'));Config
mdl=char(models(2));load_system(mdl)
tab=getfullname(Simulink.ID.getHandle([mdl ':1220']));
set_param(tab,'Table','MWS.In.WfIC+0.575*(C2_Wf-MWS.In.WfIC)')
out=fullfile(dest,'AGTF30_C42_G36.slx');
assert(~isfile(out));save_system(mdl,out);bdclose('all')
InitG36
r=sim(mdl,'ReturnWorkspaceOutputs','on');B=load(fullfile(dest,'TR02_RM_36.mat'),'T');
a=r.out_Dyn;err=[max(abs(a.eng.Perf.Fnet.Data(:)-B.T.F)) max(abs(a.eng.SM.SMLPC.Data(:)-B.T.LSM)) max(abs(a.cntrl.Wfdmd.Data(:)-B.T.u))];
disp(err);assert(max(err)<1e-7);writematrix(err,fullfile(dest,'G36Replay.csv'));close_system(mdl,0)
