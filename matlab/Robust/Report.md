# G36 across the AGTF30 flight envelope

**Decision.** Retain G36 as a sea-level research baseline. The improvement in clean overshoot from the earlier validation matrix did not transfer to the whole sampled grid. The frozen controller generally tracks speed and traverses the thrust step faster, but overshoot increases on 60 of 108 paired transitions.

## 1. What the flight sweep tested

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

![Envelope comparison](Envelope.png)

The upper speed breakpoint was 2002.9215 corrected rpm. The largest request was 2186.79. In 45 legs at 24 conditions at least one request left the lookup range. G36 clips the table at the endpoints. The reference peak averaged 13.90% there and G36 averaged 14.36%. Even inside the range the averages were 1.68% and 3.76%. Clipping alone cannot account for the regression. This grouping is observational and confounded by flight condition.

**Limits.** All 108 G36 legs and their paired C0 legs passed the absolute physical and final settling screens. Neither controller invoked a selector during the scored legs. Across the G36 legs, minimum fan/LPC/HPC margins were 9.44/13.41/17.76%, maximum T45 was 2276.75 °R, maximum fan/HP speeds were 2090.09/22081.33 rpm, and sensed Ps3 spanned 142.79–570.22 psia. The project screens are positive margins, T45 ≤2414 °R, speeds ≤2300/22500 rpm and Ps3 within 120–790 psia.

**Relative margins.** At least one component minimum was below C0 by more than 10⁻⁹ pp on 97 legs. Largest reductions were 0.083 pp fan, 0.492 pp LPC and 1.871 pp HPC. This is a C0-only comparison. Repeating the earlier two-reference strict rule would require C2-RM at each flight point. Absolute checks do not establish certification or global stability.

At Mach 0.6, 18,000 ft, −30 °F, the acceleration took 0.915 s for G36 versus 2.790 s for C0, with 9.665% versus 0.163% peak. The largest absolute G36 excursion was 31.07% on deceleration at Mach 0.7, 40,000 ft and −30 °F. Distinguish worst regression from worst absolute outcome.

[Leg records](Envelope.csv) · [Paired differences](Paired.csv) · [Groups](Groups.csv)

## 2. What each controller feature contributes

We varied two features independently. Turning off the feedforward contribution keeps the initial bias and sets the blend to zero. Turning off weighting sets the command weight to one, leaving the residual at unity. The two error terms then sum to the full speed error. No gain schedule, limiter, actuator or anti-windup setting changed. The ten existing VA cases were rerun for each configuration. All 40 passed the physical and functional checks. The G36 runs matched archived thrust histories within 0.000001 lbf.

| Configuration | IAE / C0 | Clean peak | Time / C0 | Disturbed IAE / C0 | Protection (s) |
|---|---:|---:|---:|---:|---:|
| Neither | 1.000 | 3.486% | 1.000 | 1.000 | 1.875 |
| Feedforward only | 0.742 | 6.572% | 0.655 | 0.873 | 2.880 |
| Weight only | 1.166 | 3.194% | 1.089 | 1.094 | 1.515 |
| G36 | 0.785 | 2.650% | 0.964 | 0.858 | 1.845 |

![Ablation](Ablation.png)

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

[Ablation cases](AblationCases.csv) · [Contrasts](Contrasts.csv) · [Four diagnostic environments](Target.csv)

## 3. Mathematical checks

Across ten G36 histories the maximum absolute discrepancies in the weighted error identity, expected-speed update and fuel balance were 5.69 × 10⁻¹⁴ rpm, 1.14 × 10⁻¹³ rpm and 1.12 × 10⁻¹⁶ lbm/s or less. The maximum weighted command contribution was 28.54999985 rpm. [Numerical checks](ProofChecks.csv)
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

## 4. Disturbance timing and the meaning of overshoot

We repeated VA08 (60→64 with excess fuel) and VA10 (64→60 with fuel loss) across all four variants. Each direction also received an otherwise identical clean run and a pulse starting five seconds after command. The additional 16 simulations plus the eight simultaneous cases form 24 matched histories. The fixed pulse magnitude was 0.07748661415 lbm/s, 10% of the PLA 60 reference fuel, added or subtracted downstream of the fuel actuator for 15 s. A positive thrust progress value always means progress in the command direction.

![Disturbance timing](Disturbance.png)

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

[Pulse decomposition](Pulses.csv)

## Reproduction notes

The archive contains 180 completed simulations. E files cover the 108 envelope histories, A1–A10 contain 40 validation ablations, B files contain 16 targeted ablations, and A11–A14 contain 16 clean and delayed controls. Six original invalid initializations are recorded separately. Model indices in the E set are 1 for C0 and 2 for G36. In the A and B sets indices 1–4 mean neither, feedforward only, weighting only and both. Groups 0–5 mean all, acceleration, deceleration, beyond table, inside table and direct initialization only.

Use MATLAB R2025b from the extracted directory. Run MapR, EvaluateR and PulseAnalysis in that order to regenerate analysis from saved traces. Original simulation drivers depend on the adjacent Qualification workspace and installed AGTF30/T-MATS. The analysis includes copies of the reference scores and G36 validation histories. Neither the open Simulink design nor the published controller was changed.
