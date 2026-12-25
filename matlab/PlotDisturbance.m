here=fileparts(mfilename('fullpath'));
load(fullfile(here,'Disturbance.mat'))
m=zeros(3,8);
f=figure('Color','w','Position',[60 60 1050 920]);
tiledlayout(4,1,'TileSpacing','compact')
nexttile;T=traces{1};plot(T.t,[T.before T.fuel],'LineWidth',1.6);legend('Actuator output before loss','Delivered to engine');ylabel('C2 fuel (lbm/s)');title('PLA 60   |   Temporary fuel delivery loss')
for h=1:3
 T=traces{h};t=T.t;e=T.e; a=t>=20&t<35;b=t>=35; base=mean(T.thrust(t>=15&t<20));
 m(h,:)=[max(e(a)) -min(e(b)) trapz(t(a),abs(e(a))) trapz(t(b),abs(e(b))) base-min(T.thrust(a)) max(T.thrust(b))-base mean(e(t>=34&t<35)) mean(e(t>=49))];
end
D=array2table(m,'VariableNames',{'DipRPM','ReboundRPM','LossIAE','RestoreIAE','ThrustDipLbf','ThrustReboundLbf','PreRestoreRPM','EndRPM'},'RowNames',cellstr(ids));
disp(D);writetable(D,fullfile(here,'DisturbanceMetrics.csv'),'WriteRowNames',true)
disp(max(abs(traces{1}.e-traces{3}.e)))
disp(max(abs(traces{1}.thrust-traces{3}.thrust)))
for name=["e","I","thrust"]
 nexttile;hold on
 for h=1:3
 styles={'-','-','--'};plot(t,traces{h}.(name),styles{h},'LineWidth',1.6)
 end
 if name=="e",ylabel('Speed error (rpm)');legend('C2','C2-IS','C2-RM');elseif name=="I",ylabel('Integral (lbm/s)');else,ylabel('Thrust (lbf)');xlabel('Time (s)');end
end
for ax=findall(f,'Type','axes')'
 xlim(ax,[18 50]);grid(ax,'on');xline(ax,20,':','HandleVisibility','off');xline(ax,35,':','HandleVisibility','off')
end
exportgraphics(f,fullfile(here,'Disturbance.png'),'Resolution',135)

