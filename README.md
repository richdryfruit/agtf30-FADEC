# AGTF30 fuel control research

## [Download C4.2 G36 for MATLAB](https://github.com/richdryfruit/agtf30-FADEC/releases/download/v4.2.0/AGTF30-C4.2-G36.zip)

Extract the ZIP and run **OpenC42** in MATLAB. The bundle includes the full top-level Simulink model, labeled fuel controller, initialization data and a replay test. Requires working NASA AGTF30 and T-MATS installations. Tested in MATLAB and Simulink R2025b.

[Quick start](matlab/C42/README.md) · [Release and checksums](https://github.com/richdryfruit/agtf30-FADEC/releases/tag/v4.2.0) · [Research paper](docs/AGTF30.md) · [180-run study](matlab/Robust/Report.md)

![G36 feedback and feedforward controller](docs/Figures/G36-layout.png)

## Latest results

Across 54 flight conditions, G36 reduced average normalized speed error by 29.73% and response time by 22.48% for PLA 60→64→60. Overshoot increased in 60 of 108 paired transitions. The earlier nominal result below applies to a different maneuver matrix. The [factorial comparison](matlab/Robust/Ablation.csv) and [pulse timing experiment](matlab/Robust/Pulses.csv) explain the trade-off. These results are simulation evidence only.

## Research history


[Read the research manuscript](docs/AGTF30.md) · [Comparison data](docs/Data/Performance.csv) · [Engine extrema](docs/Data/Extrema.csv) · [Selector events](docs/Data/SelectorEvents.csv)

How should a simulated turbofan controller distinguish expected speed lag during a throttle change from an unexpected fuel delivery error? This project compares scheduled PI, steady-state fuel feedforward, integral separation and a single integrator with reference-model weighting.

![Tracking error and thrust excursion across the test matrix](docs/Figures/Matrix.png)

## C4.2 validation

G36 was the only strict C4.2 finalist in training and validation. In ten validation maneuvers it reduced mean normalized fan-speed error by 21.46% and clean response time by 3.56% relative to C0. Mean clean thrust overshoot fell from 3.4864% to 2.6500%. Two disturbed maneuvers had larger thrust excursions.

[Updated paper](docs/AGTF30.md) · [Open G36](matlab/Qualification/README.md) · [Validation data](matlab/Qualification/Sensitivity/Validation/Checks.csv)

![Validation](matlab/Qualification/Sensitivity/Validation/Results.png)

## Earlier thermal study

[Full manuscript](docs/AGTF30.md) · [Thermal figures (PDF)](docs/ThermalTrajectories.pdf) · [98-run results](matlab/Five/M.csv) · [Forecast errors](matlab/Five/Transfer.csv) · [Thermal data](matlab/Trajectory)

C2 and C2-RM reached the clean simulated takeoff benchmark in 4.869 s. C1 crossed between samples on either side of five seconds. C2-IS and C3 missed the target. No controller reached it within five seconds during the additional fuel-loss experiment. This simulation does not establish FAA compliance.

C3 lowered peak T45 on the clean 60→64 command but constrained higher thrust. We paused C3 after a 21-point equilibrium study and a comparison of measured and predicted temperature on four C2-RM histories. Optimization and adaptive control remain proposed research.

![C2-RM takeoff trajectories](docs/Figures/Trajectory/Thermal2.png)

### Reading and reproducing the campaigns

Open docs/AGTF30.html offline for the complete illustrated paper. Sections 21–28 cover the temperature models, full comparison and research decision. The 44, 58 and 98 simulations are overlapping campaigns. The dashboard below covers the first campaign. Open docs/FourWay.html for the 58-run extension.

| Folder in matlab | Saved evidence and entry points |
|---|---|
| FourWay | Run ReportMatrix for the four-controller comparison. Start60 and Start64 contain trim inputs. |
| Takeoff | Timing, Protection, Selector and histories cover four controllers. Run RunTakeoff then AnalyzeTakeoff to repeat. |
| Temperature | AnalyzeThermal and Forecast use the archived Thermal.mat. |
| C3 | AGTF30_C3.slx adds the predictive governor to C2-RM. Compare and PredictorFigures reproduce the calibration study from archived evidence. |
| Five | Study.mat contains 98 extracted histories. ChartsFive rebuilds plots and transfer scores. M, L and P contain metrics, selector events and temperature predictions. |
| Trajectory | PlotThermal reads Thermal.mat without rerunning the engine. TrimThermal regenerates the equilibrium map. Thermal reads four raw C2-RM outputs from a fresh Five run. |

For full simulation reruns use a disposable clone, set AGTF30_ROOT and TMATS_LIBRARY, and work in the relevant study folder. Run BatchFive, MatchFive, AnalyzeFive and ChartsFive in order. The two batch scripts skip previously saved per-run objects. Only the extracted histories are distributed for this campaign. The four-controller scripts and the original dashboard are historical snapshots. The current five-controller study uses the archived C3 fit without retraining. Figures and summaries can be regenerated separately.

## Original 44-run study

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

The supplied Simulink systems are modified versions of NASA AGTF30. Changes include the independent PI branch, feedforward lookup, signal logging, and the IS and RM weighting subsystems and the C3 predictive governor. See the [upstream Apache 2.0 license](third-party/AGTF30-LICENSE). External engine and T-MATS libraries are dependencies. See [NASA’s control design report](https://ntrs.nasa.gov/citations/20170010711) for the underlying simulation.

This is a simulation study. No hardware, flight approval or engine operating limits are established.
