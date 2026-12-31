Config
tmp=fullfile(root,'trimWork');if ~isfolder(tmp),mkdir(tmp);end
for item=["+AGTF30","SimSetup","define_inputs.m","AGTF30SysSS.mdl","AGTF30_eng.mdl"]
 copyfile(fullfile(src,item),fullfile(tmp,item))
end
cfg=struct('UseExcel',0,'LoadBus',1,'ICPoint','auto','Alt',0,'MN',0,'dT',0,'N1ManEn',0,'WfManEn',0,'VBVManEn',0,'VAFNManEn',0);
cfg.t=[0 10 20 20.1 50];
for p=unique(from(reuse==" " | reuse=="") ,'stable')
 file=fullfile(root,"Trim"+p+".mat");if isfile(file),continue,end
 if p==64,load(fullfile(root,'../FourWay/DownTrim.mat'),'downTrim');MWS=downTrim;
 else
 cfg.PLA=[p p p 64 64];cd(tmp);MWS=AGTF30.setup_simulation(cfg);cd(root)
 end
 disp([p MWS.In.WfIC]);save(file,'MWS')
end
