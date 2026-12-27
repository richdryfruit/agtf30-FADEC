here=fileparts(mfilename('fullpath'));
src=getenv('AGTF30_ROOT');
addpath(src,here); addpath(fileparts(here))
addpath(genpath(getenv('TMATS_LIBRARY')))
load(fullfile(src,'SimSetup','Eng_Bus.mat'))
load(fullfile(here,'C2_SLS.mat'),'C2_N1c','C2_Wf')
load(fullfile(here,'Trim.mat'),'MWS')
HalfErrorRPM=57.1; RefTau=.685; ResidualWeight=1;
if isfile(fullfile(here,'Fit.mat')),load(fullfile(here,'Fit.mat'),'B','soft','xIC');end
