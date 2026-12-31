A=readtable('Comparison.csv','TextType','string');R=readtable('Assessment.csv','TextType','string');
f=figure('Visible','off','Position',[30 30 1270 760]);theme(f,'light');tl=tiledlayout(2,3,'TileSpacing','compact','Padding','compact');
title(tl,'Isolating the effect of feedforward   |   Original gains and reference model')
sel=ismember(A.Grid,[22 23 34 35 36 37])|A.Key=="C2-RM-G01";U=sortrows(A(sel,:),'FF');writetable(U,'Blend.csv')
labs=["Tracking IAE / C0","Thrust response time / C0","Mean overshoot (%)","Protection duration (s)","Fuel gap area (lbm)","Worst overshoot (%)"];
fields=["J1","J3","J2","LimitSec","GapArea","PeakOS"];
for j=1:6
 nexttile;hold on;grid on
 v=U.(fields(j));plot(U.FF,v,'-o','Color',[.02 .41 .44],'LineWidth',1.6);yline(A.(fields(j))(1),'--','C0','LabelHorizontalAlignment','left');xlabel('Feedforward fraction');title(labs(j));axis padded
end
exportgraphics(f,'Blend.png','Resolution',135);close(f)
f=figure('Visible','off','Position',[30 30 1290 690]);theme(f,'light');tl=tiledlayout(2,3,'TileSpacing','compact','Padding','compact');title(tl,'Thrust (lbf)   |   C0 blue, C2-RM orange, G36 green');co=[.08 .32 .6;.85 .33 .08;.02 .49 .38];
for k=[2 4 5 6 7 8]
 nexttile;hold on;grid on;tag="TR0"+k;title(tag);
 for j=1:3
  files=["../"+tag+"_C0_1.mat" "../"+tag+"_RM_1.mat" tag+"_RM_36.mat"];
  D=load(files(j));plot(D.T.t-20,D.T.F,'Color',co(j,:),'LineWidth',1.5)
 end
 if k>=7,xlim([-.2 25]);else,xlim([-.2 8]);end
 xlabel('Time from command (s)')
end
exportgraphics(f,'G36.png','Resolution',135);close(f)
