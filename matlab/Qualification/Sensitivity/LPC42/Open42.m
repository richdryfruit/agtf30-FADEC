% Example: set C42Grid=22, then run Open42 in this folder.
% Opens an isolated simulation copy with the chosen design and clean TR02.
if ~exist('C42Grid','var'),C42Grid=22;end
assert(isscalar(C42Grid)&&ismember(C42Grid,22:39))
dest=fileparts(mfilename('fullpath'));addpath(fullfile(dest,'../..'));Config
MWS=initial;onset=20;loss=0;mdl='AGTF30_C42_G22';
assert(~bdIsLoaded(mdl),'Close the existing G22 model before opening a new variant.')
load_system(fullfile(dest,[mdl '.slx']))
design=load(fullfile(dest,"job"+C42Grid+".mat"),'G');p42=design.G(C42Grid,:);
RefTau=p42(3);ResidualWeight=p42(5);
tab=getfullname(Simulink.ID.getHandle([mdl ':1220']));
set_param(tab,'Table',sprintf('MWS.In.WfIC+%.15g*(C2_Wf-MWS.In.WfIC)',p42(4)))
sys=getfullname(Simulink.ID.getHandle([mdl ':720']));
for j=1:2
 if p42(j)==1,continue,end
 z={'Kp','Ki'};s=[z{j} ' Scheduler'];nm=['Scale' z{j}];dst=['C2_feedforward_PI/' num2str(j+3)];
 delete_line(sys,[s '/1'],dst)
 add_block('simulink/Math Operations/Gain',[sys '/' nm],'Gain',sprintf('%.15g',p42(j)))
 add_line(sys,[s '/1'],[nm '/1']);add_line(sys,[nm '/1'],dst)
end
open_system(mdl)
