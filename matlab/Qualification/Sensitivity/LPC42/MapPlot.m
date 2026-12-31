ids=["C0","RM"];cl=[.08 .32 .6;.82 .29 .06];M=table;
f=figure('Visible','off','Position',[30 30 1350 1180]);theme(f,'light');tl=tiledlayout(4,3,'TileSpacing','compact','Padding','compact');
title(tl,'LPC margin   |   Sea-level static training cases');subtitle(tl,'C0 in blue   ·   C2-RM in orange   ·   Dots mark minimum LPC margin   ·   Time relative to command or fuel loss')
for k=5:7
 for h=1:2
  D=load("TR0"+k+"_"+ids(h)+"_D1.mat");T=D.T;t=T.t-20;L=D.a.eng.Data.LPC_Data;
  pr=L.PR.Data(:);spr=L.SurgePR.Data(:);flow=L.Wcin.Data(:);vb=D.a.act.VBVact.Data(:);[~,i]=min(T.LSM);pre=T.t>=15&T.t<20;
  vals=[k t(i) T.LSM(i) mean(flow(pre)) flow(i) mean(pr(pre)) pr(i) mean(spr(pre)) spr(i) mean(T.LP(pre)) T.LP(i) mean(T.fuel(pre)) T.fuel(i) max(vb(t>=0&t<6)) max(abs(L.SMMap.Data(:)-T.LSM))];
  M=[M;table(ids(h),'VariableNames',{'ID'}) array2table(vals,'VariableNames',{'TR','Time','LPC','FlowBefore','FlowAt','PRBefore','PRAt','SPRBefore','SPRAt','LPBefore','LPAt','FuelBefore','FuelAt','VBVPeak','SMChannelDiff'})];
  fields={T.LSM,T.fuel,T.LP,vb};yl=["LPC margin (%)","Delivered fuel (lbm/s)","LP shaft (rpm)","VBV position"];
  for j=1:4
   nexttile(tl,3*(j-1)+k-4);hold on;grid on;y=fields{j};plot(t,y,'Color',cl(h,:),'LineWidth',1.6,'LineStyle',pick(h));scatter(t(i),y(i),42,cl(h,:),'filled');xlim([-.2 6]);ylabel(yl(j));if j==1,title("TR0"+k);end
   if j==4,xlabel('Time (s)');end
  end
 end
end
writetable(M,'Map.csv');exportgraphics(f,'LPC.png','Resolution',135);close(f)
C=readtable('Resolution.csv');f=figure('Visible','off','Position',[30 30 1040 470]);theme(f,'light');
bar([C.Min2-C.Min1 C.Min4-C.Min1]);grid on;xticklabels(string(C.ID)+"  TR0"+C.TR);ylabel('Change in minimum (percentage points)');legend('7.5 ms','3.75 ms','Location','northwest');title('LPC minimum relative to 15 ms run');yline(0,'HandleVisibility','off');exportgraphics(f,'Steps.png','Resolution',140);close(f)
function ls=pick(h),ls='-';if h==2,ls='--';end,end
