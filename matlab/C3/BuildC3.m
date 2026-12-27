InitC3
mdl='AGTF30_C3';assert(~bdIsLoaded(mdl))
copyfile('../AGTF30_C2_RM.slx',[mdl '.slx'],'f');load_system(mdl)
sys=[mdl '/Control System/Fuel Flow Demand Calculation'];name='C3 Thermal Governor';g=[sys '/' name];
delete_line(sys,'Wf Controller/1','Limit Select/1')
add_block('built-in/Subsystem',g,'Position',[650 241 835 370],'BackgroundColor','lightBlue','ContentPreviewEnabled','off')
b=@(lib,n,pos,varargin)add_block(['simulink/' lib],[g '/' n],'Position',pos,varargin{:});
wire=@(x,y)add_line(g,x,y,'autorouting','on');
for k=1:3
 nn={'RM proposal','Sensors','Selected demand'};
 b('Ports & Subsystems/In1',nn{k},[25 50+155*(k-1) 55 64+155*(k-1)],'Port',num2str(k))
end
b('Signal Routing/Bus Selector','Measured states',[105 158 110 282],'OutputSignals','T.T45sen,P.Ps3sen,N.N3sen')
wire('Sensors/1','Measured states/1')
b('Signal Routing/Mux','State vector',[352 155 358 490],'Inputs','6')
labels={'T45 sensed','Ps3 sensed','Core rpm','Fuel lag 1','Fuel lag 6','Fuel lag 11'};
for k=1:6
 y=183+56*(k-1);lags=[1 1 1 1 6 11];ics={'xIC(1)','xIC(2)','xIC(3)','MWS.In.WfIC','MWS.In.WfIC','MWS.In.WfIC'};
 b('Discrete/Delay',labels{k},[190 y-15 274 y+15],'DelayLength',num2str(lags(k)),'InitialCondition',ics{k},'SampleTime','MWS.In.Ts')
 if k<=3,in=['Measured states/' num2str(k)];else,in='Selected demand/1';end
 wire(in,[labels{k} '/1']);wire([labels{k} '/1'],['State vector/' num2str(k)])
end
b('Math Operations/Gain','State contribution',[402 301 517 344],'Gain','B(2:7)','Multiplication','Matrix(K*u)')
b('Math Operations/Bias','Intercept',[560 305 623 340],'Bias','B(1)')
b('Math Operations/Gain','Candidate heating',[415 105 505 144],'Gain','B(8)')
b('Math Operations/Sum','T45 at 150 ms',[674 114 696 136],'IconShape','rectangular','Inputs','++')
b('Sources/Constant','Study target',[633 215 696 245],'Value','soft')
b('Math Operations/Sum','Excess heat',[753 114 775 136],'IconShape','rectangular','Inputs','+-')
b('Math Operations/Gain','Equivalent fuel',[820 106 911 144],'Gain','1/B(8)')
b('Discontinuities/Saturation','Only reduce',[962 105 1012 145],'LowerLimit','0','UpperLimit','inf')
b('Math Operations/Sum','Trim request',[1064 46 1086 68],'IconShape','rectangular','Inputs','+-')
b('Discontinuities/Saturation','Study floor',[1130 37 1180 77],'LowerLimit','0.74','UpperLimit','inf')
b('Math Operations/MinMax','Never increase',[1240 35 1290 79],'Function','min','Inputs','2')
b('Ports & Subsystems/Out1','To selector',[1350 50 1380 64])
paths={{'State vector','State contribution','Intercept','T45 at 150 ms/2'},{'RM proposal','Candidate heating','T45 at 150 ms','Excess heat','Equivalent fuel','Only reduce','Trim request/2'},{'Study target','Excess heat/2'},{'RM proposal','Trim request','Study floor','Never increase','To selector'},{'RM proposal','Never increase/2'}};
for z=paths
 list=z{1};for k=2:numel(list)
 dest=list{k};if ~contains(dest,'/'),dest=[dest '/1'];end
 wire([list{k-1} '/1'],dest)
 end
end
for k=1:3
 lines={'Wf Controller/1','SenInp/1','Limit Select/1'};
 add_line(sys,lines{k},[name '/' num2str(k)],'autorouting','on')
end
add_line(sys,[name '/1'],'Limit Select/1','autorouting','on')
for pair={g,'Governed';[g '/T45 at 150 ms'],'Forecast45'}'
 p=get_param(pair{1},'PortHandles');set_param(p.Outport(1),'DataLogging','on','DataLoggingNameMode','Custom','DataLoggingName',pair{2})
end
set_param(g,'ZoomFactor','FitSystem');save_system(mdl)
r=sim(mdl,'ReturnWorkspaceOutputs','on','SignalLogging','on','SignalLoggingName','logsout');
C=traceC3(r);C.gov=r.logsout.get('Governed').Values.Data(:);C.forecast=r.logsout.get('Forecast45').Values.Data(:);
save Trial.mat C r
writetable(C,'C3.csv')
for item={g,'Governor';sys,'Integration';[sys '/Wf Controller/C2_feedforward_PI'],'RM';[sys '/Wf Controller/C2_feedforward_PI/Weighted integration'],'Weighting'}'
 print(['-s' item{1}],'-dpng','-r145',[item{2} '.png'])
end
close_system(mdl,0)
