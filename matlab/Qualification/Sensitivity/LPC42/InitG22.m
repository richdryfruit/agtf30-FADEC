% Run from outputs/Qualification/Sensitivity/LPC42 in a fresh MATLAB session
dest=fileparts(mfilename('fullpath'));addpath(fullfile(dest,'../..'));Config
MWS=initial;loss=0;onset=20;mdl='AGTF30_C42_G22';
load_system(fullfile(dest,[mdl '.slx']))
