Metrics
assert(height(A)==108)
C=G(:,1:6);C.Valid=p;C.Beyond=G.Out;
C.IAEratio=G.IAE./A.IAE;C.TimeRatio=G.Time./A.Time;C.PeakChange=G.Peak-A.Peak;
C.LimitChange=G.Limit-A.Limit;
C.FanDelta=G.FanSM-A.FanSM;C.LPCDelta=G.LPCSM-A.LPCSM;C.HPCDelta=G.HPCSM-A.HPCSM;
writetable(C,'Paired.csv');M=table;
for k=0:5
 mask={true(size(p)),G.Leg==1,G.Leg==2,G.Out,~G.Out,~G.Ramp};q=p&mask{k+1};
 M=[M;array2table([k nnz(q) mean(C.IAEratio(q)) mean(C.TimeRatio(q)) mean(A.Peak(q)) mean(G.Peak(q)) nnz(C.PeakChange(q)>1e-9) sum(A.Limit(q)) sum(G.Limit(q))],'VariableNames',strsplit('Subset N J1 J3 C0peak G36peak Higher C0limit G36limit'))];
end
writetable(M,'Groups.csv')
f=figure('Visible','off','Position',[20 20 1350 790]);theme(f,'light');l=tiledlayout(2,3,'TileSpacing','compact');
title(l,'G36 minus C0   |   Directional thrust overshoot (percentage points)');m=max(abs(C.PeakChange)); 
for k=1:2
for d=[-30 0 30]
nexttile;hold on;q=C.dT==d&C.Leg==k;
plot([0 .2 .5 .6 .7 .8 .8 .7 .6 .5 0],[10 10 25 35 40 40 25 2 1 0 0],'Color',[.5 .5 .5])
scatter(C.Mach(q),C.Alt(q)/1000,160,C.PeakChange(q),'filled')
o=q&C.Beyond;scatter(C.Mach(o),C.Alt(o)/1000,200,'ko')
o=q&~p;scatter(C.Mach(o),C.Alt(o)/1000,205,'kx','LineWidth',2)
axis([-.05 .85 -3 43]);grid on;clim([-m m]);colormap(interp1([0 .5 1],[0 .34 .62;.88 .91 .94;.81 .18 .06],linspace(0,1,256)));
lab=["60 to 64","64 to 60"];title(sprintf('PLA %s   |   %+.0f deg F',lab(k),d));xlabel('Mach');ylabel('Altitude (kft)')
end
end
cb=colorbar;cb.Layout.Tile='east';subtitle(l,'Blue = less overshoot     /     Red = more     /     Ring = outside lookup table     /     Cross = comparison failed settling or timing')
exportgraphics(f,'Envelope.png','Resolution',130)
