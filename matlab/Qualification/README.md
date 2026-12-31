# C4.2 reproduction guide

Use MATLAB R2025b with Simulink, AGTF30 and a working T-MATS 1.3.3 installation. For search scripts also install Statistics and Machine Learning Toolbox. Work in a fresh session. From this folder run the commands below, replacing both example paths with the actual local directories.

~~~matlab
setenv('AGTF30_ROOT','C:/path/to/AGTF30') % folder containing SimSetup
setenv('TMATS_LIBRARY','C:/path/to/TMATS_Library')
cd Sensitivity/LPC42
OpenG36
~~~

OpenG36 initializes the clean TR02 case and opens the full model. The C2_feedforward_PI subsystem name is inherited. Block SID 1220 contains the 0.575 blend. The original controller files remain separate. Config loads C42Input.mat and uses the campaign copy of C2-RM under matlab/Takeoff. The saved G36 model implements the winning fuel law. Run InitG36 first if inspecting the model without opening a diagram.

## Replay the analysis

From Sensitivity/Validation run Figures in a fresh session. It calls Score and regenerates the validation comparisons from the 70 VA histories and archived references. Keep copies of original CSV and PNG outputs before regenerating. The manifest covers frozen inputs. The scripts use relative paths and expect the checked-in directory layout.

For new simulations work on a scratch copy. From Qualification add the Qualification and Sensitivity/Validation folders to the MATLAB path, then run Config and RunVA with worker set to 1 through 4 in independent sessions. RunVA skips existing VA histories. Move those histories outside the scratch Validation folder before a fresh campaign. Retain Histories.mat and job files. Run Figures after all 70 files exist. The original training drivers use file-based worker coordination and should be treated as experiment records. Do not launch them over the archived results.

## Evidence map

- Qualification contains baseline scores, initial conditions, histories and redundancy analysis.
- Sensitivity contains the 18 initial controller observations and Protection contains the selector analysis.
- BO records the two independent searches. LPC42 records resolution checks, the expanded search, targeted sweep and replay.
- Validation contains the seven-controller frozen comparison. Its Assessment.csv and Comparison.csv are training snapshots. Checks.csv and Summary.csv are validation outputs.

All numerical limits and classifications apply to this simulation study only.
