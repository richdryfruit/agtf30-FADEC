# When should a turbofan controller integrate speed error?

**Latest results.** The 180-run follow-up found faster mean thrust response for G36 across 54 sampled flight conditions, but mean overshoot rose from 6.77% to 8.17% of the commanded step. Sections 37–42 separate the effects of feedforward, weighted integration and disturbance timing.

[Download the clean G36 model and setup files](https://github.com/richdryfruit/agtf30-FADEC/releases/download/v4.2.0/AGTF30-C4.2-G36.zip) · [Release notes](https://github.com/richdryfruit/agtf30-FADEC/releases/tag/v4.2.0)

**Engine health study.** Sections 43–44 explain why speed tracking can conceal deterioration and list the 20 nominal AGTF30 map scalars. [Jump to the inventory](#44-d1-nominal-agtf30-component-map-inventory).

## Abstract

A turbofan that has just received a higher speed command will lag its target even when the equilibrium fuel prediction is accurate. A fan losing speed under an unchanged command may exhibit the same instantaneous error. We investigated whether a single integral state could respond differently to these two conditions in NASA’s Advanced Geared Turbofan 30,000 lbf simulation (AGTF30).

An independently reconstructed proportional–integral controller reproduced all 404 shared baseline time histories for a large acceleration. In a smaller PLA 60 → 64 maneuver, replacing the fixed fuel bias with a scheduled equilibrium estimate reduced thrust rise time from 2.040 to 0.675 s but raised overshoot from 2.09% to 25.97% of the thrust change. Suppressing integration eliminated that excursion at the calibrated endpoints. An audit showed that the original gain sweep scaled two multiplicative factors. We report both the original and corrected experiments.

Two subsequent designs weighted either the entire speed error (C2-IS) or only the expected command transient (C2-RM). On the undisturbed maneuver they reduced overshoot to 12.08% and 13.64%, respectively. At fixed throttle, RM reproduced conventional C2 speed and thrust histories exactly during a temporary fuel shortfall. IS accumulated 165.53 rpm·s of absolute speed error during the loss, compared with 116.64 rpm·s for C2 and RM.

A six-family matrix of 44 additional simulations exposed the trade-off. C2 tracked most accurately in several fuel-shortfall cases. IS often minimized acceleration overshoot. RM achieved the lowest accumulated speed error and thrust excursion in both excess-fuel tests and in disturbed deceleration. The evidence supports selective integration as a candidate for wider evaluation. It does not establish a universal controller ranking or flight-envelope validity.

The frozen C4.2 design combined a 0.575 fuel blend with selective integration. In ten nominal validation commands, G36 reduced normalized speed error by 21.46% and mean clean peak from 3.49% to 2.65%. In a separate 54-condition sweep of PLA 60→64→60, normalized error fell 29.73% but overshoot increased in 60 of 108 paired transitions. Factorial tests show that weighting moderated feedforward-induced peaks. Delaying a fuel pulse by five seconds nearly eliminated the between-controller difference in incremental peak response for two tested directions.

**Keywords**  Geared turbofan · fuel scheduling · integral separation · reference model · disturbance rejection · compressor operability

**Reading guide.** Sections 1–6 reconstruct the controller and calibrate its fuel schedule. Sections 7–10 diagnose the overshoot and correct the gain experiment. Sections 11–14 develop and test weighted integration. Sections 15–17 compare the six experiment families and engine extrema. Sections 18–20 discuss validity, reproducibility and conclusions. Sections 21–28 examine temperature prediction and high-power operation. Sections 29–36 cover the constrained search and frozen validation. Sections 37–42 test transfer, explain the controller mathematically and isolate disturbance timing. Sections 43–44 explain the limits of health estimation and document the nominal AGTF30 component map scalars. The appendices retain earlier records.

A follow-up study tested a predictive fuel governor on the clean PLA 60 to 64 step. C3 lowered peak T45 by 24.30 °R and thrust overshoot by 7.97 percentage points while increasing rise time by 0.345 s. The controller exceeded its experimental soft target by 5.78 °R. [Section 21](#thermal-study) reports the prediction errors, matched interventions and closed-loop evidence.

## 1. Research question and scope

The project investigates the fuel-control channel of a simulated full-authority digital engine control system. The controlled variable is corrected fan speed. Fuel flow is the manipulated variable. Net thrust is available from the engine model as an independent performance measurement. This distinction allows a precise test of whether the controller reaches its speed target and whether the resulting thrust response is acceptable.

In a geared turbofan, energy released in the combustor drives the turbines. The low-pressure turbine drives the fan through the geared drivetrain. Fan acceleration depends on the net shaft torque and rotational inertia. Even when a fuel command immediately reaches its equilibrium value for a higher speed, the rotating assembly takes time to accelerate. The speed error during that interval can reflect the ordinary dynamics of the engine even if the equilibrium prediction is accurate.

A static lookup table therefore answers a narrower question than a dynamic controller. It estimates the fuel that sustains an operating point. It does not prescribe a unique path to that point. Two trajectories can pass through the same fan speed with different fuel flows, shaft accelerations and core conditions. The controller must accommodate this ambiguity.

The work follows the simulated engine and control architecture described by [Chapman and Litt](https://ntrs.nasa.gov/citations/20170010711). The independent contribution here is the reconstruction, model-specific fuel schedule, controlled comparison and implementation audit. No hardware, certification, flight testing or engine-wide safety validation forms part of this study.

### 1.1 How the hypotheses evolved

| Observation or question | Prediction worth testing | Experiment and consequence |
|---|---|---|
| Can an independent PI replace the original? | Equal inputs should produce equal requests and histories. | The first comparison overflowed. After reconstruction, the closed-loop records matched. |
| Can equilibrium fuel be predicted in advance? | A lookup table should shorten acceleration. | Rise time fell, but overshoot increased more than twelvefold. |
| Is fuel selection or integral memory responsible? | If the integrator is decisive, removing its contribution should remove the excursion. | Request equalled demand. The integral ablation removed the observed overshoot. |
| Is a smaller constant gain sufficient? | A lower gain should reduce overshoot and may change settling. | The sweep exposed a squared multiplier and competing performance metrics. |
| Should the PI wait before acting? | A delay might let feedforward act first. | State analysis showed that an output delay would still store error. We tested weighting at the integrator input instead. |
| Should every large error be attenuated? | A fixed-throttle disturbance should expose the cost of indiscriminate attenuation. | IS accumulated more error. RM retained the original response at fixed throttle. |
| Can the two effects overlap? | The weighted sum should remain interpretable under simultaneous inputs. | The logged components reconstructed total error exactly. The wider matrix exposed cases in which each controller led. |

These questions were developed in sequence. The later experiments reuse information learned from the earlier ones. They constitute exploratory comparisons, including repeated controls, rather than independent confirmation on a preregistered validation set.

## 2. Controller identification and evidence status

| ID | Controller or study | Evidence status |
|---|---|---|
| C0 | NASA AGTF30 scheduled PI and protection logic | Reference controller for reconstruction, optimization and the flight sweep |
| C1 | Independently wired PI with original schedules, bias and protection logic | Implemented and benchmarked. Exact equivalence verified on the baseline trajectory |
| C2 | Equilibrium fuel schedule plus PI correction | Trim map, closed-loop comparison, integral ablation and sensitivity experiments completed |
| C2-IS | Integral separation applied to the entire speed error | Implemented and tested |
| C2-RM | Reference model with a single weighted integrator | Implemented and tested |
| C3 | Predictive thermal governor added to C2-RM | Implemented and evaluated. Development paused after high-power tests (Sections 21–28) |
| C4 | Constrained multi-objective Bayesian optimization of C0 and C2-RM gain schedules | Gain-only search completed. Only the original schedule in each family passed strict qualification (Sections 29–32) |
| C4.2 | Expanded search over gains, reference dynamics and fuel blending | Completed. G36 was the sole strict finalist in training and nominal validation (Sections 33–36) |
| G36 | C4.2 controller with the original gain schedules, 0.575 fuel blend, 0.685 s reference time constant and unit residual weight | [Released as v4.2.0](https://github.com/richdryfruit/agtf30-FADEC/releases/tag/v4.2.0). Follow-up testing found higher overshoot on 60 of 108 paired transitions (Sections 37–42) |
| C5 | Model reference adaptive control (MRAC) | Proposed. No adaptive-controller performance is reported |

C4 identifies the optimization study. C4.2 expanded the search, and G36 identifies the selected implementation. The G numbers index candidate settings within a controller family. In this paper the shortlisted G22, G24, G35, G36 and G39 all belong to C2-RM. D0 and D1 identify the engine-health investigation in Sections 43–44.

The letters A through F distinguish settings within the early C2 gain sweeps. Specify the sweep when citing a letter because the original and corrected sweeps assign different physical gains to the same intermediate rows. The later A–D qualification classes describe acceptance outcomes.

## 3. Verification of C1 against the NASA baseline

**C1 passed the closed-loop comparison for this maneuver.** MATLAB compared `NASA_Baseline.mat` with `C1_ClosedLoop.mat`. All 404 shared time series matched exactly in timestamps and values. The saved model routes C1 to `WfReq` and the NASA PI to the comparison block. Maximum absolute and RMS fuel-request differences were both 0 lbm/s across 3,334 finite samples.

**Run conditions.** The power lever command (PLA) ramped from 40 to 80 between 20.000 and 20.100 s. Altitude, Mach and temperature offset stayed at zero. All four manual override flags stayed off. The saved initial fuel setting was 0.2211343234272339 lbm/s.

**How to read the metrics.** Final thrust is the mean from 45 s through the last sample. Initial thrust is the mean from 15 s up to 20 s. Rise time measures the first 10% to 90% crossings of that change. Settling time starts at 20 s and ends when thrust enters and stays within ±2% of the change around the final mean. Temperatures, speeds and surge margins use the full logged run. Times in the last column are absolute simulation times.

| Metric | C0 measured | C1 measured | Both runs |
|---|---|---|---|
| Final net thrust | 31,754.2577400396 lbf | 31,754.2577400396 lbf | 45–49.995 s |
| Thrust rise time | 3.645 s | 3.645 s | 20.805–24.450 s |
| Thrust settling time | 5.950 s | 5.950 s | Settled at 25.950 s |
| Peak T45 | 2,242.02887437753 °R | 2,242.02887437753 °R | 28.305 s |
| Peak mechanical fan speed | 2,004.14262580728 rpm | 2,004.14262580728 rpm | 29.100 s |
| Minimum HPC surge margin | 18.0171441104454% | 18.0171441104454% | 20.730 s |
| Minimum LPC surge margin | 11.52412421247% | 11.52412421247% | 20.505 s |
| Minimum fan surge margin | 1.49265727068385% | 1.49265727068385% | 4.770 s |

The fan minimum occurred before the command changed. Both compressor minima occurred during acceleration. The thrust measurements use logged samples without interpolation. Initial mean thrust was 3,358.66481527831 lbf.

**Data sources.** MATLAB read `out_Dyn.in`, `MWS.In`, `out_Dyn.eng.Perf.Fnet`, `out_S45.Tt`, `out_FANmp.Nmech` and `out_Dyn.eng.SM` directly from both saved files.

## 4. Simulation environment

| Item | Verified configuration |
|---|---|
| Engine | NASA AGTF30, a two-spool geared turbofan in the 30,000 lbf thrust class |
| Operating system | Windows 11 Home, version 10.0, build 26300 |
| MATLAB | 25.2.0.3177638 (R2025b) Update 5 |
| Simulink | 25.2 (R2025b) |
| T-MATS | 1.3.3 |
| Installed analysis tools | Control System Toolbox, Simulink Control Design, System Identification Toolbox and Signal Processing Toolbox, all version 25.2 |
| Dynamic model | `AGTF30SysDyn.mdl` |
| Solver | `ode4`, fixed-step, fourth-order Runge–Kutta |
| Start time | 0.0 s |
| Solver step | `MWS.In.Ts` |
| Fan-speed PI sample time | `MWS.In.Ts` in the local controller block |
| Configured time increment | `MWS.In.Ts` = 0.015 s (15 ms) |
| Baseline stop time | `MWS.In.t(end)` = 50 s. Last thrust sample at 49.995 s. The flight sweep in Section 38 used 60 s runs |
| Upstream AGTF30 revision | Original installation commit was not recorded. The [C4.2 manifest](../matlab/Qualification/Sensitivity/Validation/Freeze.csv) identifies the frozen project model and inputs separately |

The MATLAB version listing and model queries establish the software and solver settings. The local model and setup files establish the controller parameters and default time increment.

## 5. Fuel-control architecture

Power Management produces a corrected fan-speed target. The proportional–integral (PI) controller compares the target with sensed corrected fan speed and requests fuel. Limit Select combines this request with the protection controllers’ demands. The selected fuel demand returns to the PI controller for anti-windup.

| Signal or parameter | Role in C0 |
|---|---|
| `Nc1Req` and `N1c` | Requested and sensed corrected fan speed. Their difference is the tracking error. |
| `Kp` | Proportional gain scheduled by sensed corrected speed and altitude |
| `Ki` | Integral gain scheduled by sensed corrected speed, altitude and Mach number |
| `WfReq` | Fuel request before limit selection |
| `Wfdmd` | Selected fuel demand. Delivered fuel flow requires its own measurement. |
| `PI_IC_M` | The local block uses `MWS.In.WfIC` for initialization. |
| `WGain_M` | The local PI block sets the anti-windup gain to 2000. |
| `WfManEn` and `WfMan` | Manual fuel enable and manual fuel request |

In automatic operation the PI uses the following signal relationships. Here I is the accumulated fuel correction. The last line describes the rate used by the discrete integrator.

```text
e = Nc1Req − N1c
WfReq = fuel bias + Kp × e + I
integrator input = Ki × [e − WGain_M × (WfReq − Wfdmd)]
```

### 5.1 Implementation and signal checks

The speed reference and sensed speed enter the same subtraction in both implementations. The proportional branch responds to the current error. The integral branch accumulates the corrected error over successive samples. The output of each branch has units of lbm/s, so the PI sum already represents a fuel correction. A second conversion from speed to fuel after this sum would require a separate physical justification.

C1 retained the seven interfaces for request, measurement, selected demand, two scheduled gains and two manual-control signals. During the parallel comparison, the reference output drove the plant while both controllers received the same inputs. Subtracting the two requests isolated implementation discrepancies. A subsequent closed-loop run routed C1 to the fuel request and retained the reference for comparison. The second test matters because a parallel controller alone cannot establish how its own output affects the next measurement.

An early parallel test produced an infinite maximum difference and an undefined RMS difference. Those outputs invalidated the run. The reconstruction work included a check of the paired Ki factors and their reduction to a scalar before integration. A finite comparison and the closed-loop history comparison in Section 3 supersede the failed run. The error plot alone does not establish a unique cause of the original overflow.

![C1 PI controller in Simulink](Figures/AGTF30SysDyn_C1.png)

*Architecture A. C1 in Simulink. Follow the speed error to the proportional branch and the corrected error to the discrete integrator. The selected demand returns through the fuel-mismatch path. The manual switch remains in automatic mode throughout the reported tests.*

### 5.2 Fuel bias and anti-windup

At equilibrium the proportional contribution vanishes. The engine still requires positive fuel to maintain speed. C1 supplies the initial operating-point fuel through the bias and carries subsequent steady corrections in its integral state. C2 replaces the fixed bias with a scheduled estimate of total equilibrium fuel. Adding the original bias a second time would count the initial fuel twice.

The anti-windup path compares the controller request with the selected demand. When the request exceeds the selected value, the correction opposes further positive accumulation. It does not automatically erase the integral state. With equal request and demand, this path contributes zero even while a positive speed error persists. An actuator can still lag the selected demand. Request equality alone says nothing about instantaneous fuel delivery.

### 5.3 Would a different initial state eliminate the bias block?

For a constant bias B, define a new integral state J = B + I. Then J and I have identical increments. A controller with output Kp e + J and J(0) = B + I(0) produces the same requests if all state limits, tracking conditions and resets are transformed consistently. The separate bias is convenient because the stored correction starts at zero at a matched trim. The documentation establishes the implementation. The design rationale presented here is an engineering interpretation.

At zero error the derivative of the integral state can vanish while its stored value remains nonzero. With zero initial state and no bias, a trimmed fan would initially receive a zero automatic request. The subsequent speed excursion may rebuild the missing offset, subject to limits and stability. With a nonzero initial error, the proportional term must also enter the transfer calculation. For a prescribed initial request u₀, choose I(0) = u₀ − FF(0) − Kp(0)e(0). This balances the opening request without counting equilibrium fuel twice.

A variable feedforward term changes the problem. Absorbing it into J would require adding its sample-to-sample change to the state update. Merely changing the initial state cannot reproduce that anticipatory response.

## 6. Steady-state identification of the fuel schedule

### 6.1 Calibration protocol

The script `Build_C2.m` copies the setup files and steady-state model to an isolated working directory. It captures solver outputs inside the copied setup routine before those local variables leave scope. Automatic initialization establishes a separate operating point for each requested PLA. Altitude, Mach number and ambient temperature offset are zero, and the manual overrides remain disabled.

The four quantities recorded at each point are the target corrected speed from `MWS.In.ssNc1`, the final convergence flag, the achieved corrected speed from `out_FANmp.Nc` and the tenth entry of the final independent-variable vector from `out_SS.independents`. The local extraction script uses that entry for equilibrium fuel. Its column position belongs to this model revision and should be rechecked if the independent variables change.

**Calibration points at sea-level static conditions.** All eleven solver flags equal one. Requested and achieved corrected speeds agree at the precision recorded in `C2_points.csv`. Fuel is rounded here to nine decimal places.

| PLA | Achieved corrected fan speed (rpm) | Equilibrium fuel (lbm/s) |
|---|---|---|
| 40 | 876.682884 | 0.221134323 |
| 44 | 989.3 | 0.300893202 |
| 48 | 1132.9 | 0.405708747 |
| 52 | 1274.7 | 0.521017830 |
| 56 | 1412.2 | 0.641666060 |
| 60 | 1528.6 | 0.774866141 |
| 64 | 1642.8 | 0.913870817 |
| 68 | 1741.0 | 1.062039102 |
| 72 | 1837.7 | 1.215126189 |
| 76 | 1927.7 | 1.376556606 |
| 80 | 2002.921493 | 1.537279291 |

![Eleven equilibrium speed and fuel pairs](Figures/Schedule.png)

*Calibration figure. The highlighted segment connects the endpoints used in the first small-ramp test. The steeper schedule at high corrected speed shows why a single slope would poorly represent the full range.*

### 6.2 Verification and integration into C2

The build script rejects nonfinite values, unconverged rows and non-increasing speed or fuel arrays. Linear interpolation at the original breakpoints reproduces the stored fuel ordinates. This test detects indexing mistakes. An independent interpolation test would require a new equilibrium point between two existing breakpoints.

The controller uses requested corrected speed as the input to `Feedforward_Fuel_Schedule`. The breakpoint vector is `C2_N1c` and the table vector is `C2_Wf`. Their full precision is retained in `C2_SLS.mat`. PLA indexes the calibration runs. The actual lookup uses speed. Feeding sensed speed into this path would delay the scheduled fuel increase until the engine had already begun responding.

For each sample k, the automatic C2 request is given by the following relations. The state update is written for a forward accumulation with the recorded sample interval. The effective integral coefficient includes the reduction of the scheduled Ki components.

```text
e[k]       = N1c_req[k] − N1c_sensed[k]
P[k]       = α Kp[k] e[k]
FF[k]      = lookup(N1c_req[k])
request[k] = FF[k] + P[k] + I[k]
ec[k]      = e[k] − Kaw (request[k] − demand[k])
I[k+1]     = I[k] + Ts βeff Ki_eff[k] ec[k]
```

At PLA 60 the table supplies 0.774866141 lbm/s. At PLA 64 it supplies 0.913870817 lbm/s. The resulting increase of 0.139004675 lbm/s comes from subtracting the unrounded table entries. The speed target rises by 114.2 rpm. This scheduled fuel change occurs alongside feedback action and explains why retaining the original gains merits a separate experiment.

![C2 feedforward PI controller in Simulink](Figures/AGTF30SysDyn_C2.png)

*Architecture B. C2 in Simulink. The requested speed drives the lower lookup branch. Its output joins P + I at the final automatic fuel sum. The four logged signals make it possible to audit that sum independently.*

## 7. Matched transient experiment

### 7.1 Design and measurement protocol

The small ramp asks whether the speed loop itself explains the observed response. A larger command can make several controller designs produce similar selected fuel demands when protection logic intervenes. The experiment therefore logs both the request and the selected demand and inspects the selector code at every sample.

| Experiment | Input | Variable changed | Recorded evidence |
|---|---|---|---|
| Reconstruction | PLA 40 → 80 | C0 or C1 in command | Shared time series and request difference |
| Calibration | PLA 40 through 80 in increments of 4 | Steady operating point | Eleven converged solver records |
| Matched transient | PLA 60 → 64 | Fixed bias or scheduled fuel | C1 and C2 request, demand, code and thrust |
| Integral ablation | PLA 60 → 64 | C2 integral input suppressed | Integral trace and net thrust |
| Original sweep | PLA 60 → 64 | Common multiplier on both Ki components | Six histories |
| Corrected sweep | PLA 60 → 64 | Effective integral coefficient | Six histories including repeated controls |

The small test holds PLA at 60 through 20.000 s, ramps to 64 at 20.100 s and holds through the configured stop at 50 s. The last logged sample is at 49.995 s. The ramp duration is not an integer multiple of the 15 ms sample interval. Event times refer to logged samples, so the first sample after the ramp ends is 20.115 s.

The script restores the saved initial workspace before each run. Both models use the same initial trim and flight conditions. The repeated end settings serve as consistency checks. They do not provide independent observations for estimating statistical uncertainty.

### 7.2 Endpoint definitions

Let B be mean net thrust over 15 ≤ t < 20 s and C the mean over 45 ≤ t ≤ 49.995 s. Define the normalized response x(t) = [F(t) − B] / [C − B]. All runs considered here have a positive change. Each run uses its own measured C. A residual drift can move the resulting reference and must be considered when comparing controllers.

- **Overshoot** equals 100 × max(0, max x − 1) after command onset. Its denominator is the observed thrust increase.

- **Rise time** is the difference between the first recorded crossings of x = 0.1 and x = 0.9. No interpolation is used.

- **Settling time** is elapsed time from 20 s to the first sample after the last excursion outside 0.98 ≤ x ≤ 1.02. The claim extends only to the recorded end.

- **Final speed error** is mean requested minus sensed corrected speed over the final window. A negative value means the fan ran above its target on average.

- **Peak integral fuel** is the maximum signed I from command onset onward. It is a rate of fuel delivery requested by the integral branch, expressed in lbm/s.

- **Integrated absolute error (IAE)** is the trapezoidal integral of the magnitude of speed error from the first logged sample at or after 20 s through the final sample. Its unit is rpm·s. Positive and negative errors both contribute.

### 7.3 Matched results

| Controller | Initial thrust (lbf) | Final thrust (lbf) | Rise (s) | Settling (s) | Overshoot (%) |
|---|---|---|---|---|---|
| C1 | 17,733.002 | 20,592.725 | 2.040 | 4.780 | 2.0924 |
| C2, original gains | 17,733.002 | 20,592.737 | 0.675 | 4.990 | 25.9696 |

![PLA60\_64-f7f7531d4cf143fc8b1147e3aa392bf6.png](Figures/PLA60_64.png)

*Figure 1. Matched PLA 60 → 64 comparison. The request and selected demand overlay in both runs. The selector code remains zero. The upper panel shows the cost in excess thrust of the faster C2 rise.*

The nearly equal terminal means make this a useful comparison of response shape. C2 crossed the 10–90% interval 1.365 s faster yet settled 0.210 s later. Its peak exceeded the final mean by 742.661 lbf. Dividing this excess by the 2,859.735 lbf change gives 25.9696%. Treating that number as a fraction of total final thrust would substantially overstate the excursion.

The C1 and C2 files each contain 3,334 samples. The recorded selector code remains zero and the request equals selected demand throughout. These checks support attributing the difference to the speed-controller paths in this test. No named protective limiter can be inferred from a temperature or margin trace alone.

## 8. Mechanism of the thrust excursion

### 8.1 Time-resolved fuel balance

The diagnostic run logged the three terms of the automatic request, the speed error and net thrust on aligned timestamps. Adding FF to the sum of P and I reproduced the logged request with a maximum absolute residual of zero. The maximum absolute thrust difference from the archived C2 small-ramp trace was also zero. These checks tie the diagnostic signals to the response under investigation.

| Time (s) | FF (lbm/s) | P (lbm/s) | I (lbm/s) | Error (rpm) | Thrust (lbf) |
|---|---|---|---|---|---|
| 19.995 | 0.774866 | ≈0 | ≈0 | ≈0 | 17,733.002 |
| 20.115 | 0.913871 | 0.002006 | 0.004514 | 113.800 | 17,766.857 |
| 21.045 | 0.913871 | 0.000031 | 0.046720 | 2.139 | 20,613.970 |
| 21.075 | 0.913871 | −0.000003 | 0.046757 | −0.227 | 20,672.189 |
| 21.915 | 0.913871 | −0.000389 | 0.034358 | −26.398 | 21,335.398 |
| 49.995 | 0.913871 | ≈0 | ≈0 | ≈0 | 20,592.737 |

*Selected samples from C2terms.csv. The approximation symbol denotes a nonzero quantity smaller than the displayed resolution. Times are absolute simulation timestamps.*

![C2terms-588f59eefd74484ca8c212d82439f7de.png](Figures/C2terms.png)

*Figure 2. Fuel decomposition and integral ablation. The first vertical marker identifies the sampled speed crossing. The second identifies maximum thrust. The dashed comparison in the thrust panel suppresses integration.*

The fuel schedule has reached its new value by 20.115 s. The fan still has 113.800 rpm of speed error. Both PI terms add fuel. As the fan accelerates, the proportional contribution falls with the instantaneous error while the integral state retains the accumulated correction.

Thrust first exceeds its terminal mean at 21.045 s while corrected speed is still below the target. The speed crossing follows at 21.075 s, when the integrator contains 0.046757 lbm/s. The total request is 0.960624 lbm/s, about 5.12% above the scheduled equilibrium flow. This ordering demonstrates that an exact speed crossing and a thrust crossing need not coincide during acceleration.

Peak thrust follows the sampled speed crossing by 0.840 s. At that instant the negative proportional term offsets only a small part of the positive integral term. The controller still requests 0.947840 lbm/s. Continued negative speed error subsequently reduces the integral correction and the request approaches the equilibrium fuel estimate.

### 8.2 Intervention test

A second simulation temporarily drove the integral input with zero from the start. Its logged integral contribution remained zero. The feedforward table, proportional schedule and plant remained in place. The terminal mean was 20,592.735 lbf and the peak equalled that mean to the reported precision. Measured overshoot fell to zero.

This intervention provides stronger evidence than temporal coincidence. Under these initial conditions, removing integration eliminated the excursion while leaving almost the same terminal thrust. The integral term accumulated during ordinary acceleration. The logged request–demand mismatch was zero, so the selected-demand anti-windup correction could not prevent this accumulation.

A different operating point could require a sustained corrective fuel offset. Both endpoints in this test were used to calibrate the table. The near-zero final error with integration disabled therefore supplies limited evidence about performance between breakpoints or under a disturbance.

## 9. Integral sensitivity and the gain-scaling audit

### 9.1 Original implementation

The experiment held the proportional multiplier α at one. A Gain block immediately after input port 5 multiplied the Ki signal by a scalar s. The initial analysis treated s as the retained fraction of the integral coefficient. A diagnostic rerun logged a 3,334 × 2 Ki array. The downstream single-input Product block multiplies those two components.

```text
Ki_eff       = k₁ × k₂
Ki_scaled    = (s × k₁) × (s × k₂)
βeff         = Ki_scaled / Ki_eff = s²
```

An independent numerical check uses the change of integral state divided by the product of sample time and speed error while the selector passes the request. At the first sample at or after 20.100 s, the inferred coefficients were 0.0006847935261 for A and 0.00004279959538125 for D. Their ratio is 0.0625. This measurement verifies the scaling independently of the block labels.

**Original sweep.** The second column gives the applied multiplier. The third gives the fraction of the effective gain retained. The final column integrates speed error over the logged post-command interval.

| Run | s | βeff | Overshoot (%) | Rise (s) | Settle (s) | IAE (rpm·s) |
|---|---|---|---|---|---|---|
| A | 1 | 1 | 25.9696 | 0.675 | 4.990 | 119.773 |
| B | 0.75 | 0.5625 | 16.3660 | 0.780 | 7.405 | 126.550 |
| C | 0.50 | 0.25 | 7.9804 | 0.900 | 10.960 | 134.917 |
| D | 0.25 | 0.0625 | 1.3872 | 1.035 | 1.795 | 121.117 |
| E | 0.10 | 0.01 | 0.0504 | 1.080 | 1.990 | 87.539 |
| F | 0 | 0 | 0 | 1.065 | 1.990 | 77.068 |

![Sweep-47efb5e836064605bc01be6bebab2c5e.png](Figures/Sweep.png)

*Figure 3. Original sweep preserved for traceability. In this plot alone, the legend’s beta denotes the multiplier applied to each Ki component. Square it to obtain the effective gain fraction in the original sweep table.*

| Original run | Peak I (lbm/s) | Mean final speed error (rpm) | Final mean thrust (lbf) |
|---|---|---|---|
| A | 0.046757 | 2.0483 × 10⁻⁹ | 20,592.737 |
| B | 0.028062 | −0.000106 | 20,592.739 |
| C | 0.013363 | −0.140092 | 20,596.228 |
| D | 0.003580 | −1.047744 | 20,619.019 |
| E | 0.000593 | −0.394656 | 20,602.648 |
| F | 0 | −0.000251 | 20,592.735 |

Original D has the shortest measured settling time, but its final mean thrust is 26.282 lbf higher than A and its mean speed error has the largest magnitude in this set. Settling within a band around its own terminal mean therefore answers only part of the design question. Its integrated absolute speed error also exceeds A’s despite the shorter settling time.

### 9.2 Corrected experiment at the intended gains

The revised script `C2_LinearSweep.m` applies the square root of each desired nonnegative effective fraction to both components. Multiplying the two components then restores the intended fraction. An equivalent arrangement for this model would place one scalar multiplier after the component product. The square-root convention depends on this specific pair of multiplicative inputs.

**Corrected sensitivity study.** Here β is the effective gain fraction. The original row letters are reused only within this explicitly identified experiment.

| Run | β | Overshoot (%) | Rise (s) | Settle (s) | Final error (rpm) | Peak I (lbm/s) |
|---|---|---|---|---|---|---|
| A | 1 | 25.9696 | 0.675 | 4.990 | 2.0483 × 10⁻⁹ | 0.046757 |
| B | 0.75 | 20.6856 | 0.735 | 6.130 | −1.2738 × 10⁻⁸ | 0.036285 |
| C | 0.50 | 14.8399 | 0.795 | 7.960 | −0.000744 | 0.025234 |
| D | 0.25 | 7.9804 | 0.900 | 10.960 | −0.140092 | 0.013363 |
| E | 0.10 | 2.7832 | 1.005 | 7.690 | −0.889451 | 0.005627 |
| F | 0 | 0 | 1.065 | 1.990 | −0.000251 | 0 |

![LinearSweep-21d6e9b3a3784bbf9f99ac4777478825.png](Figures/LinearSweep.png)

*Figure 4. Corrected sweep at the stated effective gain fractions. The time axes emphasize the transient. Settling was computed on the full record, including any late excursions beyond the plotted range.*

The two experiments share three effective settings. Original A and corrected A reproduce the same reference response. Original C and corrected D both retain one quarter of the effective gain and agree on every reported metric. Both F runs reproduce the zero-integral comparison. All twelve cases returned zero samples with a nonzero selector code or request–demand discrepancy after the command.

## 10. What the gain sweep established

### 10.1 Why settling time changes unevenly

Reducing effective integral gain consistently reduced overshoot across the measured settings. Settling time followed a different pattern. With moderate integral action the fan can exceed its target while retaining enough correction to stay outside the thrust band for an extended interval. Lower integral gain also reduces the rate at which negative error removes that correction. The observed histories are consistent with this explanation.

The definition of settling introduces a second effect. A response that peaks inside the 2% band can settle on the initial rise. A slightly larger peak can create an additional excursion and make settling depend on the much later return. Original D peaked 1.3872% above its terminal reference. Corrected E peaked 2.7832% above its own. These cases straddle the threshold. A smooth change in response shape can therefore produce a sharp change in the reported time.

### 10.2 Which setting should be retained?

The original gain setting gives the shortest rise. Zero integration minimizes overshoot and produces the smallest IAE in the original sweep. The 6.25% setting gives the shortest observed settling time. None of these facts establishes a universal optimum. A decision depends on the acceptable thrust excursion, speed tracking requirement and sensitivity to feedforward error.

The earlier designation of 25% effective gain as the setting that produced 1.3872% overshoot is withdrawn. The measured candidate with that result is 6.25%. Keep the 6.25%, 10%, 25% and zero-integral settings as distinct comparison cases. Preserve the original full-gain run and C1 as controls.

## 11. From a delay hypothesis to a single weighted integrator

### 11.1 Why the experiment changed direction

The first proposal after the gain sweep was to delay the PI correction by a few milliseconds. Feedforward would act first, giving the fan time to respond before feedback added fuel. This proposal was motivated by the sequence in Figure 2. The correction was largest just as the fan reached its target.

Tracing the state update exposed a difficulty. Delaying the output would allow the integrator to keep accumulating error. A correction calculated early in the maneuver could reach the engine after the error had already diminished. At the recorded update interval, a one-sample delay would shift the entire feedback contribution by 15 ms. No delay variant was simulated. The design moved instead to controlling what enters the integrator.

A second proposal was to suppress integration at the initial instant. In a trimmed system with zero speed error and no request–demand mismatch, the integrator input is already zero. The important interval begins just after a command change. Feedforward has advanced to the new equilibrium estimate, but the fan has yet to acquire the energy required to reach the new speed.

That observation raised a more useful question. If the fan falls behind its target by the same number of rpm in two experiments, should the controller always apply the same integral correction? A fan responding normally to a recent increase in PLA and a fan losing speed under a steady command can produce the same instantaneous error. Only the former has an expected command transient.

### 11.2 C2-IS as a control experiment

The first design, integral separation (IS), uses only the magnitude of the instantaneous error. Define a dimensionless weight w(x) and a weighted error g(x).

```text
w(x) = 1 / [1 + (x / e₀)²]
g(x) = w(x) x
e₀   = 57.1 rpm
```

The threshold is half of the 114.2 rpm change in the calibration maneuver. It was a design choice. At that magnitude the weight is one half. At twice that magnitude the weight falls to one fifth. The same law applies to positive and negative errors.

![Integral separation subsystem](Figures/AGTF30_C2_IS.png)

*Architecture C. Simulink implementation of C2-IS. The incoming speed error splits into the direct signal and a smooth weighting function. Their product replaces the speed-error input to the integral branch. The proportional path retains the unweighted error.*

The function g has a useful but consequential property. For positive errors it reaches its maximum at e₀ and then decreases. For a sufficiently large speed deficit, increasing the deficit further can reduce the input to the integrator. The controller therefore suppresses a large unexpected disturbance just as it suppresses a large commanded acceleration. The constant-PLA experiment in Section 13 tests this prediction.

### 11.3 C2-RM and the reference trajectory

Let r denote requested corrected speed, y the sensed corrected speed and x the expected response. A first-order model predicts x from the command. Its initial value is the trimmed corrected speed. The model uses the previous state and current request to update the next sample.

```text
a        = 1 − exp(−Ts / τ)
x[k+1]   = x[k] + a (r[k] − x[k])
e_c[k]   = r[k] − x[k]             expected command transient
e_d[k]   = x[k] − y[k]             model-following residual
e[k]     = e_c[k] + e_d[k]         measured tracking error
```

The calibration script fitted the time constant by minimizing the sum of squared differences between the predicted trajectory and corrected speed reconstructed from the zero-integral run. It searched from one sample interval to 5 s. The implemented value was rounded to 0.685 s. The reference therefore reflects a local closed-loop experiment, including its proportional feedback. It is not a separately identified open-loop engine time constant.

![Weighted command and residual subsystem](Figures/AGTF30_C2_RM.png)

*Architecture D. Simulink implementation of C2-RM. The Unit Delay stores the expected speed. The residual is computed as total error minus command error, algebraically equal to expected minus sensed speed. The two paths meet before the common PI integrator.*

The residual includes every departure from the expected trajectory. An imperfect time constant, sensing dynamics, limiter action and fuel delivery errors can all contribute. A nonzero residual is evidence of a discrepancy. Identifying its physical source requires additional information.

### 11.4 Why one integrator was sufficient

The initial proposal used two integral branches, with a second branch switching on when a disturbance was detected. This requires a detection rule and a decision about the stored state when that branch switches off. With a common integral coefficient and no independent reset or saturation, the derivative of the sum of two integral states equals the sum of their inputs. This permits one integral state with two continuously weighted inputs.

| Controller | Input q to the integral correction | Response to a settled reference |
|---|---|---|
| C2 | e | Full scheduled gain |
| C2-IS | g(e) | Attenuation depends on total error |
| C2-RM | g(e_c) + γ e_d | Full scheduled gain when γ = 1 and e_c = 0 |

The initial weighted-controller comparisons used γ = 1. Section 33 subsequently varied the residual weight and retained γ = 1 for G36. Each variant retains the scalar scheduled Ki after the two schedule components have been combined, the proportional path, the equilibrium table and the request–demand feedback.

```text
request[k] = FF[k] + Kp[k] e[k] + I[k]
I[k+1]     = I[k] + Ts Ki_eff[k] (q[k] − Kaw (request[k] − demand[k]))
```

**A revealing equivalent form** follows by substituting e_d = e − e_c. With γ = 1, the RM input becomes q = e − [1 − w(e_c)] e_c. The subtracted term depends only on the request history and reference state. At a fixed reference trajectory, an incremental change in sensed speed therefore enters q with the same coefficient as in C2. This explains why the controller can attenuate predictable command error without multiplying every discrepancy by the same small weight. The scheduled Ki and engine dynamics can still change along different trajectories.

## 12. Command tracking without a disturbance

The first comparison held all three controllers at the PLA 60 trim and applied the same 0.1 s transition to PLA 64. The purpose was to separate the benefit of weighting itself from the additional benefit of predicting the command trajectory. The response measures follow Section 7. Final error is a signed mean in rpm. All three runs had zero selector flags.

| Controller | Thrust overshoot (%) | Rise (s) | Settling (s) | Final error (rpm) |
|---|---|---|---|---|
| C2 | 25.9696 | 0.675 | 4.990 | 2.0483 × 10⁻⁹ |
| C2-IS | 12.0779 | 0.855 | 4.645 | 1.0051 × 10⁻⁷ |
| C2-RM | 13.6372 | 0.810 | 4.585 | −2.5178 × 10⁻⁸ |

![Undisturbed speed, integral and thrust comparison](Figures/Comparison.png)

*Figure 5. Undisturbed PLA 60 → 64 maneuver. Read the integral contribution alongside speed error and thrust. Both weighted controllers trade some rise speed for a smaller excursion.*

The simpler controller produced the smallest overshoot. RM settled 0.060 s sooner than IS, a difference of four logged intervals. C2 remained fastest through the rise interval. These results alone offered little reason to add a reference state. The design rationale depended on a different prediction, namely that IS would impede recovery when the error arose independently of a command change.

## 13. Disturbance rejection at a fixed throttle

### 13.1 An intervention downstream of the controller

The next experiment held PLA at 60 and the target at 1528.6 rpm. Two timed Step blocks created a rectangular pulse. A subtraction block in the FMV subsystem applied it after the first-order actuator and fuel transport delay, immediately before Wfact. This location left the selected demand intact and prevented the controller from receiving advance knowledge of the imposed change.

```text
request → selector → actuator → delay → subtraction → Wfact → engine
                                            ↑
                           d(t) = A [step(t−20) − step(t−35)]
Wfact(t) = delayed actuator flow(t) − d(t)
A        = 0.0774866141471026 lbm/s
```

The pulse removed a fixed 10% of the initial PLA 60 fuel trim. Its magnitude stayed constant as the actuator moved. It represents an imposed delivery error. No particular mechanical fault was identified or modeled.

### 13.2 What the actuator had to compensate

| Time (s) | Before injection (lbm/s) | Removed (lbm/s) | Delivered (lbm/s) |
|---|---|---|---|
| 19.995 | 0.774866142 | 0 | 0.774866142 |
| 20.010 | 0.774866142 | 0.077486614 | 0.697379528 |
| 34.995 | 0.852352969 | 0.077486614 | 0.774866355 |
| 35.010 | 0.852352968 | 0 | 0.852352968 |
| 49.995 | 0.774865783 | 0 | 0.774865783 |

*Selected C2 samples. The first samples after each pulse edge fall 10 ms after the prescribed edge. The delivery difference was checked against the pulse at every logged sample.*

By 34.995 s the actuator supplied almost exactly the additional flow required to cancel the shortfall. At 35.010 s the imposed subtraction disappeared while that correction was still present. The rebound therefore tests the controller’s ability to remove a previously useful correction. The same integral memory that contributed to acceleration overshoot now enabled compensation for a sustained offset.

![Constant PLA fuel disturbance and recovery](Figures/Disturbance.png)

*Figure 6. Fixed-PLA disturbance test. C2 and RM coincide. The top panel separates the actuator signal from delivered flow. The remaining panels show the effect on speed error, the integral contribution and net thrust.*

### 13.3 Rejection and restoration

Speed dip and rebound are magnitudes relative to the requested speed. Thrust excursions use the pre-disturbance mean. Recovery is elapsed time from the corresponding edge until speed enters and stays within ±1 rpm through that interval. This tolerance was chosen for comparison. IAE is integrated separately on samples during the pulse and from removal through the last sample.

| Phase and metric | C2 | C2-IS | C2-RM |
|---|---|---|---|
| Loss · speed dip (rpm) | 50.493 | 52.605 | 50.493 |
| Loss · thrust dip (lbf) | 1248.763 | 1300.453 | 1248.763 |
| Loss · IAE (rpm·s) | 116.635 | 165.531 | 116.635 |
| Loss · recovery (s) | 4.630 | 6.385 | 4.630 |
| Restoration · speed rebound (rpm) | 49.018 | 51.001 | 49.018 |
| Restoration · thrust rebound (lbf) | 1220.869 | 1271.427 | 1220.869 |
| Restoration · IAE (rpm·s) | 104.124 | 142.627 | 104.124 |
| Restoration · recovery (s) | 6.370 | 5.350 | 6.370 |
| Mean error, 34 ≤ t < 35 s (rpm) | 0.000221 | 0.002174 | 0.000221 |
| Mean error, t ≥ 49 s (rpm) | 0.000336 | −0.001105 | 0.000336 |

The logged command component remained exactly zero. The maximum absolute C2–RM differences in speed error and thrust were both zero. This is a stringent implementation check because the model equations predict equality when the command is constant and the reference is initialized at the target. No selector mismatch occurred.

IS accumulated more absolute error during both phases, yet returned inside the chosen band sooner after removal. The ranking depends on whether the engineering requirement penalizes the duration of the last small excursion or the entire magnitude history. The constant-throttle test verified the limiting case of the equations. Simultaneous command and disturbance inputs were needed to test the two paths together.

## 14. Simultaneous acceleration and fuel loss

### 14.1 A test that exercises both inputs

The fixed-command case could not distinguish a well-chosen reference time constant from a poor one because the expected trajectory remained constant. The next experiment started the same 15 s shortfall at 20 s, exactly when PLA began to rise from 60 to 64. The schedule immediately called for higher fuel while the imposed delivery error acted in the opposite direction. At 35 s the pulse ended without a further command change.

![Three controllers and the two RM error paths under simultaneous inputs](Figures/Combined.png)

*Figure 7. Combined experiment. The upper panels compare the engine responses. The lower panels separate the expected command lag from the residual and show how their contributions reach the shared integrator. The residual remains active after the expected command lag decays.*

### 14.2 A single sample explains the control law

At 20.115 s the requested corrected speed was 1642.8 rpm. RM had a total error of 121.895462 rpm. Of this, 105.060638 rpm represented the gap between requested and expected speed. The remaining 16.834825 rpm represented the gap between expected and sensed speed. The command weight was 0.228030. Multiplying only the command term by that weight and adding the residual gave 40.791827 rpm at the weighted input.

| C2-RM quantity at 20.115 s | Logged value |
|---|---|
| Net thrust | 17,487.343 lbf |
| Integral contribution | 0.002098698 lbm/s |
| Requested and selected fuel | 0.918118726 lbm/s |
| Delayed actuator output | 0.806589509 lbm/s |
| Imposed shortfall | 0.077486614 lbm/s |
| Fuel delivered to engine | 0.729102895 lbm/s |

The difference between request and delivery has two parts here. The delayed actuator had yet to reach the new demand, and the experiment removed additional fuel after that delay. Calling the entire difference an injected fault would overstate the imposed shortfall. The maximum absolute residual of e − (e_c + e_d) was zero across the logged run. This verifies the arithmetic of the decomposition. It cannot by itself identify the cause of e_d.

### 14.3 Three measures of disturbance response

The disturbance interval contains both the acceleration and the shortfall. To isolate the change relative to a clean maneuver, each disturbed trace was paired with its own undisturbed controller history at identical times. The paired area integrates |e_disturbed − e_clean|. Subtracting the two IAEs would answer a different question because errors of opposite sign can cancel before the absolute value is taken.

| Metric | C2 | C2-IS | C2-RM |
|---|---|---|---|
| Clean IAE over pulse window (rpm·s) | 119.773 | 96.452 | 97.307 |
| Combined IAE over pulse window (rpm·s) | 131.936 | 210.705 | 146.047 |
| Paired difference area (rpm·s) | 101.679 | 171.832 | 101.703 |
| Maximum speed above target during pulse (rpm) | 6.940 | 0.343 | 2.804 |
| Thrust overshoot during pulse (%) | 6.112 | 0.301 | 2.469 |
| IAE after restoration (rpm·s) | 97.630 | 126.484 | 97.629 |
| Speed rebound (rpm) | 42.451 | 43.519 | 42.450 |
| Thrust above clean endpoint after restoration (lbf) | 1217.427 | 1248.713 | 1217.424 |

Compared with C2, RM reduced the measured thrust overshoot by approximately 59.6% in this case. Its paired area was only 0.0235 rpm·s greater. Compared with IS, RM reduced the pulse-window IAE by approximately 30.7%. C2 nevertheless had the lowest total tracking error during the pulse. The results distinguish three questions about the same response. How far did the engine go beyond its target? How long and how far was it away from the target? How much did the imposed disturbance alter its trajectory?

The shortfall also reduced thrust overshoot for all three controllers relative to their clean maneuvers. Less delivered fuel opposed the requested acceleration. This was the reason to reverse the disturbance sign and the command direction in the next stage.

## 15. Six experimental families

### 15.1 Common protocol and accounting

The study completed **44 distinct simulations** spanning 16 comparison rows for three controllers. Four of the 48 entries reuse unchanged C2 and IS results in the reference-time-constant study. Each run contains 3,334 timestamped samples. The shared nominal case links the timing, magnitude and reference-model experiments. Treating every reused entry as an independent replication would overstate the evidence.

The nominal case is PLA 60 → 64, a 0.1 s ramp beginning at 20 s and a 10% shortfall from 20 to 35 s. Unless specified, only the named factor changes. Pulse width is always 15 s. A delayed onset also delays restoration. All percentages refer to the same PLA 60 trim of approximately 0.774866 lbm/s. Even the deceleration case uses this fixed denominator. The model receives an additive offset after its actuator delay. Temperature offset, altitude and Mach number remain zero.

| Family | Controlled change | Main question |
|---|---|---|
| Timing | Onset at 20, 20.5 or 22 s | Does the loss overlap the original peak? |
| Magnitude | 5%, 10% or 15% shortfall | Does attenuating a large error slow recovery? |
| Direction | 5% or 10% additional fuel | What if the disturbance reinforces acceleration? |
| Deceleration | PLA 64 → 60, clean and with 10% loss | How does the controller behave when the speed error reverses? |
| Off-grid targets | PLA 60 → 62 or 66, clean and with 10% loss | Do comparisons persist between calibration knots? |
| Reference dynamics | τ of 0.3425, 0.685 or 1.37 s | How dependent is RM on its expected trajectory? |

### 15.2 How to read the matrix

**IAE in Sections 15–16 spans the entire post-command record** from the first sample at or after 20 s through 49.995 s. It includes restoration. Section 14 separated the two windows. For example, 131.936 rpm·s describes C2 during the nominal pulse and 229.566 rpm·s describes the complete post-command response. Integrating disjoint groups of samples omits the trapezoid between them, so the two window integrals need not add exactly to the whole-record result.

The percentage columns measure the largest directional excursion between command onset and the scheduled end of the pulse. Let B and C be the corresponding undisturbed controller’s initial and final thrust means for that maneuver. The percentage is 100 times the positive part of the maximum of (F − B)/(C − B) − 1. With a falling command the denominator is negative, so the measure captures undershoot. Clean controls use the same nominal cutoff. These percentages exclude the later rebound, which appears in the recovery metrics.

![Full post-command error and directional excursion by test case](Figures/Matrix.png)

*Figure 8. The left panel includes recovery. The right panel ends at the scheduled restoration time. Clean runs inject no fuel offset. The C2 and IS bars repeated at the fast and slow reference settings are shared controls.*

![Representative error histories from each experiment family](Figures/Traces.png)

*Figure 9. Corrected-speed histories from one case in each family. The two vertical markers indicate the start and end of the fuel pulse. The sign of the error reveals when an apparently small peak conceals a long period below target.*

## 16. Results by research question

In all six tables, IAE is in rpm·s and the three percentage columns report directional thrust excursion. IS and RM abbreviate C2-IS and C2-RM.

### 16.1 When the disturbance begins

| Case | C2 IAE | IS IAE | RM IAE | C2 % | IS % | RM % |
|---|---|---|---|---|---|---|
| 20.0 s | 229.57 | 337.19 | 243.68 | 6.11 | 0.30 | 2.47 |
| 20.5 s | 201.88 | 299.81 | 232.83 | 1.16 | 0.29 | 0.75 |
| 22.0 s | 242.86 | 294.84 | 248.06 | 25.97 | 11.52 | 13.45 |

C2 accumulated the least absolute error at every tested onset. A half-second delay reduced the C2 peak to 1.16%, but a two-second delay left it at 25.97%. The original C2 thrust peak occurred at 21.915 s, just before the 22 s disturbance. A later shortfall cannot erase an excursion that has already occurred. The timing comparison makes this dependency explicit.

### 16.2 How much fuel is missing

| Case | C2 IAE | IS IAE | RM IAE | C2 % | IS % | RM % |
|---|---|---|---|---|---|---|
| 5% loss | 163.35 | 167.98 | 156.98 | 13.49 | 1.02 | 4.99 |
| 10% loss | 229.57 | 337.19 | 243.68 | 6.11 | 0.30 | 2.47 |
| 15% loss | 317.99 | 608.80 | 343.24 | 3.48 | 0.29 | 2.19 |

At the smallest shortfall RM gave the lowest IAE. At the two larger shortfalls C2 did. In the 15% case, IS accumulated 608.80 rpm·s while producing only 0.29% thrust overshoot. RM accumulated 343.24 rpm·s. The small IS excursion concealed the largest tracking penalty in the matrix. This finding is consistent with the decline of g(e) beyond its peak at 57.1 rpm.

### 16.3 What happens when fuel increases unexpectedly

| Case | C2 IAE | IS IAE | RM IAE | C2 % | IS % | RM % |
|---|---|---|---|---|---|---|
| 5% excess | 190.56 | 182.15 | 161.08 | 41.73 | 30.64 | 27.99 |
| 10% excess | 270.39 | 331.70 | 238.16 | 58.83 | 51.43 | 45.19 |

Reversing the sign changed the ranking. RM produced the lowest IAE and smallest excursion at both magnitudes. In the 10% test even that smallest excursion was 45.19% of the clean commanded thrust change. This is a substantial fraction of the maneuver. The comparison supplies no basis for declaring it acceptable.

### 16.4 Whether the response is symmetric in deceleration

| Case | C2 IAE | IS IAE | RM IAE | C2 % | IS % | RM % |
|---|---|---|---|---|---|---|
| 64 → 60 clean | 132.09 | 102.81 | 103.85 | 27.14 | 12.75 | 14.32 |
| 64 → 60 with loss | 300.29 | 391.64 | 262.13 | 60.36 | 53.61 | 46.12 |

A separate steady-state initialization established PLA 64 before the downward ramp. IS led on both metrics in the clean run. With a shortfall, the fuel reduction reinforced the command and RM led on both metrics. All three controllers experienced brief selector intervention during deceleration. The result describes the complete closed loop, including its protection logic.

### 16.5 Whether the effect persists between calibration points

| Case | C2 IAE | IS IAE | RM IAE | C2 % | IS % | RM % |
|---|---|---|---|---|---|---|
| 62 clean | 62.83 | 56.64 | 57.25 | 27.52 | 20.56 | 21.85 |
| 62 with loss | 215.45 | 314.01 | 222.42 | 4.19 | 1.50 | 3.91 |
| 66 clean | 165.40 | 123.39 | 121.20 | 24.07 | 8.58 | 8.90 |
| 66 with loss | 251.48 | 347.87 | 258.51 | 8.03 | 0.00 | 0.37 |

PLA 62 and 66 are absent from the 11-point calibration grid. Both weighted controllers reduced thrust overshoot relative to C2 in all four comparisons. C2 had the lowest IAE under both shortfalls. At PLA 66 the IS response registered zero directional overshoot before removal while accumulating 347.87 rpm·s. The experiment tests closed-loop behavior at interpolated targets. An independently solved equilibrium at each intermediate target is still needed to isolate the table’s prediction error.

### 16.6 Sensitivity to the assumed reference response

| Case | C2 IAE | IS IAE | RM IAE | C2 % | IS % | RM % |
|---|---|---|---|---|---|---|
| 0.3425 s | 229.57 | 337.19 | 236.17 | 6.11 | 0.30 | 4.34 |
| 0.685 s | 229.57 | 337.19 | 243.68 | 6.11 | 0.30 | 2.47 |
| 1.3700 s | 229.57 | 337.19 | 267.94 | 6.11 | 0.30 | 0.37 |

The fast trajectory reduced RM’s IAE to 236.17 rpm·s but increased the excursion to 4.34%. Doubling the fitted time constant reduced the excursion to 0.37% and increased IAE to 267.94 rpm·s. A slower reference keeps a larger portion of the initial lag in the command component for longer. With the present weighting law, that changes how much of the error reaches the integral state. Only the reference dynamics changed in these runs. The choice of τ therefore belongs in any future tuning study alongside the gains and threshold.

## 17. Temperature, rotating speeds and compressor operability

### 17.1 What was measured

The matrix records station 4 and 4.5 total gas temperatures from out_S4.Tt and out_S45.Tt in degrees Rankine. The mechanical fan, high-pressure and low-pressure speeds come from the FAN, HPC and LPT map Nmech outputs. The fan and low-pressure turbine are geared, so their mechanical speeds differ. These rpm measurements are separate from the corrected speed used for tracking. The three surge margins are the logged SMFan, SMLPC and SMHPC outputs in percent.

For each comparison entry we retained the first timestamp of each extreme in four windows. These are the entire run, the interval from command onset onward, the scheduled pulse interval and the recovery interval. Clean controls use the same window boundaries. This produces 192 window records including repeated controls. When the highest or lowest sample occurs more than once, the table reports its first occurrence within that window.

### 17.2 Most extreme post-command observations

Each cell gives the value followed by its absolute simulation time in seconds. Entries in different rows can come from different experiments and must not be interpreted as one simultaneous operating state.

| Measurement | C2 | C2-IS | C2-RM |
|---|---|---|---|
| Peak T4 (°R) | 2915.123 at 20.445 | 2911.770 at 35.010 | 2911.770 at 35.010 |
| Peak T45 (°R) | 2042.277 at 20.460 | 2042.130 at 35.010 | 2042.130 at 35.010 |
| Peak fan (rpm) | 1732.530 at 35.955 | 1733.464 at 36.045 | 1732.530 at 35.955 |
| Peak HP (rpm) | 20498.743 at 35.820 | 20501.029 at 35.895 | 20498.743 at 35.820 |
| Peak LP (rpm) | 5370.843 at 35.955 | 5373.738 at 36.045 | 5370.842 at 35.955 |
| Min fan SM (%) | 8.990 at 21.135 | 9.058 at 21.165 | 9.087 at 21.105 |
| Min LPC SM (%) | 11.764 at 20.895 | 12.001 at 20.955 | 12.083 at 20.955 |
| Min HPC SM (%) | 22.306 at 20.340 | 22.674 at 20.310 | 22.633 at 20.310 |

![Engine temperatures, shaft speeds, surge margins and selector samples](Figures/Envelope.png)

*Figure 10. Post-command extrema across the matrix. The bottom-right panel counts full-run selector flags. Base is the nominal pulse. The next two labels denote delays in seconds. Signed magnitudes indicate fuel removal or addition. C62 and C66 are clean off-grid controls. The two downward cases start at PLA 64.*

**The location of the peak matters.** C2 reached its highest T4 and T45 in the clean PLA 66 run during the initial ramp response. IS and RM reached their highest T4 at 35.010 s in the 15% shortfall case, immediately after the offset disappeared. Their highest T45 occurred at the same timestamp in the disturbed PLA 66 case. Temperature traces therefore need to extend beyond the apparent end of the disturbance.

All three controllers reached their highest mechanical speeds in the disturbed PLA 66 experiment after fuel delivery returned. The HP maximum preceded the fan and LP maxima. The lowest fan and LPC margins occurred in disturbed deceleration. The lowest HPC margins occurred during the clean PLA 66 acceleration. An acceleration-only test would have missed the lowest observed fan and LPC margins.

The earlier PLA 40 → 80 equivalence experiment is outside this matrix. Its full-run fan minimum of 1.492657% at 4.770 s occurred before that maneuver, whereas the values above describe post-command samples in a smaller range of PLA. Differences between these two minima cannot be attributed to a controller improvement.

### 17.3 When protection logic changed the requested fuel

The check counts a sample whenever the selector code is nonzero or the speed-loop request differs from the selected demand. Inspection of the flagged samples confirmed signed request–demand differences. Eight unique runs contained 28 flagged samples in total. No other matrix run was flagged.

| Case | Code | C2 samples | IS samples | RM samples |
|---|---|---|---|---|
| 60 → 66 clean | 2 | 1 | 0 | 0 |
| 60 → 66 with loss | 2 | 1 | 0 | 0 |
| 64 → 60 clean | 6 | 7 | 3 | 3 |
| 64 → 60 with loss | 6 | 7 | 3 | 3 |

Code 2 appeared at 20.100 s. The selected demand was below the request. Code 6 appeared from 20.100 through 20.190 s in C2 and through 20.130 s in IS and RM. In these samples the selected demand exceeded the request. The timestamps identify discrete observations. The identity of each physical limiter is left open pending a verified selector legend.

## 18. Interpretation and limits of the evidence

### 18.1 The control question changed during the study

The initial goal was a faster response. Feedforward supplied that speed but revealed an integral correction that remained positive after the speed crossing. Reducing Ki changed the size and duration of that correction. Weighting all large errors reduced command overshoot but also reduced the response to an unexpected shortfall. Separating the predictable command lag from the residual addressed that specific conflict.

The most useful result is the dependence of the controller ranking on the sign and timing of the disturbance. A shortfall during acceleration can conceal excess fuel correction. The same shortfall during deceleration can amplify the excursion. This explains why the nominal combined experiment was insufficient as a design criterion and why the reversed-sign cases changed the assessment.

### 18.2 What the comparisons can support

RM is a defensible candidate for further study when both thrust excursions and disturbance response matter. A designer prioritizing absolute speed error during large fuel deficits would have reason to retain conventional C2 as a benchmark. A designer prioritizing overshoot on clean acceleration would have reason to retain IS. The current evidence cannot establish which controller minimizes a mission-level cost because no acceptance limits or mission weights were specified.

The three variants share the original scheduled gains. Section 31 later searched conventional and reference-model PI gains independently. Only their original schedules cleared the strict gain-only qualification. The IS threshold was selected from the same speed change used to develop C2. The RM time constant was fitted on the same model and maneuver. Repeated baseline cases verify implementation consistency. They do not estimate statistical uncertainty or establish performance on an independent engine.

### 18.3 Limits of the engine evidence

The 44 runs in this matrix used sea-level static conditions, nominal model parameters and deterministic inputs. The synthetic delivery pulse is downstream of the selector. Agreement between request and demand can coexist with a large delivered-flow deviation. No actuator failure probabilities, hardware dynamics beyond the supplied model, real-engine stability margins or certification limits have been established.

The reported temperatures are gas-path outputs. They do not directly measure blade metal temperature or component life. The observed surge margins characterize the supplied maps. This early matrix recorded extrema without applying acceptance thresholds. Section 30 introduces simulation screening limits and paired margin tests for C4. A smaller observed peak alone cannot establish safe operation. The results concern a simulated speed-control channel within an existing engine-control architecture.

## 19. Reproducing the initial experiments and planning the search

### 19.1 Evidence and analysis scripts

| Stage | Script or record | Verification |
|---|---|---|
| Reference | NASA_Baseline.mat and C1_ClosedLoop.mat | Compare inputs, timestamps, finite samples and shared histories |
| Calibration | Build_C2.m, C2_points.csv, C2_SLS.mat | Check convergence, monotonicity and table indexing |
| Small ramp | Run_PLA60_64.m, PLA60_64.mat, C1_PLA60_64.csv and C2_PLA60_64.csv | Restore the same initial state and compare PLA histories |
| Decomposition | DiagnoseC2.m, C2terms.csv, C2raw.mat and C2noI.mat | Reconstruct request and check the suppressed integral |
| First sweep | C2_Sweep.m, SweepData.mat and SweepResults.csv | Interpret the stored multiplier as s |
| Gain audit | CheckKi.m and compareRuns.m | Log Ki dimensions and independently infer local coefficients |
| Corrected sweep | C2_LinearSweep.m, LinearSweepData.mat and LinearSweepResults.csv | Interpret stored beta as the effective fraction |
| Weighted architectures | BuildStudy.m, InitStudy.m, RunStudy.m, Study.mat and Results.csv | Compare the seven PI interfaces, reference initialization and weighted sum |
| Constant PLA | RunDisturbance.m, Disturbance.mat and DisturbanceMetrics.csv | Confirm the unchanged reference and exact C2–RM speed and thrust match |
| Combined maneuver | RunCombined.m, Combined.mat and CombinedMetrics.csv | Compare component sum, injected loss and paired undisturbed history |
| Six families | RunMatrix.m, ReportMatrix.m and 44 individual run files | Check the actual PLA, loss, aligned sensor samples and reference variants |
| Performance and extrema | Performance.csv, Extrema.csv and SelectorEvents.csv | Use SourceRun for the underlying run and Window for time boundaries |
| Interactive plots | WriteExplorer.m and Explore.html | Inspect a signal and case. Numerical tables use the full traces |

Run the scripts in fresh MATLAB sessions with the archived model dependencies available. The sweep scripts use the saved C2 subsystem and model-specific block identifiers. They insert the blocks in memory and close the model without saving. A manually modified copy with extra scaling can inadvertently apply the adjustment twice. The first test must reproduce the archived C2 thrust history exactly, and the last must return a zero integral trace. Retain the original CSV and MAT files before rerunning a script that writes fixed output names.

The matrix runner skips existing result files. To reproduce the matrix from scratch, use a clean output directory containing the scripts, template, weighted model files and PLA60_64.mat. Preserve the original results separately. The source AGTF30 engine, C2 model and T-MATS library remain required dependencies. The dashboard displays every third recorded sample, rounded to six decimal places. All tabulated metrics use the original samples.

A duplicated engine-model path generated a MATLAB warning during initialization of the downward maneuver. The temporary copy and original AGTF30_eng.mdl had identical file hashes. A repository commit was not recorded for the original installation. The output filenames and configuration establish the local evidence, with this remaining provenance limitation.

### 19.2 How the initial plan changed

The initial comparisons motivated a separate validation matrix and a comparison across flight conditions. Sections 29–36 describe the training and validation sets. Section 38 changes the flight environment while retaining a common throttle maneuver. The later tests leave engine deterioration, realistic sensor uncertainty and rapid reversal before the integral state settles open.

The early plan considered independent proportional and integral multipliers, the command half-weight threshold and the reference time constant. The executed search first varied the two schedule multipliers for C0 and C2-RM. C4.2 then added reference time constant, feedforward fraction and residual weight while holding the half-weight threshold at 57.1 rpm.

The proposed one-dimensional proportional sweep at 0.5, 1, 1.5, 2, 3 and 5 remained a planning exercise. The executed sensitivity grid crossed 0.8, 1.0 and 1.2 on each axis (Section 30).

The final objectives were integrated absolute speed error, clean directional thrust overshoot and clean response time. Recovery and protection use were assessed separately. Sections 29–30 define the aggregation and qualification rules.

A later model-reference adaptive experiment would require an explicit target response, a rule for bounding the adaptive correction and tests of behavior when limiters take authority. Compare the adaptive and fixed controllers on identical withheld maneuvers. The current experiment provides no evidence that online adaptation is necessary.

## 20. Conclusions from the initial controller comparisons

The development sequence began with a request for faster fan-speed control and ended with a question about which part of a speed error should enter the integral state. A calibrated fuel schedule shortened rise time while revealing the cost of integrating predictable lag. The initial gain sweep also demonstrated why implementation details matter. A multiplier of 0.25 on both scheduled Ki factors retained 6.25% of the combined coefficient. The corrected 25% experiment gave 7.98% overshoot, compared with 1.39% at 6.25%.

The single-integrator reference controller preserved the baseline response at settled constant throttle, reduced clean command overshoot from 25.97% to 13.64% and achieved the lowest error and excursion in disturbed deceleration and both excess-fuel cases. Conventional C2 remained more accurate in several loss cases. The simplest weighted controller often produced the smallest overshoot while accumulating more speed error. Together, these results justify testing the reference-based design against equally tuned alternatives under independent operating conditions.

The most informative test was the reversal of the disturbance sign. A fuel loss had made an aggressive response look well damped. Additional fuel exposed the same response’s sensitivity to excess energy. Future comparisons should retain both signs, include the recovery interval and evaluate thermal and compressor behavior alongside speed tracking.

<a id='thermal-study'></a>

## 21. Can a fuel request anticipate turbine temperature?

The preceding experiments changed how much speed error the integrator remembers. An additional question emerged when the feedforward schedule moved faster than the core could accelerate. Could a controller anticipate the thermal consequence of its own request? We separated this question into three experiments. First, what explains the observed heating? Second, what can we forecast using measurements and commands? Third, what happens if we choose a different command at exactly the same point in a maneuver?

The first two analyses reuse archived PLA 40 to 80 histories. The intervention tests and the new closed-loop comparison use a clean PLA 60 to 64 acceleration at sea level, Mach zero and standard temperature. The larger maneuver remains untested with C3. All times are absolute simulation seconds unless explicitly described as elapsed. All temperatures are total temperatures in degrees Rankine. Fuel flow is in lbm/s.

### 21.1 TP-01. Separating airflow from fuel

At the burner inlet, station 36 carries air. Station 4 carries hot gas after fuel has been added. The largest absolute residual of W4 minus W36 minus delivered fuel was 3.55e-15 lbm/s in the four archived runs. This check supports using W36 as the denominator in the combustor fuel-air ratio. Station 45 follows the high-pressure turbine, where gas energy drives the high-pressure spool.

![Archived engine histories](Figures/C3/Thermal.png)

*Figure 21a. Archived PLA 40 to 80 acceleration. Similar C2 and C2-RM traces overlap. C2-IS reaches a different thrust level.*

![Initial response](Figures/C3/Onset.png)

*Figure 21b. The proposal, selected command and delivered fuel describe different points along the control path. At 20.115 s C2-RM requested 1.487048, the selector passed 0.365506 and the actuator delivered 0.280502 lbm/s.*

From 19.995 to 20.115 s, C2-RM delivered fuel increased 32.35% while W36 rose about 0.070%. T4 rose 261.249 degrees. T45 reached 1477.282 while the sensor read 1302.656. Its largest positive temperature gap was 308.251 degrees at 20.355 s. The upper fuel-to-pressure selector first governed at 20.025 s, followed by the T45 branch at 22.425 s. Selection indicates which branch governed the command. It does not prove that a physical temperature limit was crossed.

![Combustor heat correlations](Figures/C3/Relationship.png)

*Figure 21c. Each point pairs a sample of burner temperature rise, T4 minus T36, with delivered fuel or delivered fuel divided by W36.*

| Archived run | Pearson r with fuel | Pearson r with fuel/air |
|---|---:|---:|
| C1 | 0.821342 | 0.991934 |
| C2 | 0.843903 | 0.991067 |
| C2-IS | -0.208828 | 0.990563 |
| C2-RM | 0.843903 | 0.991067 |

The 20 to 30 s correlations describe co-movement within a single transient. They do not identify the effect of changing a command. In particular, using future airflow as a predictor would give the controller information it cannot have at decision time.

![Exploratory forecasts](Figures/C3/Forecast.png)

*Figure 21d. Exploratory C1 calibration with simulated internal states. C2-RM mean absolute errors for T4 and T45 were 2.401 and 1.686 degrees at 150 ms, 9.235 and 6.628 at 300 ms and 13.911 and 10.152 at 600 ms. The 150 ms worst underestimates were 57.928 and 39.464 degrees. This motivates a test without direct access to the true temperatures.*

### 21.2 TP-02. What can the controller observe?

For every forecast origin from 20 through 30 s, the regression uses sensed T45, sensed compressor discharge static pressure, sensed core speed and selected fuel demand, together with their changes over the previous four samples (60 ms). The targets are the simulated T4 and T45 ten samples later. Training standardizes columns on C1, fits both outputs by ridge regression with penalty 0.1 and leaves the intercept unpenalized. The C2-RM record uses those same coefficients. The control command is known internally. No true T4, true T45, delivered fuel or measured core airflow enters this predictor.

Mean absolute error averages absolute forecast minus target. Worst underprediction is the maximum of target minus forecast. The hold comparison uses the last sensed T45 as the future T45 estimate.

| Run | T4 MAE | T45 MAE | T4 worst under | T45 worst under | T45 sensor hold MAE |
|---|---:|---:|---:|---:|---:|
| C1 calibration | 3.908 | 2.759 | 45.667 | 31.969 | 80.888 |
| C2-RM evaluation | 3.957 | 2.822 | 197.694 | 140.758 | 79.587 |

![Forecast from sensor history](Figures/C3/Sensor.png)

*Figure 21e. Forecasts plotted at their target time. Negative residuals indicate underestimated temperature.*

Even a low average error concealed a 140.758-degree underestimate of T45. These runs share the same throttle profile. They establish neither independent flight-condition generalization nor a reliable protection bound. A second model was needed to ask what would happen under a proposed new fuel request.

### 21.3 TP-03. Changing only the proposed fuel

For identification, a test switch replaced the speed controller proposal upstream of the existing selector. Beginning at the first sample at or after 10 s, a seeded sequence (MATLAB rng 19) selected a request uniformly from 0.74 to 1.03 every ten samples. The selector and actuator remained active. The range and pulse duration are experiment design choices. The forecast uses one-sample-old sensed T45, Ps3 and core rpm, selected demand from 1, 6 and 11 samples ago, and the candidate request. Sensor delays are additional to the simulated sensor dynamics. The model uses the same standardized ridge procedure as TP-02 with a new calibration record.

![Identification signal](Figures/C3/Excitation.png)

*Figure 21f. Four seconds from the excitation run. The delivered fuel trajectories illustrate why treating a command as instantly delivered would distort a temperature forecast.*

Nine separate branches reran the same initialized simulation. For each origin the script verified exact equality of all logged comparison channels against the baseline before intervention. The candidate was held for ten 15 ms intervals. The temperature sample at origin plus 150 ms was scored. No alternate selector branch governed during any of these nine holds. These tests check a fixed future input, which differs from a closed loop that can revise it every sample.

![Matched candidate tests](Figures/C3/Branches.png)

*Figure 21g. Each column starts from one shared history. Vertical separation within a column measures the effect of changing the command. The same request can give different temperatures in different columns.*

| Origin (s) | Candidate | Delivered at +150 ms | T4 | Forecast T4 | T45 | Forecast T45 |
|---:|---:|---:|---:|---:|---:|---:|
|20.010|0.810|0.798503|2670.62|2672.19|1865.38|1866.48|
|20.010|0.885|0.848476|2742.99|2737.93|1916.98|1913.21|
|20.010|0.960|0.898449|2814.19|2803.66|1967.87|1959.94|
|20.310|0.810|0.843119|2704.01|2702.25|1890.62|1889.43|
|20.310|0.885|0.893092|2773.06|2767.98|1939.87|1936.16|
|20.310|0.960|0.943065|2841.23|2833.72|1988.62|1982.89|
|20.610|0.810|0.849538|2687.45|2685.23|1880.14|1878.89|
|20.610|0.885|0.899511|2754.23|2750.96|1927.69|1925.62|
|20.610|0.960|0.949485|2820.48|2816.70|1975.02|1972.35|

Each increase in the candidate increased T45 at all three origins. The highest candidate produced 102.48 degrees more T45 than the lowest at the first origin and 94.87 degrees more at the last. The linear model assigns the same slope to all three states. Over the nine branches, the T4 and T45 mean absolute errors were 4.531 and 3.270 degrees. Worst underpredictions were 10.532 and 7.927 degrees. These are local errors on a small intervention set. Comparing them directly with TP-02 would confound maneuver size, inputs and operating point.

### 21.4 The C3 controller in Simulink

C3 adds a predictive governor after the complete automatic C2-RM fuel proposal and before the existing limit selector. The PI gains, feedforward map, integral weighting, selector, fuel actuator and engine model are retained. This arrangement accounts for the proportional and integral terms even when the steady-state estimate is accurate. The original selected-demand feedback remains connected to anti-windup. Tests used automatic operation throughout. Manual operation has not been evaluated and the new governor sits downstream of the manual switch.

![Control system](Figures/C3/Integration.png)

*Figure 21h. Actual Simulink integration. Follow Wf Controller through the blue C3 subsystem to Limit Select. The second selector input still comes from the upper and lower limiter bank.*

![Reference controller](Figures/C3/RM.png)

*Figure 21i. Retained C2-RM controller. Trace the upper proportional path, lower integral path and additive feedforward schedule. The raw proposal is still logged before the governor.*

![Single integral weighting](Figures/C3/Weighting.png)

*Figure 21j. Reference-model weighting in the retained PI. HalfErrorRPM = 57.1 rpm, RefTau = 0.685 s and ResidualWeight = 1 are inherited experimental settings. The governor adds no second speed integrator.*

![Predictive governor](Figures/C3/Governor.png)

*Figure 21k. The governor uses delayed sensor and demand history to predict T45 under a held fuel proposal. The upper path carries the original proposal to the final minimum block.*

**Reading the diagram from left to right**

1. At sample k, take the proposal r from C2-RM. Construct x from sensed T45, sensed Ps3 and sensed core speed at k-1, followed by selected fuel demands at k-1, k-6 and k-11. Startup delays use the initial sensor sample and trim fuel. This eliminates a direct algebraic path from the selector back to itself.
2. Forecast the temperature ten steps ahead with the linear model **h = B(1) + B(2:7) x + B(8) r**. The stored row B in Fit.mat is the T45 column of the fitted model transposed. Its positive candidate slope is approximately 623.09 degrees R per lbm/s. The T4 model is diagnostic only.
3. Define a local soft target S as the C2-RM final mean T45 plus 10% of its increase from the pre-command mean. The pre-command window is [15,20) s and the final calibration window is t > 45 s. This gives **1936.428064 degrees R**. The 10% allowance was chosen for this study. It is neither a hardware rating nor NASA's temperature threshold. It uses the baseline of this exact maneuver.
4. Convert positive predicted excess to a fuel reduction **d = max(0, h - S) / B(8)**. Send **min(r, max(0.74, r - d))** to the existing selector. The floor comes from the excitation range and the final minimum prevents an increase above r. The floor does not ensure model validity outside the calibration range.
5. Recalculate every 15 ms. The model assumes a constant candidate for 150 ms, while the controller can change its mind after 15 ms. This is a single-horizon command governor with an analytic correction. It does not optimize a sequence of future fuel commands.

The offline reconstruction used the logged sensors, previous selected demand and original proposal to verify the Simulink forecast after filling the delay history. Maximum discrepancy was below 1e-6 degrees R. The governed command matched the algebraic rule to within 1e-7 lbm/s across the entire log. These checks verify implementation, not forecast accuracy.

### 21.5 Paired clean acceleration

Both models start from the same saved PLA 60 trim, with the same PLA ramp from 20.0 through 20.1 s to 64, no injected fuel disturbance and a 0.015 s fixed step. Sampling ends at 49.995 s. The comparison uses deterministic simulations at one operating condition. This is a design-point evaluation because the target was derived from the baseline.

**Metric definitions.** Peaks and minimum surge margins use samples from 20 s through the end. The common thrust change is the C2-RM mean from 45 s onward minus its mean over [15,20) s. Each trace is normalized relative to that same starting mean and change. Time to 90% is elapsed from 20 s to the first sample reaching 90%. Rise time subtracts the first 10% crossing from the first 90% crossing. Overshoot is the maximum normalized thrust above unity times 100. Final thrust is each controller's own mean from 45 s onward. Fuel and positive T45 excess above S are trapezoidal integrals over logged samples in [20,30] s. Integrated excess measures temperature and duration together. It is not a component life model.

| Metric | C2-RM | C3 |
|---|---:|---:|
| Peak T4 (degrees R) | 2810.774 | 2777.083 |
| Peak T45 (degrees R) | 1966.512 | 1942.208 |
| Time of T45 peak (s) | 20.415 | 20.400 |
| Peak sensed T45 (degrees R) | 1939.990 | 1932.927 |
| Positive T45 excess (degrees R s) | 29.275 | 3.796 |
| Time to 90% (s) | 1.045 | 1.390 |
| 10 to 90% rise (s) | 0.810 | 1.155 |
| Thrust overshoot (% of step) | 13.637 | 5.670 |
| Final mean thrust (lbf) | 20592.732 | 20592.735 |
| Delivered fuel in analysis window (lbm) | 9.160677 | 9.116653 |
| Peak fan speed (rpm) | 1657.329 | 1649.241 |
| Peak LP shaft speed (rpm) | 5137.721 | 5112.646 |
| Peak HP shaft speed (rpm) | 20237.806 | 20209.937 |
| Minimum fan surge margin (%) | 9.459 | 9.459 |
| Minimum LPC surge margin (%) | 13.560 | 13.560 |
| Minimum HPC surge margin (%) | 24.450 | 25.154 |
| Samples with nonzero NASA selector code | 0 | 0 |

![Closed-loop comparison](Figures/C3/Comparison.png)

*Figure 21l. C3 reduced peak T45 by 24.30 degrees and thrust overshoot by 7.97 percentage points. Rise time increased by 0.345 s. Final mean thrust differed by less than 0.003 lbf. The smaller integrated fuel quantity includes a slower buildup of thrust and cannot by itself demonstrate better efficiency.*

![Governor interventions](Figures/C3/Action.png)

*Figure 21m. The middle panel plots both forecasts at decision time. Shift them right by 150 ms to compare with their targets under the held-input assumption.*

The governor reduced the proposal for 135 samples from 20.100 through 22.110 s, with a largest reduction of 0.028421 lbm/s. At 20.250 s, a proposal of 0.916363 predicted 1952.256 degrees. C3 reduced it to 0.890961, which predicted 1936.428. At 20.400 s the plant reached 1942.208, exceeding the soft target by 5.780 degrees. Between those instants the controller revised the request repeatedly. The discrepancy therefore includes both forecast error and the difference between held and realized commands. The sensor read only 1871.269 at the true peak. Across the run its maximum remained below the soft target.

In both runs the NASA selector remained on the speed branch. The difference arose upstream in C3. A zero selector code does not imply the absence of C3 intervention. To see the intervention compare req against gov in C3.csv, then compare gov against u for selection and u against fuel for actuator response.

![Spools and margins](Figures/C3/Shafts.png)

*Figure 21n. All three shaft speed peaks decreased. Minimum HPC surge margin increased by 0.704 percentage points. The minimum fan and LPC margins were unchanged to the displayed precision.*

### 21.6 Decision and limits of inference

The governor traded acceleration speed for lower thermal excursion and lower overshoot in this one simulation. It missed its own soft target. The comparison does not isolate the value of prediction over a simpler fuel ramp or a retuned PI with the same rise time. A useful control experiment would match rise time first and then compare temperature exposure. The local fit, fixed target and fuel floor should be reviewed before any transfer to another operating point. Sections 22–26 extend this trial across the matrix and takeoff. Sensor bias, degradation and independent flight conditions remain open.

### 21.7 Reproduction and evidence

Use the C3 study bundle and its README in a fresh MATLAB R2025b session with the local AGTF30 and T-MATS 1.3.3 installation. OpenC3 opens the saved model. Identify generates the excitation and matched histories. FitC3 estimates the two regressions. BuildC3 regenerates the diagram and runs the trial. Compare verifies the implementation and writes the paired metrics. PredictorFigures renders the forecasting tests. Full precision logs are retained in MAT files alongside the tabulated CSV exports. All four controller pictures in this section were exported from the generated Simulink model.


## 22. Five controllers under matched conditions

**The result changes with the size of the command.** C3 gave the smallest integrated speed error on the clean 60→64 acceleration. A command to 66 already exposed a persistent shortfall. At takeoff the governor held the engine near the same final fuel demand as it did at 66. These high-power results motivated retaining C2 as a benchmark and investigating C2-RM further.

### 22.1 Protocol and audit

The study preserved the gains, limits and predictor coefficients. Each simulation began at sea-level static standard conditions. At 20 s the lever moved over 0.1 s, except in the fixed-lever controls. Each saved record ends at 49.995 s. All seven protection channels remained enabled. The original 58 distinct four-controller matrix runs reproduced the published speed-error integrals exactly at CSV precision.

There are 98 runs. Eighteen common conditions were simulated with five controllers. Four additional reference-model conditions used C2-RM and C3 only. C1, C2 and C2-IS have no reference time constant, so their corresponding comparisons use Clean and Nominal. Fast and slow references use 0.3425 and 1.37 s, each with its own clean control. The default is 0.685 s. The earlier 44-run appendix records the original three-controller study.

C1 uses a fixed bias and scheduled PI. C2 substitutes equilibrium fuel feedforward. C2-IS suppresses the entire speed error entering integration. C2-RM suppresses the commanded component while admitting the residual. C3 then applies the fixed predictive governor from §21 before the NASA selector.

A pair of steps creates a 15 s rectangular pulse after the actuator delay and before delivered fuel enters the engine. Positive loss subtracts fuel. Negative loss adds it. Nominal removes 0.0774866141471026 lbm/s, ten percent of the PLA 60 trim, even at idle. This is a fixed absolute perturbation. At takeoff onset it represents roughly 37% of idle fuel. Every run was checked against the delivery equation and matching reference history.

### 22.2 Reading the data

IAE integrates absolute corrected fan-speed error from 20 s to the end. Paired integrates the absolute difference between disturbed and matching clean speed errors over the same interval. Both use rpm·s. PulsePeak and RestorePeak are maximum absolute departures during the pulse and after fuel restoration in rpm. RecoveryArea integrates departure after restoration. Recovery measures seconds from removal until departure stays within 1 rpm through the remaining record, with at least one second of confirmation. This tolerance is an analysis choice. A dash indicates an inapplicable metric or a threshold never confirmed. Recovery to a poor clean trajectory can still be fast.

Initial and Final are mean thrust in lbf over 15–20 s and 45 s onward. FinalError is mean signed speed error over the latter window. Capped counts samples of C3 reduction above 1e-8 lbm/s. Limited counts nonzero selector codes. All numerical tables below are rounded from the logs.

### 22.3 Disturbance rejection and recovery

| Case | ID | IAE | Paired | PulsePeak | RestorePeak | RecoveryArea | Recovery |
|---|---|---|---|---|---|---|---|
| Nominal | C1 | 409.246 | 220.488 | 51.274 | 42.45 | 97.629 | 4.945 |
| Nominal | C2 | 229.566 | 199.309 | 49.972 | 42.451 | 97.63 | 4.945 |
| Nominal | C2-IS | 337.188 | 298.316 | 59.754 | 43.519 | 126.485 | 6.115 |
| Nominal | C2-RM | 243.676 | 199.331 | 49.418 | 42.45 | 97.629 | 4.945 |
| Nominal | C3 | 1090.526 | 1021.762 | 74.324 | 65.558 | 49.396 | 4.9 |
| Down | C1 | 205.407 | 207.352 | 47.693 | 49.019 | 104.125 | 6.37 |
| Down | C2 | 300.288 | 216.956 | 49.648 | 49.018 | 104.123 | 6.37 |
| Down | C2-IS | 391.637 | 350.836 | 56.067 | 51 | 142.622 | 5.35 |
| Down | C2-RM | 262.132 | 216.77 | 49.642 | 49.018 | 104.123 | 6.37 |
| Down | C3 | 262.131 | 216.77 | 49.642 | 49.018 | 104.123 | 6.37 |
| HoldLoss | C1 | 220.759 | 220.759 | 50.493 | 49.018 | 104.124 | 6.37 |
| HoldLoss | C2 | 220.759 | 220.759 | 50.493 | 49.018 | 104.124 | 6.37 |
| HoldLoss | C2-IS | 308.158 | 308.158 | 52.605 | 51.001 | 142.627 | 5.35 |
| HoldLoss | C2-RM | 220.759 | 220.759 | 50.493 | 49.018 | 104.124 | 6.37 |
| HoldLoss | C3 | 220.759 | 220.759 | 50.493 | 49.018 | 104.124 | 6.37 |


![Matched speed errors and paired departures](Figures/Five/Chart2.png)

*Figure 22. The upper panels show signed tracking error. The other panels remove the clean maneuver. Vertical dotted marks identify restoration. Coincident traces can obscure one another.*

At fixed PLA, four controllers cluster around 220.76 rpm·s of paired departure. C2-IS returns inside the selected band sooner but accumulates more error. During the simultaneous loss C3 accumulates 1,021.76 rpm·s against 199.31 for C2. C3's post-restoration area is smaller, yet its restoration peak is larger. Ranking only by the time to settle would miss the sustained thrust shortfall.

### 22.4 Six experimental families

1. Delaying the nominal loss by 0.5 or 2 s leaves C2 below 197 rpm·s paired error in both cases. C3 remains above 996.
2. At 5%, 10% and 15% loss C3's paired area climbs from 438.67 through 1,021.76 to 1,643.20 rpm·s.
3. With unexpected excess fuel the temperature forecast errs in the opposite direction. C2-RM records 98.60 and 197.11 rpm·s for 5% and 10% excess.
4. On 64→60 deceleration C1 records the lowest paired area. C3 and C2-RM coincide to displayed precision because the governor does not intervene.
5. At the intermediate 62 command C3 reaches the clean target. At 66 it retains 39.86 rpm of error. The fixed thermal objective is already restrictive before full takeoff.
6. Changing the reference time constant changes clean tracking. Under nominal loss both C3 variants still exceed 1,000 rpm·s of paired departure. Reference tuning alone did not resolve this failure.

## 23. Temperature forecast transfer

The candidate model was identified by randomized held fuel proposals. Its soft target was derived from the clean 60→64 maneuver. The separate sensor model used C1 takeoff histories. The following comparisons freeze both fits. A repeated calibration trajectory tests reproduction. Transfer to other commands and disturbances tests generalization within the same simulator.

Each decision from 20 through 30 s is compared with station temperature ten samples later (150 ms). MAE45 and MAE4 are mean absolute forecast errors in °R. Bias is predicted minus realized T45 averaged over decisions. Under is the largest positive shortfall, floored at zero. Sensor and Persistence are T45 mean absolute errors for the separate sensor regression and holding the sensed value. The governor forecast uses the post-cap candidate. Other controllers use their proposal before selection. Future changes in command, selection, fuel delivery and plant state all enter the realized error. These are operational forecast scores, not isolated regression residuals.

| Case | MAE45 | Bias | Under | Sensor | Persistence | MAE4 |
|---|---|---|---|---|---|---|
| Clean | 1.688 | 0.273 | 57.594 | 3.615 | 8.051 | 2.314 |
| Clean62 | 0.607 | -0.341 | 28.106 | 6.558 | 5.426 | 0.813 |
| Clean66 | 1.914 | 0.683 | 63.905 | 3.453 | 7.658 | 2.663 |
| CleanDown | 4.561 | 4.561 | 0 | 12.653 | 9.748 | 6.485 |
| Hold | 3.595 | 3.595 | 0 | 11.317 | 0 | 5.082 |
| TO | 33.697 | 29.389 | 26.565 | 3.94 | 53.652 | 47.485 |
| FastClean | 1.696 | 0.281 | 57.603 | 3.608 | 8.115 | 2.326 |
| SlowClean | 1.532 | 0.166 | 57.589 | 3.72 | 7.155 | 2.077 |
| Nominal | 57.915 | 57.915 | 0 | 25.642 | 4.117 | 81.134 |
| Delay05 | 56.87 | 55.966 | 57.594 | 26.183 | 3.23 | 79.646 |
| Delay2 | 48.673 | 47.258 | 57.594 | 22.908 | 11.842 | 68.197 |
| Loss05 | 28.676 | 28.523 | 21.359 | 13.863 | 5.989 | 40.009 |
| Loss15 | 89.816 | 89.816 | 0 | 38.034 | 2.273 | 126.066 |
| Excess05 | 28.362 | -28.362 | 93.087 | 7.397 | 9.993 | 39.873 |
| Excess10 | 56.95 | -56.95 | 127.729 | 16.709 | 11.945 | 79.979 |
| Grid62 | 58.093 | 58.093 | 0 | 25.85 | 4.647 | 81.398 |
| Grid66 | 58.002 | 58.002 | 0 | 25.77 | 4 | 81.256 |
| Down | 63.635 | 63.635 | 0 | 31.808 | 14.171 | 89.462 |
| HoldLoss | 62.848 | 62.848 | 0 | 30.426 | 6.234 | 88.292 |
| TOloss | 158.979 | 158.979 | 0 | 34.94 | 51.727 | 222.366 |
| FastRef | 57.915 | 57.915 | 0 | 25.642 | 4.117 | 81.134 |
| SlowRef | 57.915 | 57.915 | 0 | 25.642 | 4.117 | 81.134 |


![Prediction at the target time](Figures/Five/Chart3.png)

*Figure 23. Each forecast is shifted forward to its target time. The horizontal line is the same 1,936.428 °R study target in all panels.*

The clean mean error of 1.69 °R hides a 57.59 °R worst underprediction. Under nominal loss the forecast runs hot by 57.91 °R on average. With 10% excess fuel the mean bias reverses and the largest underprediction reaches 127.73 °R. The candidate model cannot directly observe the injected downstream loss. In the nominal loss case even holding the sensor gives lower average error. A persistence baseline can score well over a long plateau while missing a short thermal peak.

C3 also changes the trajectory on which it is scored. On unrestricted C2-RM takeoff the same candidate forecast has a 151.62 °R MAE compared with 33.70 °R on C3. The separate sensor regression reaches 2.82 °R on C2-RM takeoff, which closely resembles its C1 training run. It cannot directly evaluate an alternative fuel proposal. Neither result supports using a predictor as the sole temperature protection.

## 24. Idle to takeoff and fuel interruption

The controller table and logged full-lever request agree at 31,745 lbf. This model command supplies the common test reference. The 30,000 lbf class label and the 28,622 lbf hot-day case in [NASA's AGTF30 study](https://ntrs.nasa.gov/api/citations/20170010711/downloads/20170010711.pdf) describe different quantities. The test uses 30,157.75 lbf as the 95% threshold. Time starts at lever movement. Prev and Hit bracket first crossing in seconds. Interp and F5 use linear interpolation for crossing time and thrust at five seconds. Peak is maximum thrust after lever movement.

| Case | ID | Initial | Prev | Hit | Interp | F5 | Peak | Final |
|---|---|---|---|---|---|---|---|---|
| TO | C1 | 3358.665 | 4.99 | 5.005 | 4.995 | 30166.772 | 31786.502 | 31754.258 |
| TO | C2 | 3358.665 | 4.855 | 4.87 | 4.869 | 30362.707 | 31786.424 | 31754.254 |
| TO | C2-IS | 3358.662 | — | — | — | 17083.395 | 19786.533 | 19472.382 |
| TO | C2-RM | 3358.665 | 4.855 | 4.87 | 4.869 | 30362.708 | 31786.425 | 31754.258 |
| TO | C3 | 3358.665 | — | — | — | 20793.536 | 20827.228 | 20825.332 |
| TOloss | C1 | 3358.665 | 7.27 | 7.285 | 7.279 | 16454.174 | 32788.754 | 31754.035 |
| TOloss | C2 | 3358.665 | 7.06 | 7.075 | 7.073 | 17929.044 | 32788.473 | 31754.035 |
| TOloss | C2-IS | 3358.662 | — | — | — | 11838.029 | 15478.937 | 15277.318 |
| TOloss | C2-RM | 3358.665 | 7.06 | 7.075 | 7.075 | 17929.048 | 32788.477 | 31754.035 |
| TOloss | C3 | 3358.665 | — | — | — | 16815.134 | 20825.333 | 20825.333 |


![Takeoff and protection response](Figures/Five/Chart1.png)

*Figure 24. Clean trajectories are on the left. Right panels use the same absolute loss as Nominal. The five-second deadline and restoration at 15 s are separate events.*

C1 crossed between 4.990 and 5.005 s. Its 4.994561 s estimate falls within one sample of the deadline. C2 and C2-RM both crossed by the recorded 4.870 s sample. Their common selector entered acceleration control at 0.025 s and temperature control at 2.425 s. C1 reached these stages at 0.265 and 2.560 s. The difference is mainly visible before temperature control takes authority.

C2-IS accumulated negative integral correction during limiting and suppressed its recovery under large speed error. C3 instead cut the request on 1,997 samples in each takeoff. Its final governed request was about 0.926 lbm/s against an upstream proposal near 1.109 lbm/s. The same ceiling appears at PLA 66. The 0.74 floor constrains reductions and never forces a lower request upward. A fixed local temperature target remains restrictive even if forecast accuracy improves.

After fuel loss C3 returns within 1 rpm of its own clean trajectory in 2.74 s after restoration. That trajectory still misses the thrust objective by a wide margin. C2 and C2-RM reach the benchmark while the disturbance is still present. None reaches it within five seconds.

### 24.1 Protection evidence

Peak T4 and T45 are station temperatures in °R. Tmargin is the minimum signed T45 controller margin in °R. The shaft columns are peak mechanical rpm and FSM, LSM and HSM are minimum fan, LPC and HPC surge margins in percent. All extrema use the interval from lever movement to the last sample.

| Case | ID | maxT4 | maxT45 | minTmargin | maxFan | maxLP | maxHP |
|---|---|---|---|---|---|---|---|
| TO | C1 | 3170.49 | 2242.029 | -0.644 | 2004.143 | 6212.842 | 21411.915 |
| TO | C2 | 3170.49 | 2242.029 | -0.644 | 2004.141 | 6212.838 | 21411.913 |
| TO | C2-IS | 2729.448 | 1905.83 | 336.482 | 1610.574 | 4992.78 | 20088.366 |
| TO | C2-RM | 3170.49 | 2242.029 | -0.644 | 2004.141 | 6212.837 | 21411.913 |
| TO | C3 | 2809.991 | 1962.993 | 302.96 | 1652.106 | 5121.527 | 20218.217 |
| TOloss | C1 | 3242.959 | 2293.719 | -24.95 | 2033.496 | 6303.839 | 21516.588 |
| TOloss | C2 | 3242.948 | 2293.71 | -24.941 | 2033.488 | 6303.814 | 21516.559 |
| TOloss | C2-IS | 2563.554 | 1780.91 | 471.904 | 1437.198 | 4455.313 | 19489.02 |
| TOloss | C2-RM | 3242.948 | 2293.71 | -24.941 | 2033.488 | 6303.814 | 21516.559 |
| TOloss | C3 | 2799.727 | 1958.816 | 304.993 | 1652.041 | 5121.328 | 20217.985 |

| Case | ID | minFSM | minLSM | minHSM | minp | maxp | Limited | Capped |
|---|---|---|---|---|---|---|---|---|
| TO | C1 | 1.57 | 11.524 | 18.017 | 123.94 | 554.061 | 1983 | 0 |
| TO | C2 | 1.57 | 11.518 | 17.987 | 123.94 | 554.061 | 1999 | 0 |
| TO | C2-IS | 1.57 | 11.518 | 17.987 | 123.94 | 366.553 | 115 | 0 |
| TO | C2-RM | 1.57 | 11.518 | 17.987 | 123.94 | 554.061 | 1999 | 0 |
| TO | C3 | 1.57 | 11.518 | 17.987 | 123.94 | 382.546 | 151 | 1997 |
| TOloss | C1 | 0.449 | 11.403 | 19.83 | 112.032 | 570.421 | 1944 | 0 |
| TOloss | C2 | 1.02 | 11.465 | 19.83 | 115.019 | 570.416 | 1962 | 0 |
| TOloss | C2-IS | 1.02 | 11.199 | 24.317 | 115.019 | 300.185 | 143 | 0 |
| TOloss | C2-RM | 1.02 | 11.465 | 19.83 | 115.019 | 570.416 | 1955 | 0 |
| TOloss | C3 | 1.02 | 11.465 | 24.317 | 115.019 | 382.516 | 300 | 1997 |


The p columns are sensed Ps3 in psia. Under loss C1 reaches only 0.449% minimum fan margin. C2 and C2-RM reach about 1.02%. Negative controller temperature margins near −24.94 °R deserve investigation. The signed signal and physical station peaks describe different quantities. Neither proves a certified limit violation. Lower temperatures on a run that fails to develop thrust cannot be credited as equivalent-duty protection.

## 25. FAA evidence and engineering decision

- [14 CFR §33.73(b)](https://www.law.cornell.edu/cfr/text/14/33.73) concerns static stabilized response to 95% rated thrust within five seconds. C2 and C2-RM clearly meet the numerical proxy. C1 remains unresolved at this timestep. C2-IS and C3 miss. Initial thrust is about 10.58% of the model reference. The applicable minimum flight idle setting, approved rating and necessary bleed and accessory configuration remain unverified. The disturbed run is an additional research stress test.
- [§33.73(a)](https://www.law.cornell.edu/cfr/text/14/33.73) separately requires rapid lever movement with maximum permitted bleed and power extraction and freedom from detrimental effects. The 0.1 s lever movement alone cannot establish this.
- [§33.65](https://www.law.cornell.edu/cfr/text/14/33.65) addresses surge and stall characteristics. Positive simulated map margins do not establish operability across the envelope.
- [§33.28](https://www.law.cornell.edu/cfr/text/14/33.28) covers engine controls, failure behavior and safety assessment. The single downstream disturbance leaves fault coverage, environmental qualification and system safety open. Ratings and limits under [§33.7](https://www.law.cornell.edu/cfr/text/14/33.7) and endurance under [§33.87](https://www.law.cornell.edu/cfr/text/14/33.87) also require independent evidence.
**Decision after the thermal comparison.** We retained C2 as a benchmark and selected C2-RM for further controller development. The comparison supported C3 only on the local maneuver. Testing the predictor separately from the fixed target and comparing it with an equally slow nonpredictive fuel ramp remain useful follow-ups. No controller has demonstrated FAA acceptance.
**Decision.** Retain C2 as the simpler benchmark and C2-RM as the candidate for further research. Keep the current C3 local to its demonstrated maneuver. Test prediction separately from the fixed temperature target, including held-out delivered-fuel disturbances. Compare any replacement with an equally slow nonpredictive fuel ramp. No controller has demonstrated FAA acceptance.

## 26. Complete numerical record

Grid62 and Grid66 use the nominal loss at the named PLA. Delay05 and Delay2 shift onset. Excess and Loss suffixes give percentages of PLA 60 trim. Down denotes deceleration. Hold is fixed PLA 60. TO is PLA 40→80. FastRef and SlowRef include nominal loss. Every clean control appears separately.

| Case | ID | From | To | IAE | Paired | PulsePeak | RestorePeak | Recovery | FinalError |
|---|---|---|---|---|---|---|---|---|---|
| Clean | C1 | 60 | 64 | 190.939 | 0 | 0 | 0 | — | -0 |
| Clean | C2 | 60 | 64 | 119.773 | 0 | 0 | 0 | — | 0 |
| Clean | C2-IS | 60 | 64 | 96.453 | 0 | 0 | 0 | — | 0 |
| Clean | C2-RM | 60 | 64 | 97.307 | 0 | 0 | 0 | — | -0 |
| Clean | C3 | 60 | 64 | 95.69 | 0 | 0 | 0 | — | 0 |
| Clean62 | C1 | 60 | 62 | 97.399 | 0 | 0 | 0 | — | 0 |
| Clean62 | C2 | 60 | 62 | 62.834 | 0 | 0 | 0 | — | 0 |
| Clean62 | C2-IS | 60 | 62 | 56.642 | 0 | 0 | 0 | — | 0 |
| Clean62 | C2-RM | 60 | 62 | 57.252 | 0 | 0 | 0 | — | 0 |
| Clean62 | C3 | 60 | 62 | 57.252 | 0 | 0 | 0 | — | 0 |
| Clean66 | C1 | 60 | 66 | 273.386 | 0 | 0 | 0 | — | 0 |
| Clean66 | C2 | 60 | 66 | 165.404 | 0 | 0 | 0 | — | 0 |
| Clean66 | C2-IS | 60 | 66 | 123.394 | 0 | 0 | 0 | — | 0 |
| Clean66 | C2-RM | 60 | 66 | 121.202 | 0 | 0 | 0 | — | 0 |
| Clean66 | C3 | 60 | 66 | 1296.505 | 0 | 0 | 0 | — | 39.859 |
| CleanDown | C1 | 64 | 60 | 189.252 | 0 | 0 | 0 | — | -0 |
| CleanDown | C2 | 64 | 60 | 132.086 | 0 | 0 | 0 | — | 0 |
| CleanDown | C2-IS | 64 | 60 | 102.807 | 0 | 0 | 0 | — | 0 |
| CleanDown | C2-RM | 64 | 60 | 103.849 | 0 | 0 | 0 | — | 0 |
| CleanDown | C3 | 64 | 60 | 103.849 | 0 | 0 | 0 | — | 0 |
| Hold | C1 | 60 | 60 | 0 | 0 | 0 | 0 | — | -0 |
| Hold | C2 | 60 | 60 | 0 | 0 | 0 | 0 | — | -0 |
| Hold | C2-IS | 60 | 60 | 0 | 0 | 0 | 0 | — | -0 |
| Hold | C2-RM | 60 | 60 | 0 | 0 | 0 | 0 | — | -0 |
| Hold | C3 | 60 | 60 | 0 | 0 | 0 | 0 | — | -0 |
| TO | C1 | 40 | 80 | 3206.957 | 0 | 0 | 0 | — | 14.593 |
| TO | C2 | 40 | 80 | 3063.409 | 0 | 0 | 0 | — | 14.593 |
| TO | C2-IS | 40 | 80 | 15085.658 | 0 | 0 | 0 | — | 419.837 |
| TO | C2-RM | 40 | 80 | 3063.407 | 0 | 0 | 0 | — | 14.593 |
| TO | C3 | 40 | 80 | 12292.152 | 0 | 0 | 0 | — | 365.759 |
| FastClean | C2-RM | 60 | 64 | 110.241 | 0 | 0 | 0 | — | 0 |
| FastClean | C3 | 60 | 64 | 97.058 | 0 | 0 | 0 | — | 0 |
| SlowClean | C2-RM | 60 | 64 | 72.946 | 0 | 0 | 0 | — | 0 |
| SlowClean | C3 | 60 | 64 | 88.45 | 0 | 0 | 0 | — | 0 |
| Nominal | C1 | 60 | 64 | 409.246 | 220.488 | 51.274 | 42.45 | 4.945 | -0.002 |
| Nominal | C2 | 60 | 64 | 229.566 | 199.309 | 49.972 | 42.451 | 4.945 | -0.002 |
| Nominal | C2-IS | 60 | 64 | 337.188 | 298.316 | 59.754 | 43.519 | 6.115 | 0.003 |
| Nominal | C2-RM | 60 | 64 | 243.676 | 199.331 | 49.418 | 42.45 | 4.945 | -0.002 |
| Nominal | C3 | 60 | 64 | 1090.526 | 1021.762 | 74.324 | 65.558 | 4.9 | -0 |
| Delay05 | C1 | 60 | 64 | 405.664 | 218.505 | 54.005 | 42.45 | 4.94 | -0.001 |
| Delay05 | C2 | 60 | 64 | 201.884 | 195.472 | 46.43 | 42.45 | 4.94 | -0.001 |
| Delay05 | C2-IS | 60 | 64 | 299.809 | 260.932 | 52.964 | 43.519 | 6.11 | 0.009 |
| Delay05 | C2-RM | 60 | 64 | 232.832 | 196.571 | 47.536 | 42.45 | 4.94 | -0.001 |
| Delay05 | C3 | 60 | 64 | 1081.58 | 1012.818 | 72.029 | 65.559 | 4.895 | 0 |
| Delay2 | C1 | 60 | 64 | 379.211 | 197.313 | 47.866 | 42.451 | 4.94 | 0.017 |
| Delay2 | C2 | 60 | 64 | 242.86 | 196.754 | 45.388 | 42.451 | 4.94 | 0.017 |
| Delay2 | C2-IS | 60 | 64 | 294.842 | 243.327 | 47.25 | 43.519 | 6.11 | 0.052 |
| Delay2 | C2-RM | 60 | 64 | 248.056 | 196.969 | 46.509 | 42.451 | 4.94 | 0.017 |
| Delay2 | C3 | 60 | 64 | 1065.387 | 996.426 | 65.895 | 65.561 | 4.88 | 0.011 |
| Loss05 | C1 | 60 | 64 | 300.888 | 111.345 | 26.449 | 21.849 | 4.345 | -0.001 |
| Loss05 | C2 | 60 | 64 | 163.35 | 99.484 | 24.818 | 21.849 | 4.345 | -0.001 |
| Loss05 | C2-IS | 60 | 64 | 167.979 | 124.804 | 29.001 | 22.009 | 4.66 | -0.001 |
| Loss05 | C2-RM | 60 | 64 | 156.977 | 99.182 | 24.481 | 21.849 | 4.345 | -0.001 |
| Loss05 | C3 | 60 | 64 | 507.438 | 438.674 | 35.749 | 26.554 | 4.33 | -0 |
| Loss15 | C1 | 60 | 64 | 517.293 | 329.085 | 76.448 | 62.831 | 5.305 | -0.001 |
| Loss15 | C2 | 60 | 64 | 317.987 | 301.41 | 75.532 | 62.831 | 5.305 | -0.002 |
| Loss15 | C2-IS | 60 | 64 | 608.796 | 569.459 | 91.943 | 65.874 | 7.69 | 0.036 |
| Loss15 | C2-RM | 60 | 64 | 343.245 | 302.247 | 74.925 | 62.831 | 5.305 | -0.002 |
| Loss15 | C3 | 60 | 64 | 1711.965 | 1643.202 | 114.993 | 107.172 | 5.23 | 0 |
| Excess05 | C1 | 60 | 64 | 185.916 | 106.944 | 27.141 | 23.429 | 4.015 | 0.001 |
| Excess05 | C2 | 60 | 64 | 190.558 | 99.331 | 24.205 | 23.429 | 4.015 | 0.001 |
| Excess05 | C2-IS | 60 | 64 | 182.147 | 123.911 | 27.004 | 23.651 | 4.375 | 0.001 |
| Excess05 | C2-RM | 60 | 64 | 161.077 | 98.603 | 24.05 | 23.429 | 4.015 | 0.001 |
| Excess05 | C3 | 60 | 64 | 155.199 | 115.302 | 30.112 | 23.428 | 4.015 | 0.001 |
| Excess10 | C1 | 60 | 64 | 195.551 | 207.59 | 51.673 | 47.243 | 4.18 | 0.003 |
| Excess10 | C2 | 60 | 64 | 270.387 | 198.166 | 46.754 | 47.243 | 4.18 | 0.003 |
| Excess10 | C2-IS | 60 | 64 | 331.697 | 295.554 | 51.281 | 48.969 | 5.635 | 0.001 |
| Excess10 | C2-RM | 60 | 64 | 238.162 | 197.113 | 46.872 | 47.243 | 4.18 | 0.003 |
| Excess10 | C3 | 60 | 64 | 230.207 | 217.305 | 54.616 | 47.242 | 4.18 | 0.003 |
| Grid62 | C1 | 60 | 62 | 318.578 | 223.954 | 50.494 | 47.852 | 6.085 | -0.006 |
| Grid62 | C2 | 60 | 62 | 215.453 | 213.234 | 50.721 | 47.852 | 6.085 | -0.006 |
| Grid62 | C2-IS | 60 | 62 | 314.006 | 307.083 | 58.759 | 49.569 | 5.455 | -0.01 |
| Grid62 | C2-RM | 60 | 62 | 222.425 | 213.375 | 50.57 | 47.852 | 6.085 | -0.006 |
| Grid62 | C3 | 60 | 62 | 315.581 | 308.519 | 50.57 | 42.774 | 6.025 | -0.006 |
| Grid66 | C1 | 60 | 66 | 490.335 | 216.951 | 52.431 | 40.617 | 5.635 | 0 |
| Grid66 | C2 | 60 | 66 | 251.479 | 196.334 | 47.419 | 40.617 | 5.635 | 0 |
| Grid66 | C2-IS | 60 | 66 | 347.867 | 283.979 | 54.553 | 41.556 | 6.73 | -0.002 |
| Grid66 | C2-RM | 60 | 66 | 258.505 | 194.333 | 47.607 | 40.617 | 5.635 | 0 |
| Grid66 | C3 | 60 | 66 | 2422.665 | 1126.16 | 74.852 | 74.801 | 2.74 | 39.859 |
| Down | C1 | 64 | 60 | 205.407 | 207.352 | 47.693 | 49.019 | 6.37 | -0.008 |
| Down | C2 | 64 | 60 | 300.288 | 216.956 | 49.648 | 49.018 | 6.37 | -0.008 |
| Down | C2-IS | 64 | 60 | 391.637 | 350.836 | 56.067 | 51 | 5.35 | -0.003 |
| Down | C2-RM | 64 | 60 | 262.132 | 216.77 | 49.642 | 49.018 | 6.37 | -0.008 |
| Down | C3 | 64 | 60 | 262.131 | 216.77 | 49.642 | 49.018 | 6.37 | -0.008 |
| HoldLoss | C1 | 60 | 60 | 220.759 | 220.759 | 50.493 | 49.018 | 6.37 | -0.008 |
| HoldLoss | C2 | 60 | 60 | 220.759 | 220.759 | 50.493 | 49.018 | 6.37 | -0.008 |
| HoldLoss | C2-IS | 60 | 60 | 308.158 | 308.158 | 52.605 | 51.001 | 5.35 | -0.003 |
| HoldLoss | C2-RM | 60 | 60 | 220.759 | 220.759 | 50.493 | 49.018 | 6.37 | -0.008 |
| HoldLoss | C3 | 60 | 60 | 220.759 | 220.759 | 50.493 | 49.018 | 6.37 | -0.008 |
| TOloss | C1 | 40 | 80 | 5247.987 | 2144.717 | 517.078 | 30.281 | 5.08 | 14.599 |
| TOloss | C2 | 40 | 80 | 5012.667 | 2052.858 | 510.485 | 30.272 | 5.08 | 14.599 |
| TOloss | C2-IS | 40 | 80 | 20994.25 | 5908.593 | 280.225 | 240.707 | — | 588.852 |
| TOloss | C2-RM | 40 | 80 | 5012.978 | 2053.16 | 510.485 | 30.272 | 5.08 | 14.599 |
| TOloss | C3 | 40 | 80 | 14240.906 | 1948.754 | 321.833 | 74.8 | 2.74 | 365.759 |
| FastRef | C2-RM | 60 | 64 | 236.166 | 199.167 | 49.738 | 42.451 | 4.945 | -0.002 |
| FastRef | C3 | 60 | 64 | 1090.524 | 1023.105 | 74.535 | 65.559 | 4.9 | -0 |
| SlowRef | C2-RM | 60 | 64 | 267.941 | 199.58 | 49.198 | 42.451 | 4.945 | -0.002 |
| SlowRef | C3 | 60 | 64 | 1090.526 | 1002.136 | 68.395 | 65.559 | 4.885 | -0 |


The accompanying Study.mat contains aligned histories. M.csv gives performance and post-command extrema, including T5, shaft acceleration, selected fuel-to-pressure ratio, fuel delivery, VBV and VAFN. L.csv records selector intervals in absolute seconds. Transfer.csv scores both regressions across every controller. Response.csv reports directional overshoot and 10–90% time using C1 final thrust for each common case, C2-RM for reference-only cases and the fixed takeoff reference for TO. A missed target can have zero overshoot. P.csv retains the signed maximum residual before flooring for C3. Scripts reproduce the experiment in the local project.

## 27. Why the temperature controller takes over early

We began with a question about authority. If the temperature loop controls most of a takeoff, can prediction improve thrust response? The selector history and the station temperature answer different questions. Selection identifies which controller sets the fuel demand. A temperature crossing identifies when the gas or its sensor reaches a reference. We measured them separately.

### 27.1 Equilibrium and transient heating

The NASA steady-state solver converged at 21 lever settings from 40° through 80° in 2° increments at sea-level static standard conditions. Low-power initialization produced core-nozzle backflow warnings, so we retain those points with a caution. We interpolated T4 and T45 at achieved corrected fan speed within the solved interval of 876.683 to 2002.921 rpm. Outside it the equilibrium line ends. An unplotted value indicates missing coverage.

![Station temperatures and steady-state curves](Figures/Trajectory/Thermal1.png)

*Figure 27.1. The equilibrium curves rise smoothly. During acceleration the gas heats before the fan reaches its final speed.*

At PLA 60, 64 and 80 the equilibrium T45 values were 1840.99, 1927.75 and 2240.73 °R. In the first 15 s the largest positive departure from equilibrium was 105.89 °R on clean 60→64 and 375.27 °R on clean takeoff. The corresponding disturbed values were 65.16 and 246.95 °R. These departures describe the normal dynamics as well as the disturbance. Treating the equilibrium curve as a ceiling would constrain even the reference acceleration.

### 27.2 Selected fuel and measured temperature

The model uses a scheduled T45 reference of 2241 °R under this condition. The separate maximum parameter is 2414 °R. The recorded controller error matches 255/256 times the difference between the reference and sensor within 0.001 in these traces. Sections 24 and 26 therefore report a scaled control signal. A station excursion must be calculated directly from the station temperature.

![Thrust and selector timing on takeoff](Figures/Trajectory/Thermal2.png)

*Figure 27.2. The horizontal line in the temperature panels is the scheduled reference. Green vertical markers show first T45 selection. The disturbance ends at 15 s.*

| Clean C2-RM event | Elapsed seconds |
|---|---:|
| Acceleration limiter selected | 0.025 |
| Temperature controller selected | 2.425 |
| First logged sample at or above 95% thrust | 4.870 |
| First station T45 sample at or above 2241 °R | 7.030 |
| Maximum station T45 | 8.185 |
| First sensor sample at or above 2241 °R | 8.395 |

At handover the station was at 2004.11 °R, the sensor at 1872.93 °R and thrust at 16,205.36 lbf. The temperature proposal was already restrictive 4.605 s before the station first reached the reference. In the first 15 s it governed 839 of 1,000 samples. The clean peak was only 1.029 °R above the reference. Limiter occupancy alone is a poor objective for optimization.

With fuel loss the first temperature selection occurred at 4.855 s. Speed control regained authority briefly at 5.590 and 7.210 s. Temperature control remained selected from 7.615 s onward. Just after delivery recovered, station T45 reached 2293.710 °R at 15.010 s while the sensor indicated 2241.093 °R. The sensor peaked at 2266.039 °R at 15.985 s. The 0.975 s peak separation describes this event only.

![Moderate commands with and without fuel loss](Figures/Trajectory/Thermal3.png)

*Figure 27.3. Speed control retained authority throughout the post-command interval at PLA 60→64. The temperature peak after restoration reached 2003.24 °R.*

The local C3 experiment reduced heating where the NASA temperature channel never took over. It tested a different objective from acceleration at the scheduled boundary.

### 27.3 Forecast performance on the same C2-RM histories

We evaluated the frozen models offline. Residual here is station minus prediction. This sign is opposite to the bias convention in §23. Forecasts made from zero through ten seconds were scored at their target times 150 ms later. Each column below is mean absolute T45 error in °R.

| Maneuver | Held proposal | Sensor regression | Sensor held constant |
|---|---:|---:|---:|
| PLA 60→64 | 1.94 | 3.58 | 9.27 |
| PLA 60→64 with loss | 57.99 | 21.45 | 8.75 |
| Takeoff | 151.62 | 2.82 | 79.59 |
| Takeoff with loss | 279.17 | 31.15 | 82.78 |

![Aligned forecast residuals and restored fuel](Figures/Trajectory/Thermal4.png)

*Figure 27.4. Top panels use time from lever movement. Lower panels use time relative to fuel restoration. Positive residuals mean the forecast was too low.*

The proposal model assumes the proposed fuel persists. Selection and delivery can both break that assumption. The sensor regression was calibrated on a similar C1 takeoff. Its low clean mean masks a maximum underprediction of 140.76 °R. At the disturbed takeoff peak it underpredicted by 35.40 °R. No causal forecast can infer the exact time of an unannounced restoration from identical prior histories alone. These four histories were reused from §22 and add no independent runs to its count.

## 28. From the C3 thermal study to C4 optimization

We paused development of the C3 thermal governor. Its local benefit was real, but its fixed target prevented the simulation from reaching the takeoff thrust benchmark and its proposal model transferred poorly. The trajectory study used C2-RM. It cannot establish superiority or equivalence against C0 across the matrix. C1 reproduces C0 on the verified baseline trajectory. That check does not extend to every disturbance.

The early proposal to vary the thermal target was set aside. We used the C4 identifier for the constrained optimization study in Sections 29–36. The search compared C0 and C2-RM, then expanded the C2-RM design space to produce G36. Section 39 isolates the contributions of fuel feedforward and weighted integration. Online adaptation remains a separate proposal under C5.

The four-controller results and the full thermal histories accompany the manuscript. The 44, 58 and 98 run counts describe overlapping campaigns and must not be added together.


## 29. C4.2 research question and study design

Can an optimized reference-model PI controller achieve faster thrust response, lower tracking error and reduced thrust overshoot while preserving engine operating margins and minimizing avoidable reliance on protection controllers?

C3 showed how a local temperature benefit could coexist with a loss of high-power thrust. We therefore returned to the fuel request upstream of the existing selector. C4 denotes the optimization study. C4.2 denotes the expanded search that produced G36. The thermal experiments remain a separate branch. The proposed particle-swarm campaign was stopped and contributes no observations to the results below.

**Experimental unit.** One observation in the optimizer is a controller configuration run across eight training maneuvers. A trajectory contains many correlated samples and counts as one run. Every controller saw the same PLA commands, reference thrust endpoints and signed fuel disturbances within a maneuver. Tests used MATLAB R2025b, T-MATS 1.3.3 and the AGTF30 simulation at sea-level static conditions with zero temperature deviation. The nominal fixed step was 15 ms. The PLA transition started at 20 s and lasted 0.1 s. The last sample occurred at 49.995 s.

| Set | Clean acceleration | Clean deceleration | Fuel disturbance |
|---|---|---|---|
| TR01–08 | 48→52, 60→64, 68→74, 52→64 | 64→60, 72→60 | TR07 holds 60, TR08 commands 60→64. Both lose 10% |
| VA01–10 | 50→56, 58→66, 66→74 | 70→62, 64→52 | VA06–09 command 60→64 with +5%, +15%, −10%, +10% loss. VA10 commands 64→60 with +10% loss |

A positive loss subtracts fuel. Its amplitude equals the stated fraction of the initial PLA 60 fuel flow. The signed pulse lasts 15 s from command onset except in VA09, where it starts 2 s later. These are fixed fuel offsets throughout the pulse. The percentage does not continuously rescale with the changing demand. The two reference controllers were characterized across both sets before optimization. Candidate selection used training scores only, so validation tests transfer to other commands under familiar environmental conditions. The reference cases were already known.

### Why retain three objectives?

We integrate absolute corrected fan-speed error from command onset to the last sample using trapezoidal quadrature. For thrust, define normalized progress as (F − F_initial)/(F_target − F_initial), with common clean endpoints. A deceleration therefore has positive progress. Response time is the interval between first sampled crossings of 10% and 90%. Overshoot is 100 times the positive part of peak progress minus one, expressed as a percentage of the commanded change. This measures undershoot below the target during deceleration.

| Objective | Aggregation | Question |
|---|---|---|
| J1 | Mean of casewise IAE / C0 IAE over every case | How much speed error accumulates? |
| J2 | Mean directional thrust overshoot in clean maneuvers | How far does thrust pass the target? |
| J3 | Mean of casewise response time / C0 time in clean maneuvers | How rapidly does thrust traverse the command? |

Each case carries equal weight. A constant-command disturbance has no command rise time. Recovery requires both outputs to stay inside 2% step bands through the end of the run, measured from pulse removal for disturbed tests. TR07 borrows the TR02 step amplitudes. A short first crossing can coexist with poor recovery.

Across the six clean C0 training commands, raw IAE and response time had Pearson r = 0.0246 and Spearman ρ = −0.116. Removing one case moved r from −0.106 to 0.665 across the six omissions. Within TR01, varying C0 gains yielded r = 0.995 but seven discordant pairs. Changing maneuver and changing gains are distinct experiments. The small sample and rank reversals make either metric an unreliable substitute for the other.

![Baseline correlation study](../matlab/Qualification/Correlation.png)

*Figure 29. Baseline qualification. The small number of clean maneuvers limits inference from correlations.* [Reference scores](../matlab/Qualification/Scores.csv) · [Correlations](../matlab/Qualification/Correlations.csv)

## 30. Gain sensitivity and protection authority

We crossed proportional and integral schedule multipliers of 0.8, 1.0 and 1.2 independently for C0 and C2-RM. The 18 observations supplied 144 training histories. In C0, reducing only integral gain to 0.8 cut mean overshoot from 3.298% to 0.235% while the time ratio rose to 1.771. Raising both multipliers to 1.2 produced a time ratio of 0.695 and overshoot of 10.592%. Neither endpoint answered the research question.

![Gain sensitivity](../matlab/Qualification/Sensitivity/Sensitivity.png)

*Figure 30. Paired gain perturbations. A gain pair that reduces the peak can extend the transient.* [Grid](../matlab/Qualification/Sensitivity/Grid.csv) · [Casewise sensitivity](../matlab/Qualification/Sensitivity/Correlation.csv)

### Acceptance protocol

We kept the existing protection logic enabled. The automatic fuel request is upstream of the selector. The selected demand is downstream, and delivered fuel can differ again after the actuator and disturbance. A nonzero regulator code signals selector intervention. A gap between request and selected demand quantifies how strongly the selector intervenes.

1. **Integrity and operating limits.** Check finite histories, the expected time grid, command and pulse, and regulator codes. Require full-history T45 ≤ 2414 °R, fan speed ≤ 2300 rpm, HP speed ≤ 22500 rpm, sensed Ps3 within 120–790 psia and positive fan, LPC and HPC margins. Record T4 and LP speed separately.
2. **Function.** Require a positive finite response interval for steps and both outputs inside their 2% bands throughout the final five seconds with zero limiter samples there.
3. **Strict preservation.** For each maneuver and component, subtract the smaller C0 or C2-RM full-history minimum from the candidate minimum. Require every reserve ≥ −10⁻⁹ percentage points. This is a paired project criterion. It can reject a run with substantial absolute surge margin.
4. **Intervention review.** Compare duration, integrated absolute fuel gap, peak gap and regulator transitions separately with the larger paired reference value. Flag positive excess above 10⁻¹⁰. A feasible comparator is a witness of potentially avoidable intervention if it is no worse on every applicable performance and protection metric and strictly improves at least one protection measure. The comparison uses IAE alone for TR07. Absence of a witness depends on the observed candidate pool and cannot establish physical necessity.

Class A clears these checks. Class B exceeds a protection budget. Class C has a witness. Class D fails a hard gate. Invalid histories are excluded. A finalist must also beat C0 strictly on all three aggregate objectives. Under this definition the two original schedules were the only class A designs in the sensitivity grid.

![Selector interventions](../matlab/Qualification/Sensitivity/Protection/Episodes.png)

*Figure 31. Protection episodes in the initial study.* [144 histories assessed](../matlab/Qualification/Sensitivity/Protection/Assessment.csv) · [Episode data](../matlab/Qualification/Sensitivity/Protection/Events.csv)

## 31. Constrained multi-objective Bayesian optimization

We fit separate searches for C0 and C2-RM, reusing nine initial observations each. The gain bounds were 0.2–4 times the original schedules. Each architecture received 12 additional evaluations, bringing the cumulative archive to 42 designs and 336 training histories. Reused observations count once.

A Pareto comparison retains a feasible design when no other feasible design improves one objective without worsening another. To explore different compromises, the search rotated six weight vectors. For each objective it subtracted the observed minimum and divided by its range with minimum divisors of 0.02, 0.1 and 0.02. The scalar loss was the largest weighted deviation plus 0.05 times their sum. Matérn 5/2 Gaussian processes modeled this loss and transformed constraint slack. Acquisition multiplied estimated feasibility by expected improvement plus 0.005 times predictive standard deviation. The search alternated global sampling with local neighborhoods around feasible points.

![Independent Bayesian search](../matlab/Qualification/Sensitivity/BO/Pareto.png)

*Figure 32. Gain-only search. Each architecture retained only its seed under strict qualification. Each feasible front is therefore a singleton.* [Acquisition code](../matlab/Qualification/Sensitivity/BO/choose.m) · [Evaluations](../matlab/Qualification/Sensitivity/BO/Results.csv)

The C2-RM seed improved J1 to 0.6324 and J3 to 0.5562 but increased J2 to 10.298%, compared with 3.298% for C0. The strict test rejected all 40 non-seed settings. This finite search cannot rule out other feasible gains. It motivated examining where the constraints bound and changing the shape of the fuel command.

## 32. LPC margin and numerical resolution

TR05 and TR06 decelerate toward PLA 60. TR07 holds that command through fuel loss. These trajectories approach similar final speeds along different paths. In TR06 the C0 LP shaft dropped from 5696.87 rpm before command to 4722.87 rpm at minimum margin and settled at 4738.66 rpm. The recorded bleed valve position was zero at those three instants. In TR07 the C2-RM shaft fell to 4627.32 rpm at the margin minimum. The small transient reserve differences depend on the path through the compressor map. These observations alone cannot isolate a single causal actuator.

![LPC trajectory study](../matlab/Qualification/Sensitivity/LPC42/LPC.png)

*Figure 33. Critical LPC trajectories.* [Map samples](../matlab/Qualification/Sensitivity/LPC42/Map.csv) · [Resolution study](../matlab/Qualification/Sensitivity/LPC42/Resolution.csv)

We replayed the reference cases at 15, 7.5 and 3.75 ms. In TR07 the C2-RM minimum moved from 12.294382% to 12.299351% and 12.301781%. The 0.007400 percentage-point shift motivated a 0.01 pp review band for these cases. This band describes sensitivity to the numerical setup. It does not establish a safe engineering allowance. The exploratory 10% LPC screen was also kept separate from strict paired preservation.

The decisive comparison repeats both sides at the same resolution. G36 tied the TR07 reference to numerical precision on both the coarse and fine grids. G24 lost 0.00335344 pp at 15 ms and 0.00365879 pp at 3.75 ms. Refinement preserved the sign and increased the deficit. We retained the strict gate for qualification and did not transfer the review band to validation.

![Step refinement](../matlab/Qualification/Sensitivity/LPC42/Steps.png)

*Figure 34. Resolution sensitivity of the three diagnostic maneuvers.* [Paired fine-grid checks](../matlab/Qualification/Sensitivity/LPC42/Fine.csv)

## 33. C4.2 expands the search to command shaping

A lookup table estimates equilibrium fuel for the requested corrected fan speed. During a step, the proportional branch also responds immediately to speed error. How much of the predicted equilibrium change should enter immediately? We introduced a blending factor β and computed the lookup-table output as

**Wf_base = Wf_IC + β × (Wf_table − Wf_IC)**

**Wf_request = Wf_base + P + I**

The existing selector acts on the request. A zero blend restores the initial bias and a unit blend uses the full equilibrium table. This interpolation changes the command before the engine responds. The reference model still separates expected lag from residual tracking error. The integral state supplies the remaining equilibrium correction.

| Design variable | Proposal interval | Frozen G36 |
|---|---:|---:|
| Kp schedule multiplier | 0.75–1.35 | 1 |
| Ki schedule multiplier | 0.75–1.20 | 1 |
| Reference time constant, s | 0.25–1.15 | 0.685 |
| Feedforward fraction | 0.10–1.00 | 0.575 |
| Residual weight | 0.65–1.30 | 1 |

The expanded search reused 21 RM observations. G22–G25 were deliberate seeds. For G26–G33, each iteration sampled 12,000 normalized proposals, including restricted subspaces that held the original gains fixed. The algorithm removed near duplicates and scaled objectives by the C0 training values. A Matérn 5/2 surrogate with normalized length 0.62 modeled augmented maximum loss, LPC headroom above 10% and transformed preservation slack. The acquisition multiplied expected improvement plus 0.01 standard deviations by estimated screening probability and a preservation weight ranging from 0.35 to 1. This allowed exploration near a binding floor. Final decisions used simulated results and the original strict rules.

G34–G39 were six targeted follow-ups. G36 came from this deliberate sweep, so the evidence supports a hybrid search rather than a claim that a Bayesian algorithm independently discovered a global optimum. The cumulative training archive covers 60 configurations and 480 histories including the earlier C0 trials.

![Feedforward sweep](../matlab/Qualification/Sensitivity/LPC42/Blend.png)

*Figure 35. Isolated variation of the feedforward fraction with original gains, reference-model time constant and residual weight.* [Proposal algorithm](../matlab/Qualification/Sensitivity/LPC42/Driver42.m) · [Focused sweep](../matlab/Qualification/Sensitivity/LPC42/FocusDriver.m)

At β = 0.525 and 0.550, G35 and G22 passed the hard training gates but had protection witnesses. At 0.600, G37 reduced J1 to 0.7272 but failed strict preservation. At 0.575, G36 retained class A and improved all three objectives. It was the sole strict training finalist. The change relative to C2-RM lies in the fuel blend. NASA’s gain schedules remain at their original scale.

![Training response comparison](../matlab/Qualification/Sensitivity/LPC42/G36.png)

*Figure 36. G36 training behavior.* [All training classifications](../matlab/Qualification/Sensitivity/LPC42/Comparison.csv) · [Per-case evidence](../matlab/Qualification/Sensitivity/LPC42/Assessment.csv)

## 34. Frozen validation

Before validation, we recorded SHA-256 checksums for the full G36 model, candidate parameter files and training tables. The standalone model reproduced training TR02 with zero recorded maximum difference in thrust, LPC margin and demanded fuel. We then ran seven controllers across ten maneuvers without changing gains. Fresh reference thrust, speed error, selected fuel and regulator histories matched the archived arrays exactly. All 70 histories passed physical and functional checks.

| Controller | J1 ↓ | J2 (%) ↓ | J3 ↓ | Protection (s) | Class | Main finding |
|---|---:|---:|---:|---:|:---:|---|
| C0 | 1.0000 | 3.4864 | 1.0000 | 1.875 | A | Reference |
| C2-RM | 0.7075 | 6.2712 | 0.5878 | 3.405 | A | Fastest, largest clean peak average |
| G22 | 0.7956 | 2.6293 | 0.9849 | 1.710 | D | VA07 and VA10 margins |
| G24 | 0.8154 | 2.6001 | 0.7962 | 2.190 | D | VA07 HPC margin |
| G39 | 0.7709 | 3.8033 | 0.8306 | 2.310 | B | VA05 duration and J2 |
| G35 | 0.8062 | 2.6092 | 1.0098 | 1.545 | D | VA07 and VA10 margins, J3 |
| **G36** | **0.7854** | **2.6500** | **0.9644** | **1.845** | **A** | **Sole strict finalist** |

![Validation objectives](../matlab/Qualification/Sensitivity/Validation/Results.png)

*Figure 37. Clean peaks and times use five cases. Tracking and total intervention cover all ten. The 0.030 s protection reduction from C0 is only two nominal samples.*

| Clean case | C0 time (s) | G36 time (s) | C0 peak (%) | G36 peak (%) |
|---|---:|---:|---:|---:|
| VA01 | 1.860 | 1.860 | 8.923 | 6.781 |
| VA02 | 2.325 | 2.190 | 0.199 | 0.013 |
| VA03 | 2.595 | 2.265 | 0.197 | 0.116 |
| VA04 | 2.400 | 2.355 | 1.264 | 0.958 |
| VA05 | 2.310 | 2.370 | 6.850 | 5.382 |

G36 reduced the peak in every clean maneuver. It responded faster in three and matched one. VA05 took 60 ms longer. Its lowest fan, LPC and HPC margins were approximately 6.95%, 10.334% and 22.75%. Maximum T45 reached 2125.05 °R, fan speed 1882.92 rpm and HP speed 20975.37 rpm. Sensed Ps3 ranged from 224.56 to 488.15 psia. A zero minimum paired reserve means G36 touched a reference floor. It does not imply zero absolute surge margin.

![All validation histories](../matlab/Qualification/Sensitivity/Validation/Thrust.png)

*Figure 38. Fuel offsets occupy the shaded intervals. VA07 shows the large excursion following fuel restoration. VA08 and VA10 expose the cost of the faster response in some disturbed cases.*

### Disturbance rejection

| Controller | Disturbed IAE / C0 | Mean recovery (s) |
|---|---:|---:|
| C0 | 1.0000 | 4.179 |
| C2-RM | 0.8667 | 4.179 |
| G22 | 0.8610 | 4.179 |
| G24 | 1.0022 | 5.415 |
| G39 | 0.8680 | 4.179 |
| G35 | 0.8640 | 4.179 |
| G36 | 0.8583 | 4.179 |

G36 achieved the lowest mean disturbed speed-error ratio. Its average recovery matched C0. Yet in VA08 the thrust excursion increased from 4.000% to 17.018%, and in VA10 from 5.098% to 17.493%. VA07 reached about 63.41% of the commanded thrust change for both controllers. These percentages use the step amplitude as denominator. J2 excluded all three events. Better integrated speed tracking cannot guarantee a lower instantaneous thrust excursion.

## 35. How much margin relaxation would change the decision?

![Shortfalls relative to paired minima](../matlab/Qualification/Sensitivity/Validation/Margins.png)

*Figure 39. Training and validation use different vertical scales. Values are percentage points below paired floors.*

| Candidate | Fan, pooled | LPC, pooled | HPC, pooled | Validation alone | Uniform pooled allowance |
|---|---:|---:|---:|---:|---:|
| G24 | 0.003148063 | 0.003353442 | 0.000016296 | 0.000013022 | 0.003353442 |
| G39 | 0.000248857 | 0.001039710 | 0 | 0 | 0.001039710 |

Allowances round upward at nine decimal places and cover the nominal grid. G24 binds on TR07 LPC, G39 on TR06 LPC. Including the separate refined TR07 replay would raise the observed G24 requirement to at least 0.003658791 pp. No equivalent refined G39 result is claimed. These are sensitivity calculations. We did not modify acceptance thresholds.

G24 would clear the nominal paired floors with the stated allowance. Its mean disturbed recovery was 1.236 s slower than C0. G39 already clears validation margins, but VA05 used 2.205 s of protection against the 2.160 s paired cap. Its clean overshoot also exceeded C0. Margin relaxation cannot resolve either issue.

## 36. Conclusion and reproducibility

**Retain G36 as the C4.2 simulation baseline.** Relative to C0, mean normalized tracking error fell 21.46%, mean clean overshoot fell from 3.4864% to 2.6500% and normalized clean response time fell 3.56%. The time advantage narrowed from 6.92% in training. Compared with the faster C2-RM, G36 sacrifices response speed to reduce clean overshoot. No qualifying validation run had a protection witness among the seven tested controllers.

The ten validation maneuvers establish a deterministic comparison under nominal sea-level static conditions. They provide no population confidence interval. Sections 38–41 test additional flight conditions, isolate the two controller features and vary disturbance timing. The frozen validation result alone cannot establish robustness to wear, takeoff compliance or hardware performance.

[Open the full engine](../matlab/Qualification/Sensitivity/LPC42/OpenG36.m) · [Setup guide](../matlab/Qualification/README.md) · [Freeze manifest](../matlab/Qualification/Sensitivity/Validation/Freeze.csv) · [Validation scores](../matlab/Qualification/Sensitivity/Validation/Summary.csv) · [70 assessments](../matlab/Qualification/Sensitivity/Validation/Checks.csv) · [Margin sensitivity](../matlab/Qualification/Sensitivity/Validation/Relaxation.csv) · [Scoring code](../matlab/Qualification/Sensitivity/Validation/Score.m)


## 37. The C4.2 implementation and its limits

[Download C4.2 for MATLAB](https://github.com/richdryfruit/agtf30-FADEC/releases/download/v4.2.0/AGTF30-C4.2-G36.zip) · [Setup and dependencies](../matlab/C42/README.md) · [Analysis archive](../matlab/Robust/Report.md)

The first validation asked whether a fixed design could improve three aggregate objectives under nominal conditions. The follow-up asks whether that conclusion survives a change of environment, which terms produce the observed trade-off and whether a large peak necessarily implies worse disturbance rejection. We froze the original model throughout. These studies precede any adaptive control or engine deterioration experiment.

![G36 fuel path, from requested and sensed speed through the PI branches and selector interface](Figures/G36-layout.png)

*Figure 40. The clean edition places the fuel lookup above the proportional and integral paths. The lower return carries the anti-windup correction. The gray initial-bias block is inactive. The initial fuel value is already included in the table expression.*

![Command and tracking branches in the weighted integrator](Figures/G36-errors.png)

*Figure 41. The upper residual compares the expected response with measured speed. The middle path weights the difference between command and expected speed. The lower path updates expected speed.*

The layout audit matched all 31 connected input ports in the pictured fuel controller. After labeling, we ran the downloadable files from an isolated directory with the installed NASA dependencies. The largest absolute differences from the archived G36 TR02 histories were 0 lbf in thrust, 0 percentage points in LPC margin and 0 lbm/s in selected fuel. This tests one maneuver and the supplied configuration.

**Decision.** Retain G36 as a sea-level research baseline. The improvement in clean overshoot from the earlier validation matrix did not transfer to the whole sampled grid. The frozen controller generally tracks speed and traverses the thrust step faster, but overshoot increases on 60 of 108 paired transitions.

## 38. What the flight sweep tested

The nominal envelope spans sea level to 40,000 ft and Mach 0 to 0.8 [NASA/TM–2017-219569](https://ntrs.nasa.gov/citations/20170011210). We used the installed AGTF30.inEnvelope polygon. Its altitude boundaries vary with Mach.

| Mach | Lower (ft) | Midpoint (ft) | Upper (ft) |
|---:|---:|---:|---:|
| 0 | 0 | 5,000 | 10,000 |
| 0.2 | 0 | 5,000 | 10,000 |
| 0.5 | 0 | 12,500 | 25,000 |
| 0.6 | 1,000 | 18,000 | 35,000 |
| 0.7 | 2,000 | 21,000 | 40,000 |
| 0.8 | 25,000 | 32,500 | 40,000 |

Every point used ambient offsets −30, 0 and +30 °F relative to standard. C0 and G36 each completed 54 paired up/down simulations. Each run held PLA 60 until 20 s, increased to 64 over 0.1 s and returned to 60 at 40 s over 0.1 s. The model was run to 60 s at 15 ms. Results cover this command size and these sampled environments only.

At Mach 0.6 and 0.7 on the lower boundary, direct initialization produced nonfinite initial conditions for all three temperatures. For these six cases the simulation started at Mach 0.5 at sea level with the same temperature offset, ramped Mach and altitude to target over 10 s, then held for 10 s before the test. All cases passed a 2% pre-step check on both speed and thrust over the last two seconds. Omitting the six approached conditions still gives 9.20% versus 7.62% mean overshoot for G36 and C0. The original initialization failures remain in the archive.

**Measures.** Use the C0 mean thrust from 18–20 and 38–40 s as common endpoints, reversing them for descent in PLA. Peak is the positive excursion past the target divided by the absolute thrust step. Response time measures first 10–90% crossings. Ratios are computed per transition before averaging. Speed IAE integrates absolute corrected fan-speed error over each 20 s leg. The final 5 s must remain within 2% of both step amplitudes without selector intervention. These common endpoints differ from the independently tabulated endpoints used for the ten-case validation.

| Leg | Pairs | G36/C0 IAE | G36/C0 time | C0 peak | G36 peak |
|---|---:|---:|---:|---:|---:|
| Acceleration | 54 | 0.687 | 0.762 | 6.400% | 7.789% |
| Deceleration | 54 | 0.719 | 0.789 | 7.147% | 8.560% |
| Both | 108 | 0.703 | 0.775 | 6.774% | 8.175% |

![Envelope comparison](../matlab/Robust/Envelope.png)

The upper speed breakpoint was 2002.9215 corrected rpm. The largest request was 2186.79. In 45 legs at 24 conditions at least one request left the lookup range. G36 clips the table at the endpoints. The reference peak averaged 13.90% there and G36 averaged 14.36%. Even inside the range the averages were 1.68% and 3.76%. Clipping alone cannot account for the regression. This grouping is observational and confounded by flight condition.

**Limits.** All 108 G36 legs and their paired C0 legs passed the absolute physical and final settling screens. Neither controller invoked a selector during the scored legs. Across the G36 legs, minimum fan/LPC/HPC margins were 9.44/13.41/17.76%, maximum T45 was 2276.75 °R, maximum fan/HP speeds were 2090.09/22081.33 rpm, and sensed Ps3 spanned 142.79–570.22 psia. The project screens are positive margins, T45 ≤2414 °R, speeds ≤2300/22500 rpm and Ps3 within 120–790 psia.

**Relative margins.** At least one component minimum was below C0 by more than 10⁻⁹ pp on 97 legs. Largest reductions were 0.083 pp fan, 0.492 pp LPC and 1.871 pp HPC. This is a C0-only comparison. Repeating the earlier two-reference strict rule would require C2-RM at each flight point. Absolute checks do not establish certification or global stability.

At Mach 0.6, 18,000 ft, −30 °F, the acceleration took 0.915 s for G36 versus 2.790 s for C0, with 9.665% versus 0.163% peak. The largest absolute G36 excursion was 31.07% on deceleration at Mach 0.7, 40,000 ft and −30 °F. Distinguish worst regression from worst absolute outcome.

[Leg records](../matlab/Robust/Envelope.csv) · [Paired differences](../matlab/Robust/Paired.csv) · [Groups](../matlab/Robust/Groups.csv)

## 39. What each controller feature contributes

We varied two features independently. Turning off the feedforward contribution keeps the initial bias and sets the blend to zero. Turning off weighting sets the command weight to one, leaving the residual at unity. The two error terms then sum to the full speed error. No gain schedule, limiter, actuator or anti-windup setting changed. The ten existing VA cases were rerun for each configuration. All 40 passed the physical and functional checks. The G36 runs matched archived thrust histories within 0.000001 lbf.

| Configuration | IAE / C0 | Clean peak | Time / C0 | Disturbed IAE / C0 | Protection (s) |
|---|---:|---:|---:|---:|---:|
| Neither | 1.000 | 3.486% | 1.000 | 1.000 | 1.875 |
| Feedforward only | 0.742 | 6.572% | 0.655 | 0.873 | 2.880 |
| Weight only | 1.166 | 3.194% | 1.089 | 1.094 | 1.515 |
| G36 | 0.785 | 2.650% | 0.964 | 0.858 | 1.845 |

![Ablation](../matlab/Robust/Ablation.png)

IAE covers all ten cases. The peak and response columns cover the five clean cases. Mean post-disturbance recovery was 4.179 s for every configuration. These are the earlier validation maneuvers, so comparisons with the flight sweep also change the maneuver distribution. The configuration labeled “Neither” reproduces the C0 summary to displayed precision.

Feedforward alone accelerated response but added 3.085 pp of overshoot. Adding weighting to that configuration removed 3.922 pp and increased the normalized response time by 0.309. Weighting alone removed only 0.293 pp. The difference of these effects is −3.629 pp, the factorial interaction. These results explain why rating the two features independently can mislead.

### Four diagnostic flight conditions

The second factorial experiment used four selected environments, with both legs in each of 16 new simulations. These targeted cases test mechanisms and were selected after seeing the flight sweep.

| Acceleration | Neither | FF only | Weight only | G36 | G36 feedforward span (lbm/s) |
|---|---:|---:|---:|---:|---:|
| Sea level, static, nominal | 2.09% | 6.85% | 1.89% | 2.05% | 0.07193 |
| Mach 0.8, 25,000 ft, nominal | 1.24% | 4.89% | 1.22% | 2.16% | 0.05795 |
| Mach 0.6, 18,000 ft, −30 °F | 0.16% | 18.10% | 0.15% | 9.67% | 0.10239 |
| Mach 0.8, 40,000 ft, +30 °F | 25.78% | 25.81% | 24.21% | 24.27% | 0 |

At 18,000 ft, weighting offsets part of the feedforward overshoot. At 40,000 ft both references exceed the table range. Feedforward supplies a constant bias throughout the leg and almost no change in peak occurs when switching it on. The large peak even with neither feature points to a separate limitation in the baseline response.

[Ablation cases](../matlab/Robust/AblationCases.csv) · [Contrasts](../matlab/Robust/Contrasts.csv) · [Four diagnostic environments](../matlab/Robust/Target.csv)

## 40. Mathematical justification and numerical checks

Across ten G36 histories the maximum absolute discrepancies in the weighted error identity, expected-speed update and fuel balance were 5.69 × 10⁻¹⁴ rpm, 1.14 × 10⁻¹³ rpm and 1.12 × 10⁻¹⁶ lbm/s or less. The maximum weighted command contribution was 28.54999985 rpm. [Numerical checks](../matlab/Robust/ProofChecks.csv)
### Why G36 behaves differently during a command

Let r be requested corrected speed, y measured corrected speed and x expected speed. In the model, Ts = 0.015 s, τ = 0.685 s and H = 57.1 rpm. Let q = r − x, d = x − y and e = r − y = q + d.

#### Exact sampled controller

The delay stores x with initial value MWS.In.ssNc1. Its update is x[k+1] = x[k] + (1 − exp(−Ts/τ)) q[k]. The command weight is w = 1 / (1 + (q/H)²). With residual gain one, the speed signal entering the integral branch before anti-windup is

**s = d + wq = e − q³/(H² + q²).**

Thus the weighting subtracts a known function of reference history from the ordinary speed error. With reference held fixed, a perturbation of sensed speed still changes s by exactly −Δy. The weighting does not reduce feedback sensitivity to unexpected speed deviations at a given reference history. It also cannot tell whether d came from deterioration, a pulse, or a poor reference model.

**Bound.** Differentiate wq with respect to q. The derivative is (1 − (q/H)²)/(1 + (q/H)²)², so the maximum absolute command contribution is H/2 = 28.55 rpm. Only this contribution is bounded. Neither the total integrator input nor the fuel demand is thereby bounded.

**Small commands.** The correction is cubic near q = 0. Its first derivative vanishes at equilibrium. Under fixed schedules and with inactive limits, the local integral feedback gain is unchanged. The proportional path continues to act on the full error.

**Large commands.** After the command ends, q[k+n] = exp(−nTs/τ) q[k]. In the continuous approximation with constant Ki, an isolated step Q removes an integrated command contribution of Ki τ (Q − H atan(Q/H)). This follows by substituting dt = −τ dq/q into the integral of q³/(H² + q²). The expression is signed. The actual simulation uses a ramp, scheduled gains and anti-windup, so this integral illustrates the mechanism rather than predicting the measured peak.

#### Fuel balance and disturbance sensitivity

For table L, initial fuel b and fraction β, the nominal fuel request is b + β(L(r) − b) + Kp e + I. For a command change at fixed b, the feedforward term changes by β ΔL. If both requests lie above the last breakpoint, clipping makes ΔL zero. At equilibrium with no limiting and zero speed error, I must provide Wf_equilibrium − b − β(L(r) − b). This can absorb table bias while leaving a transient mismatch.

For a local linear speed plant P, fixed PI feedback C and additive delivered-fuel perturbation v, collect command-only terms into F. With unity actuator approximation, y = P[C(r − y) + Fr + v]. Solving gives

**y = P(C + F)r/(1 + PC) + Pv/(1 + PC).**

Command shaping can move the nominal trajectory closer to its target before a pulse pushes it beyond the target. In this approximation changing F leaves the additive disturbance transfer unchanged. This is why we measure both total peak and the disturbed-minus-clean difference. In AGTF30 the actual schedules, multiple shafts, actuator dynamics and selector can invalidate superposition. This argument establishes neither global stability nor a guaranteed peak.

#### Factorial interpretation

For any scalar metric J, define J00 (neither), J10 (feedforward only), J01 (weight only), J11 (both). The interaction is J11 − J10 − J01 + J00. It measures whether the effect of one feature changes in the presence of the other. The feature toggles keep the equilibrium initialization bias, gains and limiters unchanged. These deterministic contrasts describe the tested cases only.

## 41. Disturbance timing and the meaning of overshoot

We repeated VA08 (60→64 with excess fuel) and VA10 (64→60 with fuel loss) across all four variants. Each direction also received an otherwise identical clean run and a pulse starting five seconds after command. The additional 16 simulations plus the eight simultaneous cases form 24 matched histories. The fixed pulse magnitude was 0.07748661415 lbm/s, 10% of the PLA 60 reference fuel, added or subtracted downstream of the fuel actuator for 15 s. A positive thrust progress value always means progress in the command direction.

![Disturbance timing](../matlab/Robust/Disturbance.png)

The dashed lines mark pulse onset and removal. Panels use different vertical scales. The table distinguishes two measurements over the 15 s pulse. Peak is the maximum excursion beyond the target. Increment is the maximum directional difference between the disturbed trajectory and that controller's own clean trajectory at the same instant. Both are normalized by the clean thrust step. The maxima need not occur at the same time.

| Direction and onset | Neither peak | G36 peak | Neither increment | G36 increment |
|---|---:|---:|---:|---:|
| Up, simultaneous | 4.00% | 17.02% | 45.43% | 43.17% |
| Up, 5 s later | 43.50% | 42.96% | 42.568% | 42.573% |
| Down, simultaneous | 5.10% | 17.49% | 41.72% | 42.56% |
| Down, 5 s later | 45.03% | 44.32% | 43.657% | 43.659% |

The delayed pulse arrived when thrust was already near target. Both controllers then showed large excursions. Delaying the pulse did not solve disturbance rejection. It reduced the difference between controllers to less than 0.006 pp in peak incremental response in these two examples.

**Mechanism.** During simultaneous acceleration G36 reached its disturbed peak 1.855 s after command. Its clean progress at that instant was 87.25%, and the pulse contributed another 29.77 percentage points, giving 117.02%. The baseline peaked at 3.070 s, when its clean progress was 95.47% and the pulse contributed only 8.53 points. At the first sample at or after 0.105 s the G36 fuel request had already risen by 0.0832 lbm/s versus 0.0061 for neither. The actuator disturbance acted in the same direction. Neither controller selected a protection branch during these pulses.

Feedforward alone gave simultaneous peaks of 30.66% and 31.44%. Weighting alone gave 1.08% and 2.06%. Thus the command path is a useful target for reducing coincident peaks. The large delayed increments also reveal a shared feedback limitation. These two tests do not identify a unique plant fault or demonstrate robustness against gradual wear.

**Next test.** Hold the command fixed, vary pulse sign and onset across unseen flight points, then compare incremental peak, integral of incremental error and recovery separately from command overshoot. Recalibrate equilibrium fuel versus flight condition and test the blend against those metrics before interpreting reference residuals as health estimates.

[Pulse decomposition](../matlab/Robust/Pulses.csv)

## 42. Conclusions and reproduction notes

**Conclusion.** Retain G36 as the fixed reference for further research. The flight sweep supports a faster mean response for these commands but does not support a general reduction in overshoot. The factorial experiments attribute much of the simultaneous peak to feedforward and show that weighting moderates it. The delayed pulses expose a large disturbance response common to both designs. A reference residual alone cannot identify deterioration. An estimator will need independent evidence that distinguishes changes in engine health from normal flight-condition mismatch and unknown fuel delivery.

The archive contains 180 completed simulations. E files cover the 108 envelope histories, A1–A10 contain 40 validation ablations, B files contain 16 targeted ablations, and A11–A14 contain 16 clean and delayed controls. Six original invalid initializations are recorded separately. Model indices in the E set are 1 for C0 and 2 for G36. In the A and B sets indices 1–4 mean neither, feedforward only, weighting only and both. Groups 0–5 mean all, acceleration, deceleration, beyond table, inside table and direct initialization only.

Use MATLAB R2025b from matlab/Robust in the repository or from the extracted study folder. Run MapR, EvaluateR and PulseAnalysis in that order to regenerate analysis from saved traces. Original simulation drivers depend on the adjacent Qualification workspace and installed AGTF30/T-MATS. The analysis includes copies of the reference scores and G36 validation histories. Neither the open Simulink design nor the published controller was changed.

## 43. D0 — What can the tracking residual tell us about deterioration?

A persistent speed error can disappear even while an engine deteriorates. At a steady operating point with the selector inactive, the integral state can supply the difference between the fuel table prediction and the fuel the engine needs. Two engines can therefore reach the same corrected fan speed while requiring different fuel flows. Comparing speed alone would miss that difference. Comparing fuel alone would leave ambiguity between a change in engine efficiency and a change in the fuel actually delivered.

Section 41 provides a useful control experiment. With no change in the simulated engine's health, moving the disturbance onset changed the thrust peak substantially. When we compared each response with its own clean trajectory, the delayed incremental peaks differed by less than 0.006 percentage points between G36 and the configuration with both features disabled. A large peak by itself is weak evidence of component wear.

NASA's [C-MAPSS40k simulation](https://ntrs.nasa.gov/citations/20100037767) provides a precedent for representing deterioration through component health parameters. [NASA's study of aircraft engine performance estimation](https://ntrs.nasa.gov/citations/20100006915) addresses the harder inverse problem of inferring more health parameters than the available measurements can independently resolve. Its reduced-order approach motivates a distinction between estimating enough information to predict performance and identifying a particular physical fault.

For G36, the first question is whether the measurements distinguish candidate changes at a matched flight condition. A comparison should record commanded and delivered fuel separately, together with spool speeds, pressure, temperature and simulated net thrust. Thrust and internal engine states can serve as evaluation channels even if an onboard estimator would lack access to them. The estimator should be scored using only the channels it actually receives.

## 44. D1 nominal AGTF30 component map inventory

The MATLAB workspace export for the released G36 configuration contained four map scalars for each of five rotating components. We cross-checked all 20 field names against the external AGTF30_eng.mdl model. The table reports the nominal values stored in the workspace. It establishes the starting configuration for sensitivity tests.

| Component | Efficiency scalar | Corrected flow scalar | Pressure ratio scalar | Corrected speed scalar |
|---|---:|---:|---:|---:|
| Fan | 1.036257 | 0.768426 | 0.769231 | 2359.983186 |
| Low-pressure compressor | 1.019486 | 0.300704 | 4.374453 | 6398.399938 |
| High-pressure compressor | 0.994014 | 0.132800 | 0.595594 | 18242.834381 |
| High-pressure turbine | 0.998392 | 0.195100 | 0.773898 | 3.708724 |
| Low-pressure turbine | 1.028756 | 0.157300 | 1.540753 | 1.430948 |

**How to read the table.** The fan's efficiency scalar of 1.036257 is a map calibration factor. Reading it as 103.6257% physical efficiency would be incorrect. Likewise, a fractional change in the corrected-flow scalar does not imply the same fractional change in the measured engine mass flow. The operating point also shifts when the component interacts with the rest of the engine.

The following read-only check reproduces the inventory from the [release input file](../matlab/C42/C42Input.mat). Run it from the repository root. The column order matches the table.

~~~matlab
data = load(fullfile('matlab','C42','C42Input.mat'),'initial');
components = {'FAN','LPC','HPC','HPT','LPT'};
fields = {'s_Eff','s_Wc','s_PR','s_Nc'};
values = zeros(numel(components),numel(fields));
for i = 1:numel(components)
    for j = 1:numel(fields)
        values(i,j) = data.initial.(components{i}).(fields{j});
    end
end

disp(array2table(compose('%.6f',values),'RowNames',components,'VariableNames',fields))
~~~

### What remains to be established

The 20 bindings do not establish 20 independent, observable deterioration mechanisms. A sensitivity probe should first confirm which scalars affect the recorded outputs. A subsequent identification study should test whether two different perturbations produce distinguishable responses after sensor uncertainty and flight condition are taken into account. A fuel-delivery fault and a sensor bias should be separate comparison cases.

For a future adaptive-control experiment, report two scores separately. The first measures recovery of the healthy thrust transient, including the fuel, temperature and surge-margin cost. The second measures how accurately the estimator recovers the known injected health change. A controller may improve the first score without improving the second.

**Evidence boundary.** This inventory does not calibrate wear against flight cycles, establish fleet deterioration ranges or demonstrate adaptive recovery. The performance results through Section 42 apply to the nominal engine and the disturbances specified there.

## Appendix A. Numerical record of the 44 matrix simulations

The case names match the saved MAT files. The suffix identifies the controller. Nominal means a 10% shortfall. Delay05 and Delay2 shift its onset by 0.5 and 2 s. Loss05 and Loss15 change its magnitude. Excess05 and Excess10 reverse the sign. Grid62, Grid66 and Down use the nominal shortfall. Clean denotes the corresponding zero-pulse control. FastRef and SlowRef alter only the reference time constant. The unchanged control rows appear once here.

### Stage-resolved tracking and fuel delivery

Pulse and recovery IAE use rpm·s. Peak absolute speed error and integrated delivered fuel use the post-command window. Final error is a signed mean from 45 s onward. Recovery peak is the maximum absolute speed error after the nominal pulse end. A delayed pulse excludes the preceding command response from its pulse-only IAE.

**Timing, magnitude and sign**

| Run | Pulse IAE | Recovery IAE | Peak abs. rpm | Final error rpm | Recovery peak rpm | Fuel lbm |
|---|---|---|---|---|---|---|
| Nominal · C2 | 131.936 | 97.630 | 124.846 | -0.001695 | 42.451 | 27.486 |
| Nominal · IS | 210.705 | 126.484 | 124.870 | 0.003212 | 43.519 | 27.394 |
| Nominal · RM | 146.047 | 97.629 | 124.867 | -0.001695 | 42.450 | 27.446 |
| Delay05 · C2 | 60.309 | 97.629 | 114.025 | -0.0009715 | 42.450 | 27.488 |
| Delay05 · IS | 129.087 | 126.485 | 114.025 | 0.008711 | 43.519 | 27.438 |
| Delay05 · RM | 91.006 | 97.629 | 114.025 | -0.0009715 | 42.450 | 27.447 |
| Delay2 · C2 | 66.656 | 97.629 | 114.025 | 0.01661 | 42.451 | 27.491 |
| Delay2 · IS | 95.680 | 126.482 | 114.025 | 0.05173 | 43.519 | 27.459 |
| Delay2 · RM | 77.707 | 97.628 | 114.025 | 0.01660 | 42.451 | 27.447 |
| Loss05 · C2 | 114.193 | 49.157 | 118.290 | -0.001297 | 21.849 | 27.479 |
| Loss05 · IS | 114.905 | 53.074 | 118.293 | -0.001052 | 22.009 | 27.409 |
| Loss05 · RM | 107.821 | 49.156 | 118.292 | -0.001297 | 21.849 | 27.437 |
| Loss15 · C2 | 171.998 | 145.989 | 133.568 | -0.001557 | 62.831 | 27.494 |
| Loss15 · IS | 370.333 | 238.463 | 133.725 | 0.03567 | 65.873 | 27.365 |
| Loss15 · RM | 197.256 | 145.989 | 133.697 | -0.001557 | 62.831 | 27.455 |
| Excess05 · C2 | 140.914 | 49.643 | 110.715 | 0.001459 | 23.429 | 27.489 |
| Excess05 · IS | 128.042 | 54.104 | 110.715 | 0.001449 | 23.651 | 27.456 |
| Excess05 · RM | 111.433 | 49.643 | 110.715 | 0.001459 | 23.429 | 27.439 |
| Excess10 · C2 | 170.792 | 99.595 | 107.446 | 0.002976 | 47.243 | 27.499 |
| Excess10 · IS | 195.819 | 135.878 | 107.447 | 0.0006202 | 48.969 | 27.484 |
| Excess10 · RM | 138.568 | 99.595 | 107.447 | 0.002976 | 47.243 | 27.448 |

**Clean controls, off-grid commands, deceleration and reference sensitivity**

| Run | Pulse IAE | Recovery IAE | Peak abs. rpm | Final error rpm | Recovery peak rpm | Fuel lbm |
|---|---|---|---|---|---|---|
| Clean · C2 | 119.773 | 0.000 | 114.025 | 2.048e-9 | 0.000 | 27.480 |
| Clean · IS | 96.452 | 0.001 | 114.025 | 1.005e-7 | 0.001 | 27.428 |
| Clean · RM | 97.307 | 0.000 | 114.025 | -2.518e-8 | 0.000 | 27.434 |
| Grid62 · C2 | 113.421 | 102.032 | 72.304 | -0.005649 | 47.851 | 25.300 |
| Grid62 · IS | 175.066 | 138.940 | 72.493 | -0.01018 | 49.569 | 25.268 |
| Grid62 · RM | 120.393 | 102.032 | 72.424 | -0.005649 | 47.851 | 25.291 |
| Grid66 · C2 | 155.046 | 96.433 | 172.386 | 0.0002248 | 40.617 | 29.690 |
| Grid66 · IS | 225.528 | 122.339 | 172.398 | -0.002254 | 41.556 | 29.545 |
| Grid66 · RM | 162.073 | 96.432 | 172.397 | 0.0002248 | 40.617 | 29.603 |
| Clean62 · C2 | 62.833 | 0.001 | 57.012 | 1.429e-7 | 0.001 | 25.305 |
| Clean62 · IS | 56.630 | 0.012 | 57.012 | 0.00009582 | 0.001 | 25.294 |
| Clean62 · RM | 57.240 | 0.012 | 57.012 | 0.00008684 | 0.001 | 25.296 |
| Clean66 · C2 | 165.404 | 0.000 | 163.037 | 9.942e-8 | 0.000 | 29.687 |
| Clean66 · IS | 123.394 | 0.000 | 163.037 | 5.477e-8 | 0.000 | 29.590 |
| Clean66 · RM | 121.202 | 0.000 | 163.037 | 6.230e-8 | 0.000 | 29.593 |
| Down · C2 | 196.164 | 104.124 | 107.400 | -0.008145 | 49.018 | 23.143 |
| Down · IS | 249.015 | 142.622 | 107.400 | -0.003091 | 51.000 | 23.129 |
| Down · RM | 158.009 | 104.123 | 107.400 | -0.008045 | 49.018 | 23.187 |
| CleanDown · C2 | 132.086 | 0.000 | 114.027 | 1.391e-7 | 0.000 | 23.155 |
| CleanDown · IS | 102.807 | 0.000 | 114.027 | 5.500e-9 | 0.000 | 23.206 |
| CleanDown · RM | 103.848 | 0.001 | 114.027 | 1.682e-7 | 0.000 | 23.200 |
| FastRef · RM | 138.537 | 97.630 | 124.866 | -0.001695 | 42.451 | 27.467 |
| SlowRef · RM | 170.312 | 97.628 | 124.867 | -0.001614 | 42.450 | 27.403 |

### Temperatures, rotating speeds and minimum margins

Post-command maximum T4 and T45 in °R, maximum fan and spool speeds in mechanical rpm, then minimum margins in percent. Extrema can occur at different times.

**Timing, magnitude and sign**

| Run | T4 | T45 | Fan | HP | LP | Fan SM | LPC SM | HPC SM |
|---|---|---|---|---|---|---|---|---|
| Nominal · C2 | 2858.923 | 2003.242 | 1685.264 | 20336.593 | 5224.318 | 9.346 | 12.956 | 24.700 |
| Nominal · IS | 2858.923 | 2003.242 | 1686.328 | 20339.324 | 5227.616 | 9.346 | 12.956 | 24.700 |
| Nominal · RM | 2858.923 | 2003.241 | 1685.263 | 20336.592 | 5224.317 | 9.346 | 12.956 | 24.700 |
| Delay05 · C2 | 2858.923 | 2003.242 | 1685.264 | 20336.592 | 5224.317 | 9.459 | 13.560 | 24.230 |
| Delay05 · IS | 2858.923 | 2003.241 | 1686.328 | 20339.324 | 5227.615 | 9.459 | 13.560 | 24.485 |
| Delay05 · RM | 2858.923 | 2003.241 | 1685.264 | 20336.592 | 5224.317 | 9.459 | 13.560 | 24.450 |
| Delay2 · C2 | 2858.923 | 2003.241 | 1685.264 | 20336.592 | 5224.317 | 9.459 | 13.560 | 24.230 |
| Delay2 · IS | 2858.923 | 2003.242 | 1686.328 | 20339.324 | 5227.615 | 9.459 | 13.560 | 24.485 |
| Delay2 · RM | 2858.923 | 2003.241 | 1685.264 | 20336.592 | 5224.318 | 9.459 | 13.560 | 24.450 |
| Loss05 · C2 | 2805.646 | 1965.341 | 1664.656 | 20263.810 | 5160.433 | 9.413 | 13.299 | 24.991 |
| Loss05 · IS | 2805.645 | 1965.340 | 1664.814 | 20264.198 | 5160.925 | 9.413 | 13.299 | 25.321 |
| Loss05 · RM | 2805.645 | 1965.340 | 1664.656 | 20263.809 | 5160.432 | 9.413 | 13.299 | 25.254 |
| Loss15 · C2 | 2911.771 | 2040.974 | 1705.651 | 20409.180 | 5287.517 | 9.263 | 12.562 | 23.455 |
| Loss15 · IS | 2911.770 | 2040.974 | 1708.683 | 20417.130 | 5296.917 | 9.262 | 12.561 | 23.455 |
| Loss15 · RM | 2911.770 | 2040.974 | 1705.651 | 20409.180 | 5287.517 | 9.262 | 12.562 | 23.455 |
| Excess05 · C2 | 2862.221 | 2003.991 | 1684.439 | 20333.747 | 5221.759 | 9.458 | 13.519 | 23.449 |
| Excess05 · IS | 2849.075 | 1994.146 | 1673.749 | 20295.533 | 5188.622 | 9.458 | 13.519 | 23.648 |
| Excess05 · RM | 2850.107 | 1994.914 | 1671.183 | 20287.131 | 5180.666 | 9.458 | 13.519 | 23.634 |
| Excess10 · C2 | 2899.753 | 2031.074 | 1701.180 | 20393.488 | 5273.658 | 9.458 | 13.448 | 22.667 |
| Excess10 · IS | 2889.402 | 2023.304 | 1693.844 | 20365.747 | 5250.915 | 9.458 | 13.448 | 22.821 |
| Excess10 · RM | 2889.469 | 2023.345 | 1687.765 | 20346.078 | 5232.070 | 9.458 | 13.448 | 22.820 |

**Clean controls, off-grid commands, deceleration and reference sensitivity**

| Run | T4 | T45 | Fan | HP | LP | Fan SM | LPC SM | HPC SM |
|---|---|---|---|---|---|---|---|---|
| Clean · C2 | 2825.064 | 1977.285 | 1669.235 | 20280.058 | 5174.628 | 9.459 | 13.560 | 24.230 |
| Clean · IS | 2808.264 | 1964.621 | 1655.826 | 20232.369 | 5133.060 | 9.459 | 13.560 | 24.485 |
| Clean · RM | 2810.774 | 1966.512 | 1657.329 | 20237.806 | 5137.721 | 9.459 | 13.560 | 24.450 |
| Grid62 · C2 | 2807.204 | 1964.435 | 1633.565 | 20165.364 | 5064.052 | 9.317 | 12.853 | 25.050 |
| Grid62 · IS | 2807.205 | 1964.435 | 1635.277 | 20169.187 | 5069.359 | 9.317 | 12.853 | 25.050 |
| Grid62 · RM | 2807.204 | 1964.435 | 1633.565 | 20165.364 | 5064.052 | 9.317 | 12.853 | 25.050 |
| Grid66 · C2 | 2910.603 | 2042.130 | 1732.530 | 20498.743 | 5370.843 | 9.358 | 13.004 | 23.692 |
| Grid66 · IS | 2910.603 | 2042.130 | 1733.464 | 20501.029 | 5373.738 | 9.358 | 13.004 | 24.226 |
| Grid66 · RM | 2910.603 | 2042.130 | 1732.530 | 20498.743 | 5370.842 | 9.358 | 13.004 | 24.123 |
| Clean62 · C2 | 2732.823 | 1910.646 | 1601.289 | 20058.590 | 4963.995 | 9.459 | 13.562 | 26.246 |
| Clean62 · IS | 2727.130 | 1906.319 | 1597.359 | 20045.502 | 4951.812 | 9.459 | 13.562 | 26.331 |
| Clean62 · RM | 2728.451 | 1907.344 | 1598.089 | 20047.973 | 4954.075 | 9.459 | 13.562 | 26.314 |
| Clean66 · C2 | 2915.123 | 2042.277 | 1726.991 | 20479.567 | 5353.671 | 9.459 | 13.559 | 22.306 |
| Clean66 · IS | 2890.964 | 2024.191 | 1704.346 | 20400.176 | 5283.474 | 9.459 | 13.559 | 22.674 |
| Clean66 · RM | 2893.955 | 2026.431 | 1704.812 | 20401.942 | 5284.918 | 9.459 | 13.559 | 22.633 |
| Down · C2 | 2755.710 | 1925.759 | 1642.800 | 20189.047 | 5092.680 | 8.990 | 11.764 | 25.372 |
| Down · IS | 2755.708 | 1925.757 | 1642.800 | 20189.047 | 5092.680 | 9.058 | 12.001 | 25.372 |
| Down · RM | 2755.709 | 1925.758 | 1642.800 | 20189.047 | 5092.680 | 9.087 | 12.083 | 25.372 |
| CleanDown · C2 | 2752.495 | 1927.751 | 1642.800 | 20189.047 | 5092.680 | 9.243 | 12.702 | 27.309 |
| CleanDown · IS | 2752.495 | 1927.751 | 1642.800 | 20189.047 | 5092.680 | 9.361 | 13.155 | 27.309 |
| CleanDown · RM | 2752.495 | 1927.751 | 1642.800 | 20189.047 | 5092.680 | 9.348 | 13.099 | 27.309 |
| FastRef · RM | 2858.923 | 2003.241 | 1685.264 | 20336.593 | 5224.317 | 9.346 | 12.956 | 24.700 |
| SlowRef · RM | 2858.923 | 2003.241 | 1685.264 | 20336.592 | 5224.317 | 9.346 | 12.956 | 24.700 |

## Supporting appendices · Future records and protocols

Appendices B–F preserve the original planning templates. Bracketed fields are prospective records. Appendix A covers the initial 44 runs. Sections 22, 29, 34 and 38 identify the later executed matrices and their conditions.

## Appendix B. Optional records for future runs

Use the workspace associated with the plotted run. Running setup again can replace the inputs.

Run `Export_AGTF30.m` in the MATLAB session containing the original results. It creates a unique folder and ZIP beside the script. Keep the original folder name with the run ID. Check `Configuration.txt` against the archived input file and `Mapping.csv` against the signal sources. Current workspace settings can change after simulation.

For a single confirmed step, enter four times in seconds in increasing order. Use the start of the steady initial interval, command change, start of the steady final interval and comparison end. Cancel for an unverified command, ramp, reversal or steady sweep. Full-run extrema and raw data are still exported.

| Required record | Exact information to supply |
|---|---|
| **[FILL IN]** Identity | Controller ID, test ID, repetition, original simulation date and time, ZIP name and model revision or archive. Export time is recorded separately. |
| **[FILL IN]** Model state | Confirm the loaded model, any unsaved changes, controller substitutions, reference model edits and whether setup ran again after simulation. |
| **[FILL IN]** Timing | Copy Ts, t(end) and WfIC from the matching configuration. Record the actual first and last logged Fnet timestamps separately. |
| **[FILL IN]** Input source | Workbook name and sheet or script revision, overrides and any changes made in the workspace. |
| **[FILL IN]** Conditions | Confirm Alt in ft, MN, dT with units and all PLA breakpoints. In the local MWS.In profiles row 1 holds values and row 2 holds times in seconds. |
| **[FILL IN]** Operating mode | Record N1ManEn, WfManEn, VBV and VAFN override settings and the active command source. Identify the actual step, ramp or reversal from the command trace. |
| **[FILL IN]** Run quality | Initial trim or restart source, solver warnings, convergence messages, stop reason and whether the final interval is steady. Attach diagnostics if any. |

## Appendix C. Original planning template for future tests

**Unexecuted planning identifiers.** The prefix PLAN distinguishes these percentage-based proposals from the actual PLA commands in Section 29. For example, PLAN-TR02 describes a proposed 40% to 50% change, whereas the recorded TR02 used PLA 60 to 64. The proposed percentages refer to the usable running throttle range, with zero at its lower endpoint.

**[FILL IN]** Verify lower and upper PLA endpoints, command units, temperature offset, event times, hold durations, ramp duration, reversal time and common flight-test profile. Assign tuning or held-out validation status before optimization. Verify trim convergence at each condition.

| Case | Planned throttle | Altitude (ft) / Mach | Recorded run ID |
|---|---|---|---|
| PLAN-SS01 | 0% hold | 0 / 0 | [FILL IN] |
| PLAN-SS02 | 10% hold | 0 / 0 | [FILL IN] |
| PLAN-SS03 | 20% hold | 0 / 0 | [FILL IN] |
| PLAN-SS04 | 30% hold | 0 / 0 | [FILL IN] |
| PLAN-SS05 | 40% hold | 0 / 0 | [FILL IN] |
| PLAN-SS06 | 50% hold | 0 / 0 | [FILL IN] |
| PLAN-SS07 | 60% hold | 0 / 0 | [FILL IN] |
| PLAN-SS08 | 70% hold | 0 / 0 | [FILL IN] |
| PLAN-SS09 | 80% hold | 0 / 0 | [FILL IN] |
| PLAN-SS10 | 90% hold | 0 / 0 | [FILL IN] |
| PLAN-SS11 | 100% hold | 0 / 0 | [FILL IN] |
| PLAN-TR01 | 20 → 30 (%) | 0 / 0 | [FILL IN] |
| PLAN-TR02 | 40 → 50 (%) | 0 / 0 | [FILL IN] |
| PLAN-TR03 | 70 → 80 (%) | 0 / 0 | [FILL IN] |
| PLAN-TR04 | 20 → 60 (%) | 0 / 0 | [FILL IN] |
| PLAN-TR05 | 20 → 100 (%) | 0 / 0 | [FILL IN] |
| PLAN-TR06 | 100 → 20 (%) | 0 / 0 | [FILL IN] |
| PLAN-TR07 | 80 → 50 (%) | 0 / 0 | [FILL IN] |
| PLAN-TR08 | 20 → 80 → 20 (%) | 0 / 0 | [FILL IN] |
| PLAN-TR09 | 20 → 100 ramp (%) | 0 / 0 | [FILL IN] |
| PLAN-FC01 | [FILL IN] shared profile | 0 / 0 | [FILL IN] |
| PLAN-FC02 | [FILL IN] shared profile | 5,000 / 0.2 | [FILL IN] |
| PLAN-FC03 | [FILL IN] shared profile | 10,000 / 0.4 | [FILL IN] |
| PLAN-FC04 | [FILL IN] shared profile | 20,000 / 0.6 | [FILL IN] |
| PLAN-FC05 | [FILL IN] shared profile | 30,000 / 0.7 | [FILL IN] |
| PLAN-FC06 | [FILL IN] shared profile | 35,000 / 0.8 | [FILL IN] |

## Appendix D. Default metrics for the planning template

These defaults apply to future template entries. For executed campaigns, use the endpoints and windows defined in the relevant section. Sections 29 and 38 use common reference endpoints, and Section 41 compares each disturbed run with its own clean trajectory. Use the recorded command change as time zero for a single step. Initial and final values are sample means over the confirmed steady windows. The initial interval excludes the command sample. The final interval includes the comparison end. Use the first recorded threshold crossings without interpolation. Keep the same windows for controller comparisons.

| Metric | Definition and units |
|---|---|
| Initial and final thrust | Mean Fnet in each steady window, lbf |
| Fan-speed and thrust rise or fall time | Elapsed seconds between 10% and 90% of the observed change, measured in the direction of the change |
| Settling time | Seconds from the command until the response stays within ±2% of the absolute change around its final mean. Require the complete final window inside the band. |
| Overshoot | Largest excursion beyond the final mean in the command direction divided by the absolute response change, expressed as a percentage |
| Final tracking error | Final mean of requested minus sensed corrected fan speed, rpm |
| IAE, ISE and ITAE | Trapezoidal integrals of absolute speed error, squared error and elapsed time multiplied by absolute error. Units are rpm·s, rpm²·s and rpm·s². Require identical reference and feedback timestamps. |
| Fuel used | Trapezoidal integral of delivered fuel flow in lbm/s over logged samples in the interval. Record actual integration endpoints. |
| Thermal and shaft peaks | Highest T4 and T45 in °R and mechanical shaft speeds in rpm, with first occurrence times in seconds |
| Surge margins | Lowest fan, LPC and HPC margin in percent and first occurrence time, separately for the full run and the post-command window |
| Limiter activity | Code intervals from each logged change to the next change or last sample. Verify the selector code legend before naming any active limiter. |

## Appendix E. Extended results template for future runs

**[FILL IN]** Run ID, source ZIP, verified signal mapping and four window boundaries in seconds. Transfer results from `Metrics.csv` after checking the signal identities. `Metrics.mat` retains numeric precision. A blank result is pending. Use “unlogged”, “not applicable” or “settling unconfirmed” where appropriate.

| C0 metric | Result | Source in export |
|---|---|---|
| Initial and final thrust (lbf) | **[MEASURE]** | Fnet means |
| Fan-speed rise or fall, settling (s) and overshoot (%) | **[MEASURE]** | N1c |
| Thrust rise or fall, settling (s) and overshoot (%) | **[MEASURE]** | Fnet |
| Final tracking error (rpm) | **[MEASURE]** | Error final mean |
| IAE, ISE, ITAE | **[MEASURE]** | Error integrals |
| Fuel used (lbm) and integration interval (s) | **[MEASURE]** | Wfact |
| T4 and T45 peaks (°R) and times (s) | **[MEASURE]** | T4, T45 |
| Shaft peaks (rpm) and times (s) | **[MEASURE]** | FanRPM, HpcRPM, LptRPM |
| Fan margin minimum (%) and time (s), full and post-command | **[MEASURE]** | FanSM |
| LPC margin minimum (%) and time (s), full and post-command | **[MEASURE]** | LPCSM |
| HPC margin minimum (%) and time (s), full and post-command | **[MEASURE]** | HPCSM |
| Limiter names, codes and durations (s) | **[MEASURE]** | LimitCodes.csv and selector legend |

Report a response that has yet to settle as “unsettled within the recorded window.” Mark unavailable signals as “unlogged.” Use the corrected speed signals for tracking error. The Speeds figure displays mechanical rpm.

## Appendix F. Screenshots and figures

The local `PlotDyn.m` reads net thrust from `out_Dyn.eng.Perf.Fnet` and fuel demand from `out_Dyn.cntrl.Wfdmd`. The surge margin traces are `SMFan`, `SMLPC` and `SMHPC` under `out_Dyn.eng.SM`.

**[CAPTURE]** Use PNG files. Show the Simulink breadcrumb, block names, port labels and wire destinations. Use separate close-ups if the text becomes unreadable.

| Filename | Exact view to capture |
|---|---|
| C0_01_System.png | AGTF30SysDyn top level with inputs, controller, actuators, engine and feedback connections |
| C0_02_Engine.png | Engine model showing fan, core, bypass and shaft connections |
| C0_03_PowerManagement.png | PLA and flight-condition inputs through the corrected speed request output |
| C0_04_WfController.png | Entire Wf Controller with both schedulers, manual inputs, Wfdmd return and WfReq output |
| C0_05_PI_Internal.png | Inside Set Point Controller (PI), including error signs, integrator, anti-windup gain and manual switch |
| C0_06_Kp.png | Kp Scheduler lookup inputs, breakpoint expressions and table source |
| C0_07_Ki.png | Ki Scheduler including Mach input, breakpoint expressions and table source |
| C0_08_MaxLimiters.png | Maximum limiter inputs and individual fuel outputs |
| C0_09_MinLimiters.png | Minimum limiter inputs and individual fuel outputs |
| C0_10_LimitSelect.png | Selector wiring, selected fuel output and active-limit code mapping |
| C0_11_Sensors.png | Feedback sensor paths for fan speed, pressure and temperature |
| C0_12_Actuators.png | Fuel, VBV and VAFN commands through actuator outputs |
| C0_13_Inputs.png | Actual input source with time, PLA, Alt, MN, dT and manual flags for this run |
| C0_14_Solver.png | Solver panel showing start, stop, type, solver and fixed-step expression |

**[CAPTURE]** For each run use the exported plots below when complete. Include the run ID in the caption. Supply missing logged traces from the Simulation Data Inspector with full time axes, units and legends.

| Filename | Required traces |
|---|---|
| Plot1.png | PLA, requested and sensed corrected speed, net thrust |
| Plot2.png | Requested, selected and delivered fuel plus limiter code |
| Plot3.png | T4, T45 and all three surge margins |
| Plot4.png | Mechanical fan, HPC and LPT speeds |

The exporter shows mapped signals only. Check `Mapping.csv` for missing or ambiguous paths. Retain the run archive even when additional logging requires a separate repeat.

- **[FILL IN]** Record the analysis script and data filenames. Confirm that the saved data reproduce the table.

## References

- Chapman, J. W., and Litt, J. S. (2017). [Control Design for an Advanced Geared Turbofan Engine](https://ntrs.nasa.gov/citations/20170010711). NASA Technical Reports Server, document 20170010711.

- [NASA AGTF30 model and setup files](https://github.com/nasa/AGTF30/tree/master/AGTF30) and [NASA T-MATS](https://github.com/nasa/T-MATS).

- Section 19 lists the initial records. Sections 26, 36 and 42 document the later campaigns and their analysis files. Architecture figures A–D were exported from the local C1, C2, C2-IS and C2-RM Simulink subsystems. The calibration plot uses C2_points.csv. Figures 1–10 use the recorded tests and matrix summaries. No values were estimated from screenshots.
