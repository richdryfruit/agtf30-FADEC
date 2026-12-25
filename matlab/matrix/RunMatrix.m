% Fresh MATLAB session. Resume only with unchanged settings and model files.
InitStudy
models=[{'AGTF30SysDyn_C2'} names]; ids=["C2","IS","RM"];
assert(~any(cellfun(@bdIsLoaded,models)))
% Signed loss fractions always reference the original PLA60 trim.
cases=["Nominal","Delay05","Delay2","Loss05","Loss15","Excess05","Excess10","Clean","Grid62","Grid66","Clean62","Clean66","Down","CleanDown","FastRef","SlowRef"];
targets=[64*ones(1,8) 62 66 62 66 60 60 64 64];
fractions=[.1 .1 .1 .05 .15 -.05 -.10 0 .1 .1 0 0 .1 0 .1 .1];
starts=[20 20.5 22 20*ones(1,13)];
taus=[.685*ones(1,14) .3425 1.37];
standard=initial;
for k=1:numel(cases)
 goalPLA=targets(k); onset=starts(k); loss=fractions(k)*standard.In.WfIC; RefTau=taus(k);
 if goalPLA==60
  startPLA=64;
  if ~exist('downTrim','var')
   cfg=struct('UseExcel',0,'LoadBus',1,'ICPoint','auto','Alt',0,'MN',0,'dT',0,'N1ManEn',0,'WfManEn',0,'VBVManEn',0,'VAFNManEn',0);
   cfg.t=[0 10 20 20.1 50];cfg.PLA=[64 64 64 60 60];
   old=pwd; tmp=tempname;mkdir(tmp)
   for item=["+AGTF30","SimSetup","define_inputs.m","AGTF30SysSS.mdl","AGTF30_eng.mdl"]
    copyfile(fullfile(src,item),fullfile(tmp,item))
   end
   cd(tmp);downTrim=AGTF30.setup_simulation(cfg);cd(old)
   assert(abs(downTrim.In.WfIC-C2_Wf(C2_N1c==1642.8))<1e-6)
   save(fullfile(here,'DownTrim.mat'),'downTrim')
  end
  initial=downTrim;
 else
  startPLA=60;initial=standard;initial.In.PLA(1,4:end)=goalPLA;
 end
 for h=1:3
 if k>14 && h<3,continue,end
 file=fullfile(here,cases(k)+"_"+ids(h)+".mat");
 if isfile(file),continue,end
 mdl=models{h}; MWS=initial;
 fprintf('%s %s\n',cases(k),ids(h));load_system(mdl)
 try
 pathOf=@(sid)getfullname(Simulink.ID.getHandle([mdl ':' sid]));
 sys=pathOf('833');
 delete_line(sys,'Wf delay/1','Wfact/1')
 add_block('simulink/Math Operations/Sum',[sys '/Delivery'],'Inputs','+-','Position',[400 250 430 280])
 add_block('simulink/Math Operations/Sum',[sys '/Loss'],'Inputs','+-','Position',[310 350 340 380])
 for j=1:2
 nm=['Edge' num2str(j)];
 add_block('simulink/Sources/Step',[sys '/' nm],'Time',num2str(onset+15*(j-1)),'Before','0','After','loss','SampleTime','0','Position',[160 240+80*j 190 270+80*j])
 add_line(sys,[nm '/1'],['Loss/' num2str(j)])
 end
 add_line(sys,'Loss/1','Delivery/2')
 add_line(sys,'Wf delay/1','Delivery/1')
 add_line(sys,'Delivery/1','Wfact/1')
 blocks={pathOf('1203'),pathOf('821'),[sys '/Loss']}; tags={'SpeedError','BeforeLoss','Injected'};
 if h==3,blocks{4}=[mdl ctrl '/Weighted integration/Command error'];tags{4}='CmdPart';end
 for j=1:numel(tags)
 p=get_param(blocks{j},'PortHandles');
 set_param(p.Outport(1),'DataLogging','on','DataLoggingNameMode','Custom','DataLoggingName',tags{j})
 end

 r=sim(mdl,'ReturnWorkspaceOutputs','on','SignalLogging','on','SignalLoggingName','logsout');
 close_system(mdl,0)
 catch problem
 close_system(mdl,0);rethrow(problem)
 end
 a=r.out_Dyn;t=a.eng.Perf.Fnet.Time(:);
 sig=@(n)reshape(r.logsout.get(n).Values.Data,[],1);
 e=sig('SpeedError'); before=sig('BeforeLoss'); injected=sig('Injected');
 ref=a.cntrl.N1cReq.Data(:); pla=a.in.PLA.Data(:); fuel=a.act.Wfact.Data(:);
 thrust=a.eng.Perf.Fnet.Data(:); I=r.C2_I.Data(:); req=r.C2_Request.Data(:); demand=a.cntrl.Wfdmd.Data(:); code=a.cntrl.RegNum.Data(:);
 T=table(t,pla,ref,e,thrust,I,req,demand,before,injected,fuel,code);
 assert(all(isfinite(T{:,:}),'all') && pla(1)==startPLA && pla(end)==goalPLA)
 assert(max(abs(before-injected-fuel))<1e-10 && max(abs(injected-loss*(t>=onset&t<onset+15)))<1e-10)
 assert(isequal(t,r.logsout.get('SpeedError').Values.Time(:),a.act.Wfact.Time(:),a.cntrl.Wfdmd.Time(:)))
 if h==3,T.command=sig('CmdPart');T.residual=sig('Residual');T.weight=sig('Weight');T.weighted=sig('WeightedError');assert(max(abs(T.command+T.residual-e))<1e-9 && max(abs(T.weighted-T.command.*T.weight-T.residual))<1e-9);end

 sensors={r.out_S4.Tt,r.out_S45.Tt,r.out_FANmp.Nmech,r.out_HPCmp.Nmech,r.out_LPTmp.Nmech,a.eng.SM.SMFan,a.eng.SM.SMLPC,a.eng.SM.SMHPC};
 keys={'T4','T45','FanRPM','HPRPM','LPRPM','FanSM','LPCSM','HPCSM'};
 for i=1:8
  assert(isequal(sensors{i}.Time(:),t)); T.(keys{i})=sensors{i}.Data(:);
 end
 assert(all(isfinite(T{:,:}),'all') && all(diff(t)>0) && numel(t)==3334)
 save(file,'T','startPLA','goalPLA','loss','onset','RefTau','mdl','keys')
 end
end
ReportMatrix

