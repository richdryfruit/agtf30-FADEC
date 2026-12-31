function addLogs(mdl)
warning('off','Simulink:blocks:AssumingDefaultSimStateForSFcn');mdl=char(mdl);load_system(mdl)
set_param(mdl,'SignalInfNanChecking','error','SignalLogging','on','SignalLoggingName','logsout','SaveState','off','StateSaveName','xout','SaveFormat','Structure')
 pathOf=@(sid)getfullname(Simulink.ID.getHandle([mdl ':' sid]));
 sys=pathOf('833');
 delete_line(sys,'Wf delay/1','Wfact/1')
 add_block('simulink/Math Operations/Sum',[sys '/Delivery'],'Inputs','+-','Position',[400 250 430 280])
 add_block('simulink/Math Operations/Sum',[sys '/Loss'],'Inputs','+-','Position',[310 350 340 380])
 for j=1:2
 nm=['Edge' num2str(j)];
 add_block('simulink/Sources/Step',[sys '/' nm],'Time',sprintf('onset+%d',15*(j-1)),'Before','0','After','loss','SampleTime','0','Position',[160 240+80*j 190 270+80*j])
 add_line(sys,[nm '/1'],['Loss/' num2str(j)])
 end
 add_line(sys,'Loss/1','Delivery/2')
 add_line(sys,'Wf delay/1','Delivery/1')
 add_line(sys,'Delivery/1','Wfact/1')
ph=get_param([sys '/Loss'],'PortHandles');
set_param(ph.Outport(1),'DataLogging','on','DataLoggingNameMode','Custom','DataLoggingName','Pulse')
for sid=[721 722]
 p=get_param(pathOf(num2str(sid)),'PortHandles');
 set_param(p.Outport(1),'DataLogging','on','DataLoggingNameMode','Custom','DataLoggingName',sprintf('N%d',sid))
end

p=get_param(pathOf('720'),'PortHandles');
set_param(p.Outport(1),'DataLogging','on','DataLoggingNameMode','Custom','DataLoggingName','Request')
end
