# When should a turbofan controller integrate speed error?

## Abstract

A turbofan that has just received a higher speed command will lag its target even when the equilibrium fuel prediction is accurate. A fan losing speed under an unchanged command may exhibit the same instantaneous error. We investigated whether a single integral state could respond differently to these two conditions in NASA’s Advanced Geared Turbofan 30,000 lbf simulation (AGTF30).

An independently reconstructed proportional–integral controller reproduced all 404 shared baseline time histories for a large acceleration. In a smaller PLA 60 → 64 maneuver, replacing the fixed fuel bias with a scheduled equilibrium estimate reduced thrust rise time from 2.040 to 0.675 s but raised overshoot from 2.09% to 25.97% of the thrust change. Suppressing integration eliminated that excursion at the calibrated endpoints. An audit showed that the original gain sweep scaled two multiplicative factors. We report both the original and corrected experiments.

Two subsequent designs weighted either the entire speed error (C2-IS) or only the expected command transient (C2-RM). On the undisturbed maneuver they reduced overshoot to 12.08% and 13.64%, respectively. At fixed throttle, RM reproduced conventional C2 speed and thrust histories exactly during a temporary fuel shortfall. IS accumulated 165.53 rpm·s of absolute speed error during the loss, compared with 116.64 rpm·s for C2 and RM.

A six-family matrix of 44 additional simulations exposed the trade-off. C2 tracked most accurately in several fuel-shortfall cases. IS often minimized acceleration overshoot. RM achieved the lowest accumulated speed error and thrust excursion in both excess-fuel tests and in disturbed deceleration. The evidence supports selective integration as a candidate for wider evaluation. It does not establish a universal controller ranking or flight-envelope validity.

**Keywords**  Geared turbofan · fuel scheduling · integral separation · reference model · disturbance rejection · compressor operability

**Reading guide.** Sections 1–6 reconstruct the controller and calibrate its fuel schedule. Sections 7–10 diagnose the overshoot and correct the gain experiment. Sections 11–14 develop and test weighted integration. Sections 15–17 compare the six experiment families and engine extrema. Sections 18–20 discuss validity, reproducibility and conclusions. The appendices preserve the numerical record and future test plan.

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

## 2. Controller definitions and evidence

| ID | Configuration | Evidence status |
|---|---|---|
| C0 | Supplied AGTF30 controller | Reference run archived |
| C1 | Independently wired PI with original schedules, bias and protection logic | Large-run equivalence and small-ramp comparison completed |
| C2 | Equilibrium fuel schedule plus PI correction | Trim map, closed-loop comparison, integral ablation and sensitivity experiments completed |
| C2-IS | Integral separation applied to the entire speed error | Implemented and tested |
| C2-RM | Reference model with a single weighted integrator | Implemented and tested |
| C3 | Numerical optimization of controller parameters | Proposed |
| C4 | Bayesian search over controller parameters | Proposed alternative optimizer |
| C5 | Model-reference adaptive augmentation | Proposed research extension |

The letters A through F distinguish settings within C2. The experiment name must accompany each letter because the original and corrected sweeps assign different physical gains to the same intermediate rows. C3 and C4 identify tuning procedures under consideration. They have no measured performance in this study.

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
| Stop time | `MWS.In.t(end)` = 50 s. Last thrust sample at 49.995 s. |
| AGTF30 revision | **[FILL IN]** Commit ID or archived model filename and date |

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

All experiments in the weighted-controller study set γ to one. Each variant retains the scalar scheduled Ki after the two schedule components have been combined, the proportional path, the equilibrium table and the request–demand feedback.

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

The three variants share the original scheduled gains. No comparison against an independently optimized conventional PI has been completed. The IS threshold was selected from the same speed change used to develop C2. The RM time constant was fitted on the same model and maneuver. Repeated baseline cases verify implementation consistency. They do not estimate statistical uncertainty or establish performance on an independent engine.

### 18.3 Limits of the engine evidence

All runs use sea-level static conditions, nominal model parameters and deterministic inputs. The synthetic delivery pulse is downstream of the selector. Agreement between request and demand can coexist with a large delivered-flow deviation. No actuator failure probabilities, hardware dynamics beyond the supplied model, real-engine stability margins or certification limits have been established.

The reported temperatures are gas-path outputs. They do not directly measure blade metal temperature or component life. The observed surge margins characterize the supplied maps. No validated minimum margin, overtemperature or overspeed threshold has been imposed in this paper. A smaller observed peak alone cannot establish safe operation. The results concern a simulated speed-control channel within an existing engine-control architecture.

## 19. Reproducibility and next experiments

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

### 19.2 Decisions before the next optimization

The completed tests establish a local comparison. The next validation set should include independently solved intermediate trims, a reversal before the integral state settles, changed flight conditions, engine deterioration and realistic sensor uncertainty. Freeze the held-out cases before selecting parameters. Compare a longer terminal hold with the existing 50 s record and test performance against a common equilibrium as well as controller-specific terminal means.

For RM, the proposed search variables are the proportional multiplier α, the effective integral multiplier β, the half-weight threshold e₀ and the reference time constant τ. The first two should also be available to conventional PI baselines under the same simulation budget. Check the effective gain after multiplication of the scheduled components. Keep the residual weight fixed initially to preserve an interpretable constant-command control.

Next vary the proportional multiplier while holding the effective integral fraction fixed. The previously proposed α values are 0.5, 1, 1.5, 2, 3 and 5. A 25% effective integral study and a follow-up around the original D candidate answer different questions. Record the intended fraction and the measured effective coefficient in both. No proportional sweep is claimed here.

