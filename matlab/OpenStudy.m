% Launch in a fresh MATLAB session. RunStudy repeats the tests.
here=fileparts(mfilename('fullpath'));
addpath(here)
InitStudy
for h=1:2
    load_system(names{h})
    open_system([names{h} ctrl '/Weighted integration'])
    set_param([names{h} ctrl '/Weighted integration'],'ZoomFactor','FitSystem')
end


