Config
dest=fullfile(root,'Sensitivity','LPC42');cache=fullfile(dest,"worker"+worker);
if ~isfolder(cache),mkdir(cache);end
cd(cache);addpath(dest);load(fullfile(root,'Histories.mat'),'X')
h=2;mdl=char(models(h));addLogs(mdl);
sys=getfullname(Simulink.ID.getHandle([mdl ':720']));
ctrl={'Set Point Controller (PI)','C2_feedforward_PI'};
for j=1:2
 z={'Kp','Ki'};s=[z{j} ' Scheduler'];nm=['Scale' z{j}];dst=[ctrl{h} '/' num2str(j+3)];
 delete_line(sys,[s '/1'],dst)
 add_block('simulink/Math Operations/Gain',[sys '/' nm],'Gain','1')
 add_line(sys,[s '/1'],[nm '/1']);add_line(sys,[nm '/1'],dst)
end
tab=getfullname(Simulink.ID.getHandle([mdl ':1220']));
set_param(tab,'Table','MWS.In.WfIC+ff*(C2_Wf-MWS.In.WfIC)')
for g=22+2*(worker-5)
 load(fullfile(dest,"job"+g+".mat"),'G')
 RefTau=G(g,3);ff=G(g,4);ResidualWeight=G(g,5);
set_param(mdl,'EnableMultiTasking','off');for div=[4]
set_param(mdl,'FixedStep',sprintf('MWS.In.Ts/%d',div))
for k=5:7
 if from(k)==60,MWS=initial;else,load(fullfile(root,"Trim"+from(k)+".mat"),'MWS');end
 MWS.In.PLA(1,4:end)=to(k);onset=20;loss=frac(k)*initial.In.WfIC;
 file=fullfile(dest,tags(k)+"_"+ids(h)+"_Fine"+g+".mat");if isfile(file),continue,end
 set_param([sys '/ScaleKp'],'Gain',sprintf('%.15g',G(g,1)));set_param([sys '/ScaleKi'],'Gain',sprintf('%.15g',G(g,2)))
 clear sig a r;disp(file)
 r=sim(mdl,'ReturnWorkspaceOutputs','on');
 a=r.out_Dyn;v=@(x)x.Data(:);sig=@(n)v(r.logsout.get(n).Values);
 t=a.eng.SM.SMLPC.Time(:);v=@(x)interp1(x.Time(:),x.Data(:),t,'previous','extrap');sig=@(n)v(r.logsout.get(n).Values);T=table(t);T.PLA=v(a.in.PLA);T.F=v(a.eng.Perf.Fnet);T.ref=sig('N721');T.e=T.ref-sig('N722');
 T.req=sig('Request');T.u=v(a.cntrl.Wfdmd);T.fuel=v(a.act.Wfact);T.code=v(a.cntrl.RegNum);
 T.T4=v(r.out_S4.Tt);T.T45=v(r.out_S45.Tt);T.Fan=v(a.eng.Shaft.N_Fan);T.LP=v(a.eng.Shaft.N_LPC);T.HP=v(a.eng.Shaft.N_HPC);
 T.FSM=v(a.eng.SM.SMFan);T.LSM=v(a.eng.SM.SMLPC);T.HSM=v(a.eng.SM.SMHPC);T.p=v(a.sen.P.Ps3sen);
 assert(all(isfinite(T{:,:}),'all')&&all(MWS.Cntrl.Limit_En(:)))
 if k==5&&div==1,disp(fieldnames(a.act));disp(fieldnames(a.eng));disp(fieldnames(a.cntrl));end
 save(file,'T','div','k','h','a','-v7')
end
end
end;close_system(mdl,0)
