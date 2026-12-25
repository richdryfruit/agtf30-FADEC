% Run in a fresh session from this folder with AGTF30 and T-MATS installed.
InitStudy
models=[{'AGTF30SysDyn_C2'} names];
ids=["C2";"C2_IS";"C2_RM"];
traces=cell(3,1); loss=0.10*initial.In.WfIC;
assert(~any(cellfun(@bdIsLoaded,models)),'Use a fresh MATLAB session')
for h=1:3
 mdl=models{h}; MWS=initial; 
 disp(mdl);load_system(mdl)
 try
 pathOf=@(sid)getfullname(Simulink.ID.getHandle([mdl ':' sid]));
 sys=pathOf('833');
 delete_line(sys,'Wf delay/1','Wfact/1')
 add_block('simulink/Math Operations/Sum',[sys '/Delivery'],'Inputs','+-','Position',[400 250 430 280])
 add_block('simulink/Math Operations/Sum',[sys '/Loss'],'Inputs','+-','Position',[310 350 340 380])
 for j=1:2
 nm=['Edge' num2str(j)];
 add_block('simulink/Sources/Step',[sys '/' nm],'Time',num2str(20+15*(j-1)),'Before','0','After','loss','SampleTime','0','Position',[160 240+80*j 190 270+80*j])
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
 assert(all(isfinite(T{:,:}),'all') && isequal(pla,results.C2.PLA) && isequal(ref,results.C2.N1cReq))
 assert(max(abs(before-injected-fuel))<1e-10 && max(abs(injected-loss*(t>=20&t<35)))<1e-10)
 assert(isequal(t,r.logsout.get('SpeedError').Values.Time(:),a.act.Wfact.Time(:),a.cntrl.Wfdmd.Time(:)))
 if h==3,T.command=sig('CmdPart');T.residual=sig('Residual');T.weight=sig('Weight');T.weighted=sig('WeightedError');assert(max(abs(T.command+T.residual-e))<1e-9 && max(abs(T.weighted-T.command.*T.weight-T.residual))<1e-9);end
 traces{h}=T; disp([loss max(e) min(e) nnz(code | req~=demand)])
 writetable(T,fullfile(here,ids(h)+"_combined.csv"))
 save(fullfile(here,'Combined.mat'),'traces','ids','loss')
end
PlotCombined


