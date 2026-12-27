# C3 lab guide

Use a fresh MATLAB session and set Current Folder to the extracted C3 directory. Set AGTF30_ROOT and TMATS_LIBRARY as described in the project README. Keep Trim.mat, C2_SLS.mat and Fit.mat beside AGTF30_C3.slx. No simulation requires the original user's interactive workspace.

## Inspect the supplied controller

Run **OpenC3**. If a separate window is unavailable, navigate from AGTF30_C3 to Control System, Fuel Flow Demand Calculation, C3 Thermal Governor. Zoom to fit. The three ports in order carry the complete C2-RM proposal, the sensor bus and the existing selector's output. The output goes to Limit Select port 1. In Wf Controller open C2_feedforward_PI, then Weighted integration, to inspect the original proposal. The blue governor is the only new control subsystem.

For a standalone replay from this directory run

    InitC3
    r = sim('AGTF30_C3','ReturnWorkspaceOutputs','on','SignalLogging','on','SignalLoggingName','logsout');
    T = traceC3(r);
    T.gov = r.logsout.get('Governed').Values.Data(:);
    T.forecast = r.logsout.get('Forecast45').Values.Data(:);
    plot(T.t,[T.req T.gov T.u T.fuel])
    xlim([19.95 23])
    legend('Proposal','Governor','Selector','Actuator')

## Reproduce the paper

To regenerate figures from saved data, run Compare and then PredictorFigures. To rebuild the experiment use a disposable copy of the entire extracted bundle in a fresh session. BuildC3 replaces the local generated SLX file, so keep hand edits in another copy. Identify uses the supplied FourWay/Start60.mat trim. FitC3 uses the two archived histories in the sibling Takeoff folder. Run these scripts in order.

    Identify
    FitC3
    BuildC3
    Compare
    PredictorFigures

The first script makes one baseline, one seeded calibration and nine held-command replays. The injected test switch exists in memory only. BuildC3 starts from the unmodified C2-RM file. Each simulation uses automatic control. The NASA limit selector stays connected. Do not use the study target or calibration outside this specific research case. This is a simulation study with no hardware validation.

## Record guide

- Identification.mat contains R (matched baseline), D (excitation), idx (training indices) and H (nine intervention tables). The archived Trial.mat contains C. A fresh run also saves the full simulation output r. Fit.mat stores coef (TP-02), G (TP-03 columns T4 and T45), B (T45 row), xIC and soft.
- SensorForecast and SensorMetrics cover archived TP-02 forecasts. Column suffixes 1 and 2 denote T4 and T45. Branches records the matched TP-03 cases. Baseline and C3 are paired closed-loop histories. Metrics stores the comparison. The report defines windows, units and normalization.
- In the histories t is seconds, PLA is the command, req is pre-governor requested fuel, gov is C3 output, u is selected demand, fuel is actuator delivery and air is W36. All flows use lbm/s. s is sensed T45 in Rankine, p is sensed Ps3 in psia and n is sensed core rpm. F is net thrust in lbf. code is NASA selector index. I, Prop and FF are the three fuel terms. FSM, LSM and HSM are percentage surge margins. Forecasts are stamped at decision time in C3.csv and target time in SensorForecast.csv.
- For the earlier TP-01 plots use the sibling Temperature directory, run AnalyzeThermal and Forecast from that directory with the supplied Thermal.mat. The upstream raw model installation is external to this package.


