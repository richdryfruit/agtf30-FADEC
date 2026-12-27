% Run from this folder in a fresh MATLAB session. No simulation starts.
InitC3
load_system('AGTF30_C3')
open_system('AGTF30_C3/Control System/Fuel Flow Demand Calculation')
open_system('AGTF30_C3/Control System/Fuel Flow Demand Calculation/C3 Thermal Governor','new')
disp('C3 design coefficients in feature order');disp(B)
fprintf('Experimental target %.9f degrees R\n',soft)
