# C4.2 · G36 quick start

This package contains the complete modified top-level Simulink model and the inputs for the clean PLA 60 → 64 case. The engine reference model and compiled T-MATS blocks remain external dependencies. The setup does not install anything.

## Before opening the diagram

1. Install [NASA AGTF30](https://github.com/nasa/AGTF30) and [NASA T-MATS](https://github.com/nasa/T-MATS). Build the T-MATS binaries for your platform and verify that the original AGTF30 dynamic simulation runs. The research environment used MATLAB and Simulink R2025b on Windows with T-MATS 1.3.3.
2. Extract the complete ZIP into a writable folder. Start a fresh MATLAB session there. Run **OpenC42** in the Command Window. If prompted, select the AGTF30 directory containing SimSetup and AGTF30_eng.mdl, followed by the TMATS_Library directory. You can also set the AGTF30_ROOT and TMATS_LIBRARY environment variables before starting.
3. Run **FuelController** to inspect the control loop and its Weighted integration subsystem. Run **VerifyC42** to simulate the default clean case and compare thrust, LPC surge margin and selected fuel against the archived reference. A replay difference above the tolerance warrants checking dependencies and inputs.

~~~matlab
OpenC42
FuelController
VerifyC42
~~~

Run the commands in this order. Loading the SLX alone skips the workspace initialization. The scripts load bus objects and controller data into the base workspace. Start a fresh session to avoid overwriting unrelated variables. To repeat the setup, save your edits and close the model first.

## What changed

This is a research modification of NASA AGTF30 under the included AGTF30-LICENSE. G36 keeps the original scheduled PI gains and selector, applies 57.5% of the equilibrium fuel increment, and weights expected command lag separately from tracking residual. The controller retains the C2_feedforward_PI subsystem name. The clean edition rearranges its diagram and identifies both error paths. The frozen scientific record remains separately available in the repository.

The release includes C42Input.mat, the archived TR02_RM_36.mat trajectory, the SLX, three MATLAB scripts, license and checksum list. VerifyC42 tests one maneuver. It does not qualify a flight controller. The model is for simulation research only.

[Manuscript](https://github.com/richdryfruit/agtf30-FADEC/blob/v4.2.0/docs/AGTF30.md) · [Experiment records](https://github.com/richdryfruit/agtf30-FADEC/tree/v4.2.0/matlab/Robust)
