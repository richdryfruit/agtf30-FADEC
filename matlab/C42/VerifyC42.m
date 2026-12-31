% Verify the clean PLA 60 to 64 release case against frozen G36.
assert(bdIsLoaded('AGTF30_G36_Labeled'),'Run OpenC42 first.')
c42result=sim('AGTF30_G36_Labeled','ReturnWorkspaceOutputs','on');
c42a=c42result.out_Dyn;
c42ref=load(fullfile(fileparts(mfilename('fullpath')),'TR02_RM_36.mat'),'T');
c42err=[max(abs(c42a.eng.Perf.Fnet.Data(:)-c42ref.T.F)) max(abs(c42a.eng.SM.SMLPC.Data(:)-c42ref.T.LSM)) max(abs(c42a.cntrl.Wfdmd.Data(:)-c42ref.T.u))];
disp('Maximum absolute differences in thrust, LPC margin and demanded fuel')
disp(c42err)
assert(all(c42err<1e-7),'Replay differs from the archived G36 run.')
