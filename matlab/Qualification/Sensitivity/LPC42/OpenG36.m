% Start in this directory with AGTF30_ROOT and TMATS_LIBRARY set.
InitG36
assert(contains(get_param(getfullname(Simulink.ID.getHandle([mdl ':1220'])),'Table'),'0.575'))
open_system(mdl)
drawnow
pause(3)
open_system(mdl,'window')
set_param(mdl,'ZoomFactor','FitSystem')
disp(get_param(mdl,'Open'))
