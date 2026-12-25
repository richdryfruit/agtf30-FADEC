InitStudy
load(fullfile(here,'LinearSweepData.mat'),'runs')
u=results.C2.N1cReq; t=results.C2.Time_s; dt=MWS.In.Ts;
target=u-runs{6}.e;
fit=@(tau) sum((filter(1-exp(-dt/tau),[1 -exp(-dt/tau)],[0;u(1:end-1)-u(1)])+u(1)-target).^2);
tau=fminbnd(fit,dt,5);
e0=(max(u)-min(u))/2;
disp([tau e0])
for h=1:2
 mdl=names{h};
 assert(~bdIsLoaded(mdl))
 copyfile(fullfile(here,'AGTF30SysDyn_C2.slx'),fullfile(here,[mdl '.slx']),'f')
 load_system(mdl)
 sys=[mdl ctrl]; sub=[sys '/Weighted integration'];
 delete_line(sys,'Speed_Error/1','Corrected_Error/1')
 add_block('built-in/Subsystem',sub,'Position',[-180 -276 -42 -207],'BackgroundColor','lightBlue')
 B=@(lib,n,pos,varargin)add_block(['simulink/' lib],[sub '/' n],'Position',pos,varargin{:});
 L=@(a,b)add_line(sub,a,b,'autorouting','on');
 B('Ports & Subsystems/In1','Error',[30 53 60 67])
 B('Ports & Subsystems/Out1','Weighted',[960 163 990 177])
 if h==2
 B('Ports & Subsystems/In1','Request',[30 183 60 197])
 B('Math Operations/Sum','Command error',[285 175 315 205],'Inputs','+-')
 B('Discrete/Unit Delay','Expected speed',[575 300 630 340],'InitialCondition','MWS.In.ssNc1','SampleTime','MWS.In.Ts')
 B('Math Operations/Gain','Response fraction',[365 300 440 340],'Gain','1-exp(-MWS.In.Ts/RefTau)')
 B('Math Operations/Sum','Next speed',[480 305 510 335],'Inputs','++')
 B('Math Operations/Sum','Residual',[470 45 500 75],'Inputs','+-')
 B('Math Operations/Gain','Residual weight',[635 40 710 80],'Gain','ResidualWeight')
 B('Math Operations/Sum','Combine',[865 155 895 185],'Inputs','++')
 L('Request/1','Command error/1'); L('Expected speed/1','Command error/2')
 L('Command error/1','Response fraction/1'); L('Response fraction/1','Next speed/1')
 L('Expected speed/1','Next speed/2'); L('Next speed/1','Expected speed/1')
 L('Error/1','Residual/1'); L('Command error/1','Residual/2')
 L('Residual/1','Residual weight/1'); L('Residual weight/1','Combine/1')
 L('Combine/1','Weighted/1')
 in='Command error/1'; out='Combine/2';
 else
 in='Error/1'; out='Weighted/1';
 end
 B('User-Defined Functions/Fcn','Smooth weight',[430 130 615 160],'Expr','1/(1+(u/HalfErrorRPM)^2)')
 B('Math Operations/Product','Weighted command',[745 170 780 205])
 L(in,'Smooth weight/1'); L('Smooth weight/1','Weighted command/1'); L(in,'Weighted command/2'); L('Weighted command/1',out)
 add_line(sys,'Speed_Error/1','Weighted integration/1','autorouting','on')
 if h==2, add_line(sys,'Input_req/1','Weighted integration/2','autorouting','on');end
 add_line(sys,'Weighted integration/1','Corrected_Error/1','autorouting','on')
 blocks={[sys '/Speed_Error'],[sub '/Smooth weight'],sub};
 tags={'SpeedError','Weight','WeightedError'};
 if h==2,blocks=[blocks {[sub '/Expected speed'],[sub '/Command error'],[sub '/Residual']}];tags=[tags {'Expected','Command','Residual'}];end
 for i=1:numel(tags)
 p=get_param(blocks{i},'PortHandles');
 set_param(p.Outport(1),'DataLogging','on','DataLoggingNameMode','Custom','DataLoggingName',tags{i})
 end
 set_param(mdl,'SignalLogging','on','SignalLoggingName','logsout')
 save_system(mdl); close_system(mdl,0)
end
RunStudy

