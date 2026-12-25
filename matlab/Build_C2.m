% Run in a fresh MATLAB session with T-MATS installed. Local AGTF30 setup
% uses the base workspace and closes the SS and engine models.
src = getenv('AGTF30_ROOT');
tm = getenv('TMATS_LIBRARY');
dest = fileparts(mfilename('fullpath'));
assert(~bdIsLoaded('AGTF30SysSS') && ~bdIsLoaded('AGTF30_eng'), ...
    'Use a fresh MATLAB session so AGTF30 setup cannot close an open model.')
addpath(genpath(tm))
% Copy NASA files to an isolated folder to retain the local solver outputs.
sandbox = tempname;
mkdir(sandbox)
for name = ["+AGTF30","SimSetup","define_inputs.m","AGTF30SysSS.mdl","AGTF30_eng.mdl"]
    copyfile(fullfile(src,name),fullfile(sandbox,name))
end
file = fullfile(sandbox,'SimSetup','setup_InputsSS.m');
code = fileread(file);
marker = "SSconv = out_SS.converged.Data(end);";
assert(count(code,marker)==1,'Check the local setup_InputsSS version.')
capture = "MWS.In.C2log = [SSconv,out_FANmp.Nc.Data(end),out_SS.independents.Data(end,10)];";
writelines(replace(string(code),marker,marker+newline+capture),file)
oldDir = pwd;
cd(sandbox)
try
    cfg = struct('UseExcel',0,'LoadBus',1,'ICPoint','auto', ...
        'Alt',0,'MN',0,'dT',0,'N1ManEn',0,'WfManEn',0,'VBVManEn',0,'VAFNManEn',0);
    PLA = (40:4:80)';
    data = nan(numel(PLA),4);
    for k=1:numel(PLA)
        cfg.PLA = PLA(k);
        MWS = AGTF30.setup_simulation(cfg);
        assert(all([MWS.In.AltIC MWS.In.MNIC MWS.In.dTambIC]==0))
        data(k,:) = [MWS.In.ssNc1 MWS.In.C2log];
        fprintf('PLA %g, target %.9g, converged %g, achieved %.9g, fuel %.9g\n',PLA(k),data(k,:))
    end
catch problem
    cd(oldDir)
    rethrow(problem)
end
cd(oldDir)
rmpath(sandbox)
points = array2table([PLA data],'VariableNames',{'PLA','Target_rpm','Converged','N1c_rpm','Wf_lbm_s'});
disp(points)
assert(all(isfinite(data),'all') && all(points.Converged==1),'Check solver results.')
C2_N1c = points.N1c_rpm;
C2_Wf = points.Wf_lbm_s;
assert(all(diff(C2_N1c)>0) && all(diff(C2_Wf)>0),'Review repeated or nonmonotonic points.')
assert(isequal(interp1(C2_N1c,C2_Wf,C2_N1c,'linear'),C2_Wf))
save(fullfile(dest,'C2_SLS.mat'),'points','C2_N1c','C2_Wf','cfg')
writetable(points,fullfile(dest,'C2_points.csv'))
figure('Color','w')
plot(C2_N1c,C2_Wf,'o-','LineWidth',1.6)
grid on
xlabel('Corrected fan speed (rpm)')
ylabel('Equilibrium fuel flow (lbm/s)')
title('AGTF30 at sea-level static conditions')