For numerical optimization, retain individual metrics before combining them. The objective should distinguish speed error, thrust excursion, time to settle and actuator effort, with units normalized against declared engineering requirements. Evaluate thermal, rotational and operability constraints separately. Assign validation cases before searching the gains. A small grid provides a transparent baseline against which Bayesian optimization can be compared using an equal simulation budget.

A later model-reference adaptive experiment would require an explicit target response, a rule for bounding the adaptive correction and tests of behavior when limiters take authority. Compare the adaptive and fixed controllers on identical withheld maneuvers. The current experiment provides no evidence that online adaptation is necessary.

## 20. Conclusions

The development sequence began with a request for faster fan-speed control and ended with a question about which part of a speed error should enter the integral state. A calibrated fuel schedule shortened rise time while revealing the cost of integrating predictable lag. The initial gain sweep also demonstrated why implementation details matter. A multiplier of 0.25 on both scheduled Ki factors retained 6.25% of the combined coefficient. The corrected 25% experiment gave 7.98% overshoot, compared with 1.39% at 6.25%.

The single-integrator reference controller preserved the baseline response at settled constant throttle, reduced clean command overshoot from 25.97% to 13.64% and achieved the lowest error and excursion in disturbed deceleration and both excess-fuel cases. Conventional C2 remained more accurate in several loss cases. The simplest weighted controller often produced the smallest overshoot while accumulating more speed error. Together, these results justify testing the reference-based design against equally tuned alternatives under independent operating conditions.

The most informative test was the reversal of the disturbance sign. A fuel loss had made an aggressive response look well damped. Additional fuel exposed the same response’s sensitivity to excess energy. Future comparisons should retain both signs, include the recovery interval and evaluate thermal and compressor behavior alongside speed tracking.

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

The remaining appendices preserve the original research plan, including its percentage-based commands. Bracketed fields are prospective records. The completed tests use the actual PLA profiles in Sections 3–17 and the numerical ledger in Appendix A. Do not infer an executed run from a proposed setting.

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

## Appendix C. Experimental test matrix

**Proposed conditions only.** These are the test settings discussed during planning. Each row needs a matching run archive before it can be reported as executed. Percentages refer to the usable running throttle range. Zero percent denotes its lower endpoint. Altitude and Mach are proposed inputs.

**[FILL IN]** Verify lower and upper PLA endpoints, command units, temperature offset, event times, hold durations, ramp duration, reversal time and common flight-test profile. Assign tuning or held-out validation status before optimization. Verify trim convergence at each condition.

| Case | Planned throttle | Altitude (ft) / Mach | Recorded run ID |
|---|---|---|---|
| SS01 | 0% hold | 0 / 0 | [FILL IN] |
| SS02 | 10% hold | 0 / 0 | [FILL IN] |
| SS03 | 20% hold | 0 / 0 | [FILL IN] |
| SS04 | 30% hold | 0 / 0 | [FILL IN] |
| SS05 | 40% hold | 0 / 0 | [FILL IN] |
| SS06 | 50% hold | 0 / 0 | [FILL IN] |
| SS07 | 60% hold | 0 / 0 | [FILL IN] |
| SS08 | 70% hold | 0 / 0 | [FILL IN] |
| SS09 | 80% hold | 0 / 0 | [FILL IN] |
| SS10 | 90% hold | 0 / 0 | [FILL IN] |
| SS11 | 100% hold | 0 / 0 | [FILL IN] |
| TR01 | 20 → 30 (%) | 0 / 0 | [FILL IN] |
| TR02 | 40 → 50 (%) | 0 / 0 | [FILL IN] |
| TR03 | 70 → 80 (%) | 0 / 0 | [FILL IN] |
| TR04 | 20 → 60 (%) | 0 / 0 | [FILL IN] |
| TR05 | 20 → 100 (%) | 0 / 0 | [FILL IN] |
| TR06 | 100 → 20 (%) | 0 / 0 | [FILL IN] |
| TR07 | 80 → 50 (%) | 0 / 0 | [FILL IN] |
| TR08 | 20 → 80 → 20 (%) | 0 / 0 | [FILL IN] |
| TR09 | 20 → 100 ramp (%) | 0 / 0 | [FILL IN] |
| FC01 | [FILL IN] shared profile | 0 / 0 | [FILL IN] |
| FC02 | [FILL IN] shared profile | 5,000 / 0.2 | [FILL IN] |
| FC03 | [FILL IN] shared profile | 10,000 / 0.4 | [FILL IN] |
| FC04 | [FILL IN] shared profile | 20,000 / 0.6 | [FILL IN] |
| FC05 | [FILL IN] shared profile | 30,000 / 0.7 | [FILL IN] |
| FC06 | [FILL IN] shared profile | 35,000 / 0.8 | [FILL IN] |

## Appendix D. Metric definitions

Use the recorded command change as time zero for a single step. Initial and final values are sample means over the confirmed steady windows. The initial interval excludes the command sample. The final interval includes the comparison end. Use the first recorded threshold crossings without interpolation. Keep the same windows for controller comparisons.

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

- The simulation records and analysis scripts listed in Section 19 form the primary numerical evidence. Architecture figures A–D were exported from the local C1, C2, C2-IS and C2-RM Simulink subsystems. The calibration plot uses C2_points.csv. Figures 1–10 use the recorded tests and matrix summaries. No values were estimated from screenshots.
