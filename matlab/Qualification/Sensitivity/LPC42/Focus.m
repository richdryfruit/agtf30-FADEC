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
for g=34:39
 job=fullfile(dest,"job"+g+".mat");
 for waitstep=1:900,if isfile(job),break,end;pause(1);end
 load(job,'G')
 RefTau=G(g,3);ff=G(g,4);ResidualWeight=G(g,5);
 for k=worker:4:8
 if from(k)==60,MWS=initial;else,load(fullfile(root,"Trim"+from(k)+".mat"),'MWS');end
 MWS.In.PLA(1,4:end)=to(k);onset=20;loss=frac(k)*initial.In.WfIC;
 file=fullfile(dest,tags(k)+"_"+ids(h)+"_"+g+".mat");if isfile(file),continue,end
 set_param([sys '/ScaleKp'],'Gain',sprintf('%.15g',G(g,1)));set_param([sys '/ScaleKi'],'Gain',sprintf('%.15g',G(g,2)))
 clear sig a r;disp(file)
 r=sim(mdl,'ReturnWorkspaceOutputs','on');
 a=r.out_Dyn;v=@(x)x.Data(:);sig=@(n)v(r.logsout.get(n).Values);
 t=a.in.PLA.Time(:);T=table(t);T.PLA=v(a.in.PLA);T.F=v(a.eng.Perf.Fnet);T.ref=sig('N721');T.e=T.ref-sig('N722');
 T.req=sig('Request');T.u=v(a.cntrl.Wfdmd);T.fuel=v(a.act.Wfact);T.code=v(a.cntrl.RegNum);
 T.T4=v(r.out_S4.Tt);T.T45=v(r.out_S45.Tt);T.Fan=v(a.eng.Shaft.N_Fan);T.LP=v(a.eng.Shaft.N_LPC);T.HP=v(a.eng.Shaft.N_HPC);
 T.FSM=v(a.eng.SM.SMFan);T.LSM=v(a.eng.SM.SMLPC);T.HSM=v(a.eng.SM.SMHPC);T.p=v(a.sen.P.Ps3sen);
 assert(all(isfinite(T{:,:}),'all')&&numel(t)==3334&&T.PLA(1)==from(k)&&T.PLA(end)==to(k))
 assert(max(abs(sig('Pulse')-loss*(t>=20 & t<35)))<1e-10&&all(MWS.Cntrl.Limit_En(:))&&all(v(a.in.MN)==0&v(a.in.Alt)==0&v(a.in.dT)==0))
 B=X{k,h};assert(isequal(B.ref,T.ref)&&isequal(B.PLA,T.PLA))
 save('tmp.mat','T','G','g','k','h');movefile('tmp.mat',file);
 end
end
close_system(mdl,0)
