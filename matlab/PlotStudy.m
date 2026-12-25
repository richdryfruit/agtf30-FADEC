here=fileparts(mfilename('fullpath'));
load(fullfile(here,'Study.mat'))
f=figure('Name','Weighted PI results','Position',[50 50 950 830]); tiledlayout(3,1)
nexttile; hold on; metrics=[];
for h=1:3
 T=traces{h}; t=T.t; y=T.y; idx=t>=20;
 b=mean(y(t>=15&t<20)); c=mean(y(t>=45)); z=(y-b)/(c-b);
 last=find(idx & abs(z-1)>.02,1,'last'); settle=NaN;
 if last<numel(t),settle=t(last+1)-20;end
 metrics(h,:)=[100*(max(z(idx))-1) t(find(idx&z>=.9,1))-t(find(idx&z>=.1,1)) settle mean(T.e(t>=45)) nnz(T.code~=0 | T.req~=T.demand)];
 plot(t,y,'LineWidth',1.6)
end
legend('C2','C2-IS','C2-RM','Location','southeast'); grid on; xlim([19.8 32]); ylabel('Thrust (lbf)')
title('PLA 60 to 64   |   Single-integrator alternatives')
nexttile; plot(t,[T.command T.residual T.weighted],'LineWidth',1.5);grid on;xlim([19.8 32]);ylabel('Error (rpm)');legend('Command','Residual','Weighted input')
nexttile; plot(t,[T.FF T.req T.demand T.actual],'LineWidth',1.4);grid on;xlim([19.8 26]);ylabel('Fuel (lbm/s)');xlabel('Time (s)');legend('RM feedforward','Request','Demand','Delivered','Location','southeast')
summaryTable=array2table(metrics,'VariableNames',{'OvershootPct','Rise_s','Settle_s','FinalErrorRPM','SelectorMismatchSamples'},'RowNames',{'C2','IS','RM'});
disp(summaryTable);writetable(summaryTable,fullfile(here,'Results.csv'),'WriteRowNames',true)
exportgraphics(f,fullfile(here,'Comparison.png'))

