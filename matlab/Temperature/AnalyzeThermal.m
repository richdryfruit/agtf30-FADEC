% Diagnostic forecasts use simulation states, not a real-time sensor set.
load Thermal.mat
c=[.16 .31 .64;.72 .26 .53;.88 .41 .04;0 .50 .37];
names={'C1','C2','C2-IS','C2-RM'};
peaks=table; stats=table;
for h=1:4
 T=X{h}; t=T.t; post=t>=20; k=find(post);q=t>=20&t<=30;
 assert(max(abs(diff(t)-.015))<1e-9)
 for key=["Fuel","W25","W36","FAR","T36","Heat","T4","T45","Sensed45","Thrust"]
 y=T.(key);[val,j]=max(y(k));peaks=[peaks;table(ids(h),key,val,t(k(j)),'VariableNames',{'Run','Signal','Peak','Time'})];
 end
 gap=T.T45-T.Sensed45;[v,j]=max(gap(k));
 stats=[stats;table(ids(h),max(abs(T.W4-T.W36-T.Fuel)),v,t(k(j)),corrcoef2(T.FAR(q),T.Heat(q)),corrcoef2(T.Fuel(q),T.Heat(q)),'VariableNames',{'Run','MaxMassResidual','MaxSensorGap','GapTime','CorrRatioHeat','CorrFuelHeat'})];
end
disp(stats);writetable(peaks,'Peaks.csv');writetable(stats,'Checks.csv')
f=figure('Position',[30 30 1200 955],'Color','w');tiledlayout(4,2,'TileSpacing','compact')
keys={'Fuel','W36','FAR','T36','Heat','T4','T45','Thrust'};
labs={'Delivered fuel (lbm/s)','Combustor air (lbm/s)','Fuel per unit air (lbm/lbm)','Air entering burner (°R)','Burner temperature rise (°R)','T4  /  turbine inlet (°R)','T45  /  HPT exit (°R)','Net thrust (lbf)'};
for j=1:8
 nexttile; hold on
 for h=[1 3 2 4]
 T=X{h};style='-';if h==4,style='--';end
 plot(t,T.(keys{j}),style,'Color',c(h,:),'LineWidth',1.7,'DisplayName',names{h})
 end
 grid on; xlim([19.7 30]);title(labs{j});if j>6,xlabel('Time (s)');end
 if j==1,legend('Location','southeast','NumColumns',2);end
end
sgtitle('PLA 40 to 80    |    C2 and C2-RM nearly coincide')
outfig(f,'Thermal.png')
R=X{4};B=X{1};f=figure('Position',[30 30 1080 910],'Color','w');tiledlayout(3,2,'TileSpacing','compact')
nexttile;plot(t,[R.Request R.Demand R.Fuel],'LineWidth',1.7);title('C2-RM fuel path (lbm/s)');legend('Request','Selected demand','Delivered','Location','east');xlim([19.95 20.8])
nexttile;j=find(t<20,1,'last');plot(t,100*([R.Fuel R.W36]./[R.Fuel(j) R.W36(j)]-1),'LineWidth',1.8);title('Change from 19.995 s (%)');legend('Fuel','Air');xlim([19.95 20.8])
nexttile;plot(t,[B.T4 R.T4 B.T45 R.T45],'LineWidth',1.5);title('Early temperature response (°R)');legend('C1 T4','RM T4','C1 T45','RM T45','Location','southeast');xlim([19.95 21])
nexttile;plot(t,[R.T45 R.Sensed45],'LineWidth',1.7);title('C2-RM gas and sensor (°R)');legend('T45','Sensed T45','Location','southeast');xlim([19.95 25]);xline(22.425,':','HandleVisibility','off')
nexttile;plot(t,[R.W25 R.W36 R.W4],'LineWidth',1.6);title('Core mass flow (lbm/s)');legend('Station 25','Station 36','Station 4','Location','southeast');xlim([19.95 28])
nexttile;stairs(t,[B.Code R.Code],'LineWidth',1.5);yticks([0 1 2]);yticklabels({'Speed','Fuel / Ps3','T45'});ylim([-.2 2.3]);xlim([19.95 23]);legend('C1','C2-RM','Location','southeast');title('Selected control loop')
for ax=findall(f,'Type','axes')',grid(ax,'on');xlabel(ax,'Time (s)');end
outfig(f,'Onset.png')
f=figure('Position',[30 30 1050 475],'Color','w');tiledlayout(1,2)
for j=1:2
 nexttile;hold on
 for h=[1 3 2 4]
 T=X{h};x=T.Fuel;if j==2,x=T.FAR;end
 scatter(x(q),T.Heat(q),8,c(h,:),'filled','DisplayName',names{h})
 end
 grid on;ylabel('T4 minus T36 (°R)')
 if j==1,xlabel('Delivered fuel (lbm/s)');legend('Location','southeast');else,xlabel('Fuel / combustor air (lbm/lbm)');end
end
sgtitle('Combustor temperature rise   |   20 to 30 s')
outfig(f,'Relationship.png')
function v=corrcoef2(x,y)
 a=corrcoef(x,y);v=a(1,2);
end
function outfig(f,n)
for ax=findall(f,'Type','axes')',ax.Toolbar.Visible='off';end
exportgraphics(f,n,'Resolution',130)
end
