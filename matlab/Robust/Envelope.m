homeR=pwd;addpath(homeR,fullfile(homeR,'../Qualification'));Config
addpath(fullfile(root,'Sensitivity/LPC42'))
tmp=fullfile(tempdir,"test"+worker);if ~isfolder(tmp),mkdir(tmp);end
for item=["+AGTF30","SimSetup","define_inputs.m","AGTF30SysSS.mdl","AGTF30_eng.mdl"]
 if ~isfile(fullfile(tmp,'define_inputs.m'))||~isfile(fullfile(tmp,'AGTF30_eng.mdl')),copyfile(fullfile(src,item),fullfile(tmp,item));end
end
cd(tmp);cfg=struct('UseExcel',0,'LoadBus',1,'ICPoint','auto','N1ManEn',0,'WfManEn',0,'VBVManEn',0,'VAFNManEn',0);
cfg.t=[0 10 20 20.1 40 40.1 60];cfg.PLA=[60 60 60 64 64 60 60];
gridR=[];for d=[0 -30 30],for f=[0 .5 1],for v= [0 0 10000;.2 0 10000;.5 0 25000;.6 1000 35000;.7 2000 40000;.8 25000 40000]'
gridR(end+1,:)=[v(1) v(2)+f*(v(3)-v(2)) d];end,end,end
mods=["AGTF30SysDyn","AGTF30_C42_G36"];loss=0;onset=20;
for j=worker:4:54
 cond=gridR(j,:);cfg.MN=cond(1);cfg.Alt=cond(2);cfg.dT=cond(3);
 try
 cd(tmp);file=fullfile(homeR,"trim"+j+".mat");
 if isfile(file),load(file,'MWS');else,MWS=AGTF30.setup_simulation(cfg);assert(AGTF30.inEnvelope(MWS));save(file,'MWS','cond');end
 for h=1:2
 file=fullfile(homeR,"E"+j+"_"+h+".mat");if isfile(file),continue,end
 mdl=char(mods(h));if ~bdIsLoaded(mdl),addLogs(mdl);end
 disp(file);captureR
 end
 catch ex
 writelines(string(getReport(ex,'extended','hyperlinks','off')),fullfile(homeR,"fail"+j+".txt"));disp(ex.message);if j<=4,break,end
 end
end
