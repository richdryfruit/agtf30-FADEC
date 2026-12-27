load Identification.mat R
load Trial.mat C
load Fit.mat
assert(isequal(C.t,R.t)&&isequal(C.PLA,R.PLA)&&all(isfinite(C{:,:}),'all'))
t=C.t; i=find(t>=20&t<=30); after=find(t>=20); pre=t>=15&t<20;last=t>=45;
j=12:height(C);
offline=[ones(numel(j),1) C.s(j-1) C.p(j-1) C.n(j-1) C.u(j-1) C.u(j-6) C.u(j-11) C.req(j)]*B';
disp([max(abs(C.forecast(j)-offline)) max(abs(C.gov-min(C.req,max(.74,C.req-max(0,C.forecast-soft)/B(end)))))])
assert(max(abs(C.forecast(j)-offline))<1e-6)
assert(max(abs(C.gov-min(C.req,max(.74,C.req-max(0,C.forecast-soft)/B(end)))))<1e-7)
C.postPrediction=C.forecast+B(end)*(C.gov-C.req);
writetable(C,'C3.csv')
M=table;target=mean(R.F(last));f0=mean(R.F(pre));
for k=1:2
 if k==1,T=R;id="C2-RM";else,T=C;id="C3";end
 f=(T.F-f0)/(target-f0);hit=@(v)t(find(t>=20&f>=v,1))-20;
 [pk,ii]=max(T.T45(after)); ii=after(ii);
 row=table(id,max(T.T4(after)),pk,t(ii),max(T.s(after)),trapz(t(i),max(T.T45(i)-soft,0)),hit(.9),hit(.9)-hit(.1),100*(max(f(after))-1),mean(T.F(last)),trapz(t(i),T.fuel(i)),max(T.Fan(after)),max(T.LP(after)),max(T.HP(after)),min(T.FSM(after)),min(T.LSM(after)),min(T.HSM(after)),nnz(T.code(after)~=0),'VariableNames',{'Controller','Peak4','Peak45','PeakTime','SensorPeak','ExcessArea','t90','Rise','Overshoot','FinalThrust','Fuel','Fan','LP','HP','SMFan','SMLPC','SMHPC','NonSpeed'});
 M=[M;row];
end
disp(M);writetable(M,'Metrics.csv')
a=find(C.req-C.gov>1e-9);disp([soft numel(a) t(a(1)) t(a(end)) max(C.req-C.gov) max(C.postPrediction) max(abs(C.F(pre)-R.F(pre)))])
F=figure('Color','w','Position',[20 20 1160 780]);tiledlayout(3,2)
for k=1:6
 fields={'T45','T4','F','fuel','air','I'};units={'T45 (deg R)','T4 (deg R)','Net thrust (lbf)','Delivered fuel (lbm/s)','Combustor air (lbm/s)','Integral correction (lbm/s)'};
 nexttile;plot(t,[R.(fields{k}) C.(fields{k})],'LineWidth',1.6);grid on;xlim([19.85 24]);ylabel(units{k});xlabel('Time (s)')
 if k==1,yline(soft,'--');legend('C2-RM','C3','Soft target','Location','southeast');end
end
sgtitle('PLA 60 to 64   |   Temperature, thrust and corrective action')
exportgraphics(F,'Comparison.png','Resolution',145)
F=figure('Color','w','Position',[20 20 1000 700]);tiledlayout(3,1)
nexttile;plot(t,[C.req C.gov C.u C.fuel],'LineWidth',1.6);legend('RM proposal','C3 output','Selector','Delivered','Location','southeast');ylabel('Fuel (lbm/s)')
nexttile;plot(t,[C.forecast C.postPrediction C.T45 C.s],'LineWidth',1.45);yline(soft,'--');legend('Proposed +150 ms','Capped +150 ms','Current T45','Sensor','Target','Location','southeast');ylabel('Temperature (deg R)')
nexttile;plot(t,[C.PLA-60 100*(C.req-C.gov) double(C.code)],'LineWidth',1.5);legend('PLA minus 60','Reduction x 100 (lbm/s)','Selector index');xlabel('Time (s)')
for ax=findall(F,'Type','axes')',xlim(ax,[19.95 22]);grid(ax,'on');end
sgtitle('C3   |   Forecasts shown at decision time')
exportgraphics(F,'Action.png','Resolution',145)
F=figure('Color','w','Position',[20 20 1120 670]);tiledlayout(2,3)
for nm={'Fan','LP','HP','FSM','LSM','HSM'}
 nexttile;plot(t,[R.(nm{1}) C.(nm{1})],'LineWidth',1.6);xlim([19.9 24]);grid on;title(nm{1});xlabel('Time (s)');if endsWith(nm{1},'SM'),ylabel('Margin (%)');else,ylabel('rpm');end
end
legend('C2-RM','C3');sgtitle('Shaft speeds and surge margins   |   F, L and H denote fan, LPC and HPC')
exportgraphics(F,'Shafts.png','Resolution',140)
