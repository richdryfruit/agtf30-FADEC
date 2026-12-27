Z=readtable('Branches.csv');Q=readtable('SensorForecast.csv');
F=figure('Color','w','Position',[20 20 1050 645]);tiledlayout(2,2)
for k=["T4" "T45"]
 nexttile;plot(Q.target,[Q.(k) Q.(k+"hat")],'LineWidth',1.6);grid on;ylabel(k+" (deg R)");xlabel('Target time (s)');legend('Simulated','Sensor-based forecast','Location','southeast')
 nexttile;plot(Q.target,Q.(k+"hat")-Q.(k),'LineWidth',1.5);yline(0,'--');grid on;ylabel('Forecast minus actual (deg R)');xlabel('Target time (s)')
end
sgtitle('TP-02   |   C1 calibration, C2-RM evaluation, 150 ms ahead')
exportgraphics(F,'Sensor.png','Resolution',145)
F=figure('Color','w','Position',[20 20 1100 610]);tiledlayout(2,3)
for k=["4","45"]
 for j=1:3
 A=Z(3*j-2:3*j,:);nexttile;plot(A.Candidate,[A.("T"+k) A.("Pred"+k)],'o-','LineWidth',1.6);grid on;title(sprintf('Origin %.3f s',A.Origin(1)));xlabel('Proposed fuel (lbm/s)');ylabel("T"+k+" (deg R)");if j==1,legend('Simulation','Prediction','Location','northwest');end
 end
end
sgtitle('TP-03   |   Same starting state within each column, 150 ms hold')
exportgraphics(F,'Branches.png','Resolution',145)
load Identification.mat D
F=figure('Color','w','Position',[20 20 1050 530]);tiledlayout(2,1)
nexttile;stairs(D.t,D.candidate);hold on;plot(D.t,[D.u D.fuel]);xlim([12 16]);grid on;legend('Candidate','Selected demand','Delivered');ylabel('Fuel (lbm/s)')
nexttile;plot(D.t,[D.T45 D.s]);xlim([12 16]);grid on;legend('T45','Sensor');xlabel('Time (s)');ylabel('Temperature (deg R)')
sgtitle('Identification   |   Example segment of seeded excitation')
exportgraphics(F,'Excitation.png','Resolution',140)
