root=fileparts(mfilename('fullpath'));src=getenv('AGTF30_ROOT');assert(isfolder(src),'Set AGTF30_ROOT to the folder containing SimSetup');addpath(src,root,fullfile(root,'../Takeoff'))
tm=getenv('TMATS_LIBRARY');assert(isfolder(tm),'Set TMATS_LIBRARY to TMATS_Library');addpath(genpath(tm))
load(fullfile(src,'SimSetup','Eng_Bus.mat'))
Simulink.sdi.setStorageMode('memory')
load(fullfile(root,'../C42Input.mat'),'initial','C2_N1c','C2_Wf')
HalfErrorRPM=57.1;RefTau=.685;ResidualWeight=1;
from=[48 60 68 52 64 72 60 60 50 58 66 70 64 60 60 60 60 64];
to=[52 64 72 64 60 60 60 64 56 66 74 62 52 64 64 64 64 60];
tags=["TR"+compose("%02d",1:8) "VA"+compose("%02d",1:10)];
reuse=["","Clean","","","CleanDown","","HoldLoss","Nominal","","","","","","Loss05","Loss15","Excess10","Delay2","Down"];
frac=[zeros(1,6) .1 .1 zeros(1,5) .05 .15 -.1 .1 .1];starts=20+zeros(1,18);starts(17)=22;
ids=["C0","RM"];models=["AGTF30SysDyn","AGTF30_C2_RM"];
