root=fileparts(mfilename('fullpath')); addpath(fullfile(root,'../C3'));InitC3
addpath(fullfile(root,'../Takeoff'),'-end')
load(fullfile(root,'../FourWay/Start60.mat'),'initial');standard=initial;
load(fullfile(root,'../FourWay/Start64.mat'),'downTrim')
base=load(fullfile(here,'../Takeoff/Start40.mat'),'MWS');
models={'AGTF30SysDyn_C1','AGTF30SysDyn_C2','AGTF30_C2_IS','AGTF30_C2_RM','AGTF30_C3'};
ids=["C1","C2","IS","RM","C3"];
% Signed loss fractions always reference the original PLA60 trim.
cases=["Nominal","Delay05","Delay2","Loss05","Loss15","Excess05","Excess10","Clean","Grid62","Grid66","Clean62","Clean66","Down","CleanDown","FastRef","SlowRef"];
targets=[64*ones(1,8) 62 66 62 66 60 60 64 64];
fractions=[.1 .1 .1 .05 .15 -.05 -.10 0 .1 .1 0 0 .1 0 .1 .1];
starts=[20 20.5 22 20*ones(1,13)];
taus=[.685*ones(1,14) .3425 1.37];cases=[cases "TO" "TOloss" "Hold" "HoldLoss"];
targets=[targets 80 80 60 60];fractions=[fractions 0 .1 0 .1];starts=[starts 20 20 20 20];taus=[taus .685*ones(1,4)];
cases(15:16)=["FastClean","SlowClean"];fractions(15:16)=0;for k=15:16
 for h=[5 1:4]
 if ismember(k,[15 16])&&h<4,continue,end
 file=fullfile(root,cases(k)+"_"+ids(h)+".mat");if isfile(file),continue,end
 MWS=standard; if ismember(k,[13 14]),MWS=downTrim;elseif ismember(k,[17 18]),MWS=base.MWS;else,MWS.In.PLA(1,4:end)=targets(k);end
 onset=starts(k);loss=fractions(k)*standard.In.WfIC;RefTau=taus(k);mdl=models{h};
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
 blocks={pathOf('1209'),pathOf('1193'),pathOf('1203'),pathOf('821'),[sys '/Loss']}; tags={'C1_I','C1_Req','SpeedError','BeforeLoss','Injected'};

 for j=1:numel(tags)
 p=get_param(blocks{j},'PortHandles');
 set_param(p.Outport(1),'DataLogging','on','DataLoggingNameMode','Custom','DataLoggingName',tags{j})
 end

 r=sim(mdl,'ReturnWorkspaceOutputs','on','SignalLogging','on','SignalLoggingName','logsout');
 close_system(mdl,0)
 catch problem

 close_system(mdl,0);rethrow(problem)
 end
 save(file,'r','loss','onset','RefTau','mdl','MWS')
 end
end
