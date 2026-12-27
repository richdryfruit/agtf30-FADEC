here=fileparts(mfilename('fullpath'));
src=getenv('AGTF30_ROOT');
addpath(src)
addpath(genpath(getenv('TMATS_LIBRARY')))
ids=["C1","C2","IS","RM"]; X=cell(4,1);
for h=1:4
 load(fullfile(here,'..','Takeoff',ids(h)+".mat"),'r')
 if h==1,disp(fieldnames(r.out_S36));disp(fieldnames(r.out_S4));end
 a=r.out_Dyn; t=a.act.Wfact.Time(:);
 signals={a.in.PLA,a.cntrl.Wfdmd,a.act.Wfact,r.out_S25.W,r.out_S36.W,r.out_S36.Tt,r.out_S4.W,r.out_S4.Tt,r.out_S45.Tt,a.sen.T.T45sen,a.cntrl.RegNum,a.eng.Perf.Fnet,r.logsout.get('Request').Values};
 keys={'PLA','Demand','Fuel','W25','W36','T36','W4','T4','T45','Sensed45','Code','Thrust','Request'};
 T=table(t);
 for j=1:numel(keys)
 assert(isequal(t,signals{j}.Time(:)))
 T.(keys{j})=signals{j}.Data(:);
 end
 T.FAR=T.Fuel./T.W36;T.Heat=T.T4-T.T36;
 assert(all(isfinite(T{:,:}),'all') && all(T.W36>0) && T.PLA(1)==40 && T.PLA(end)==80)
 disp([h max(abs(T.W4-T.W36-T.Fuel)) min(T.W36) max(T.W36)])
 X{h}=T;
 writetable(T,ids(h)+"_thermal.csv")
end
save('Thermal.mat','ids','X')
