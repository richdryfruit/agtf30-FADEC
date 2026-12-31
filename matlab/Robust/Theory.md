# Why G36 behaves differently during a command

Let r be requested corrected speed, y measured corrected speed and x expected speed. In the model, Ts = 0.015 s, τ = 0.685 s and H = 57.1 rpm. Let q = r − x, d = x − y and e = r − y = q + d.

## Exact sampled controller

The delay stores x with initial value MWS.In.ssNc1. Its update is x[k+1] = x[k] + (1 − exp(−Ts/τ)) q[k]. The command weight is w = 1 / (1 + (q/H)²). With residual gain one, the speed signal entering the integral branch before anti-windup is

**s = d + wq = e − q³/(H² + q²).**

Thus the weighting subtracts a known function of reference history from the ordinary speed error. With reference held fixed, a perturbation of sensed speed still changes s by exactly −Δy. The weighting does not reduce feedback sensitivity to unexpected speed deviations at a given reference history. It also cannot tell whether d came from deterioration, a pulse, or a poor reference model.

**Bound.** Differentiate wq with respect to q. The derivative is (1 − (q/H)²)/(1 + (q/H)²)², so the maximum absolute command contribution is H/2 = 28.55 rpm. Only this contribution is bounded. Neither the total integrator input nor the fuel demand is thereby bounded.

**Small commands.** The correction is cubic near q = 0. Its first derivative vanishes at equilibrium. Under fixed schedules and with inactive limits, the local integral feedback gain is unchanged. The proportional path continues to act on the full error.

**Large commands.** After the command ends, q[k+n] = exp(−nTs/τ) q[k]. In the continuous approximation with constant Ki, an isolated step Q removes an integrated command contribution of Ki τ (Q − H atan(Q/H)). This follows by substituting dt = −τ dq/q into the integral of q³/(H² + q²). The expression is signed. The actual simulation uses a ramp, scheduled gains and anti-windup, so this integral illustrates the mechanism rather than predicting the measured peak.

## Fuel balance and disturbance sensitivity

For table L, initial fuel b and fraction β, the nominal fuel request is b + β(L(r) − b) + Kp e + I. For a command change at fixed b, the feedforward term changes by β ΔL. If both requests lie above the last breakpoint, clipping makes ΔL zero. At equilibrium with no limiting and zero speed error, I must provide Wf_equilibrium − b − β(L(r) − b). This can absorb table bias while leaving a transient mismatch.

For a local linear speed plant P, fixed PI feedback C and additive delivered-fuel perturbation v, collect command-only terms into F. With unity actuator approximation, y = P[C(r − y) + Fr + v]. Solving gives

**y = P(C + F)r/(1 + PC) + Pv/(1 + PC).**

Command shaping can move the nominal trajectory closer to its target before a pulse pushes it beyond the target. In this approximation changing F leaves the additive disturbance transfer unchanged. This is why we measure both total peak and the disturbed-minus-clean difference. In AGTF30 the actual schedules, multiple shafts, actuator dynamics and selector can invalidate superposition. This argument establishes neither global stability nor a guaranteed peak.

## Factorial interpretation

For any scalar metric J, define J00 (neither), J10 (feedforward only), J01 (weight only), J11 (both). The interaction is J11 − J10 − J01 + J00. It measures whether the effect of one feature changes in the presence of the other. The feature toggles keep the equilibrium initialization bias, gains and limiters unchanged. These deterministic contrasts describe the tested cases only.
