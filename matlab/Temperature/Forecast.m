% C1-only calibration. Each row forecasts from current and past samples only.
load Thermal.mat
errors=table; preds=table;
for lag=[10 20 40]
 for key=["T4","T45"]
  for h=1:4
   T=X{h}; y=T.(key); n=find(T.t>=20 & T.t<=30); f=n+lag;
   input=[T.Fuel T.W36 T.FAR T.T36 T.T4 T.T45 T.Demand-T.Fuel T.Sensed45];
   U=[input(n,:) input(n,:)-input(n-4,:)];
   if h==1,mu=mean(U);sd=std(U);end
   Z=[ones(size(n)) (U-mu)./sd];
   if h==1,beta=(Z'*Z+diag([0 ones(1,size(U,2))]))\(Z'*(y(f)-y(n)));end
   pred=y(n)+Z*beta; d=pred-y(f);p=y(n)-y(f);
   [under,ii]=max(-d);
   errors=[errors;table(ids(h),key,.015*lag,mean(abs(p)),mean(abs(d)),sqrt(mean(d.^2)),max(abs(d)),under,T.t(f(ii)),'VariableNames',{'Run','Target','Lead_s','HoldMAE','MAE','RMSE','MaxAbs','MaxUnder','UnderTime'})];
   if h==4 && lag==10
    preds.origin=T.t(n);preds.target=T.t(f);preds.(key)=y(f);preds.(key+"pred")=pred;preds.(key+"hold")=y(n);
   end
  end
 end
end
writetable(errors,'ForecastMetrics.csv');writetable(preds,'RMforecast.csv');disp(errors(errors.Run=="RM",:))
f=figure('Color','w','Position',[20 20 1100 680]);tiledlayout(2,2)
for key=["T4","T45"]
 nexttile;plot(preds.target,[preds.(key) preds.(key+"pred") preds.(key+"hold")],'LineWidth',1.6)
 title(key+" at target time");ylabel('Gas temperature (°R)');legend('Simulated','Forecast','Hold current value','Location','southeast')
 nexttile;plot(preds.target,preds.(key+"pred")-preds.(key),'LineWidth',1.5);yline(0,':');title(key+" forecast minus simulated");ylabel('Error (°R)')
end
for ax=findall(f,'Type','axes')',xlim(ax,[20 26]);grid(ax,'on');xlabel(ax,'Target time (s)');ax.Toolbar.Visible='off';end
sgtitle('C2-RM   |   150 ms ahead using simulation states   |   Fitted on C1')
exportgraphics(f,'Forecast.png','Resolution',130)
