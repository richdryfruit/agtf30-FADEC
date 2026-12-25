# AGTF30 fuel control research

[Read the research manuscript](docs/AGTF30.md) · [Comparison data](docs/Data/Performance.csv) · [Engine extrema](docs/Data/Extrema.csv) · [Selector events](docs/Data/SelectorEvents.csv)

How should a simulated turbofan controller distinguish expected speed lag during a throttle change from an unexpected fuel delivery error? This project compares scheduled PI, steady-state fuel feedforward, integral separation and a single integrator with reference-model weighting.

![Tracking error and thrust excursion across the test matrix](docs/Figures/Matrix.png)

## Explore the results

Download or clone the repository and open **docs/Explore.html** locally in a browser. It includes the time histories for the interactive plots. The dashboard uses every third sample for display. The tables use the full 15 ms records.

The six experiment families cover disturbance timing, magnitude, excess delivery, deceleration, off-grid commands and reference dynamics. The 48 comparison entries represent 44 distinct runs. The time-constant experiment reuses four controls. All results are for a sea-level static simulation.

## Model guide

| Model in matlab/ | Controller |
|---|---|
| AGTF30SysDyn_C1.slx | Reconstructed PI with initial fuel bias |
| AGTF30SysDyn_C2.slx | PI with equilibrium fuel feedforward |
| AGTF30_C2_IS.slx | Integral separation based on total speed error |
| AGTF30_C2_RM.slx | Reference-model decomposition with one weighted integrator |

![Reference model and weighted integral input](docs/Figures/AGTF30_C2_RM.png)

## Reproduce the analysis

To regenerate the summary from saved traces, open MATLAB in **matlab/matrix** and run **ReportMatrix**. This reads the archived MAT tables and writes plots, CSVs and the dashboard in that directory. The matrix README defines the metrics.

To rerun Simulink, install [NASA AGTF30](https://github.com/nasa/AGTF30) and [T-MATS](https://github.com/nasa/T-MATS) including the compiled blocks. The experiments used MATLAB and Simulink R2025b and T-MATS 1.3.3. Keep the NASA model folder separate from this repository. From a fresh MATLAB session in **matlab/**, set both paths for your machine.

```matlab
setenv('AGTF30_ROOT','/path/to/AGTF30/AGTF30') % contains +AGTF30 and SimSetup
setenv('TMATS_LIBRARY','/path/to/Trunk/TMATS_Library')
Run_PLA60_64
copyfile('PLA60_64.mat',fullfile('matrix','PLA60_64.mat'))
```

The trim workspace is generated locally because the original workspace embeds absolute paths. The equilibrium schedule C2_SLS.mat is included. Run Build_C2 in a separate fresh session to rebuild it. For each new session set the two environment variables again.

- From matlab/ run OpenStudy to inspect the weighted models, or RunStudy, RunDisturbance and RunCombined separately to repeat the main comparisons.
- From matlab/matrix run RunMatrix. The runner skips existing run records. To force new simulations, use a disposable clone with the archived per-case MAT tables moved out of matlab/matrix before generating the local trim. Keep the parent matlab/ model files available.
- BuildStudy regenerates the two weighted models and overwrites their working copies. Work on a copy if editing the models.
- The original sweep scaled both Ki factors. C2_LinearSweep applies the corrected effective multiplier. The manuscript explains why the two are different.
- Baseline auditing with compareRuns requires locally saved NASA_Baseline.mat and C1_ClosedLoop.mat files in the upstream model directory.

## Provenance and scope

The supplied Simulink systems are modified versions of NASA AGTF30. Changes include the independent PI branch, feedforward lookup, signal logging, and the IS and RM weighting subsystems. See the [upstream Apache 2.0 license](third-party/AGTF30-LICENSE). External engine and T-MATS libraries are dependencies. See [NASA’s control design report](https://ntrs.nasa.gov/citations/20170010711) for the underlying simulation.

This is a simulation study. No hardware, flight approval or engine operating limits are established.
