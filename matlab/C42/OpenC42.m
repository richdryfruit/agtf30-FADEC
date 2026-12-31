% AGTF30 C4.2 G36. Run in the MATLAB base workspace.
c42dir=fileparts(mfilename('fullpath'));
c42src=getenv('AGTF30_ROOT');
c42lib=getenv('TMATS_LIBRARY');
if ~isfile(fullfile(c42src,'SimSetup','Eng_Bus.mat'))
    c42src=uigetdir(pwd,'Select the NASA AGTF30 directory containing SimSetup');
end
assert(ischar(c42src)&&isfile(fullfile(c42src,'SimSetup','Eng_Bus.mat')),'AGTF30 setup directory is required.')
if ~isfolder(c42lib)||isempty(c42lib)
    c42lib=uigetdir(pwd,'Select the T-MATS TMATS_Library directory');
end
assert(ischar(c42lib)&&isfolder(c42lib),'T-MATS library directory is required.')
mdl='AGTF30_G36_Labeled';
assert(~bdIsLoaded(mdl),'This model is already loaded. Save your work and close it before running this setup again.')
addpath(c42src,genpath(c42lib),c42dir)
load(fullfile(c42src,'SimSetup','Eng_Bus.mat'))
load(fullfile(c42dir,'C42Input.mat'),'initial','C2_N1c','C2_Wf')
MWS=initial;loss=0;onset=20;HalfErrorRPM=57.1;RefTau=.685;ResidualWeight=1;
load_system(fullfile(c42dir,[mdl '.slx']))
c42path=@(sid)getfullname(Simulink.ID.getHandle([mdl ':' num2str(sid)]));
assert(contains(get_param(c42path(1220),'Table'),'0.575'))
open_system(mdl,'window')
set_param(mdl,'ZoomFactor','FitSystem')
disp('C4.2 ready. Open FuelController to inspect the fuel law.')
