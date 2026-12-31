homeR=pwd;addpath(homeR,fullfile(homeR,'../Qualification'));Config
addpath(fullfile(root,'Sensitivity/LPC42'))
tmp=fullfile(tempdir,"alt"+worker);if ~isfolder(tmp),mkdir(tmp);end
cd(tmp);mods=["AGTF30SysDyn","AGTF30_C42_G36"];loss=0;onset=20;
cfg.t=[0 10 20 20.1 40 40.1 60];cfg.PLA=[60 60 60 64 64 60 60];
for j=retryCases
 try
 load(fullfile(homeR,"trim"+j+".mat"),'cond')
 seed=j-mod(j-1,18)+2;load(fullfile(homeR,"trim"+seed+".mat"),'MWS')
 MWS.In.Alt(1,2:end)=cond(2);MWS.In.MN(1,2:end)=cond(1);
 for h=1:2
 file=fullfile(homeR,"E"+j+"_"+h+".mat");if isfile(file),continue,end
 mdl=char(mods(h));if ~bdIsLoaded(mdl),addLogs(mdl);end
 disp(file);captureRamp
 end
 catch ex
 writelines(string(getReport(ex,'extended','hyperlinks','off')),fullfile(homeR,"retryFail"+j+".txt"));disp(ex.message)
 end
end
