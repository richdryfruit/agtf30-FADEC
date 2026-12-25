% Run in a fresh MATLAB session
here=fileparts(mfilename('fullpath'));
src=getenv('AGTF30_ROOT');
assert(isfolder(src) && isfolder(getenv('TMATS_LIBRARY')),'Set AGTF30_ROOT and TMATS_LIBRARY first.')
addpath(src,here)
if isfile(fullfile(fileparts(here),'AGTF30SysDyn_C2.slx')), addpath(fileparts(here)); end
addpath(genpath(getenv('TMATS_LIBRARY')))
load(fullfile(src,'SimSetup','Eng_Bus.mat'))
load(fullfile(here,'PLA60_64.mat'),'initial','C2_N1c','C2_Wf','results')
MWS=initial;
names={'AGTF30_C2_IS','AGTF30_C2_RM'};
ctrl='/Control System/Fuel Flow Demand Calculation/Wf Controller/C2_feedforward_PI';
HalfErrorRPM=57.1; % proposed half-weight threshold in corrected rpm
RefTau=0.685; % rounded single-pole fit, seconds
ResidualWeight=1;

