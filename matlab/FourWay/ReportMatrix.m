here=fileparts(mfilename('fullpath'));
cases=["Nominal","Delay05","Delay2","Loss05","Loss15","Excess05","Excess10","Clean","Grid62","Grid66","Clean62","Clean66","Down","CleanDown","FastRef","SlowRef"];
ids=["C1","C2","IS","RM"]; allRows=table; ex=table; W=cell(16,4);
for k=1:numel(cases)
 for h=1:4
  actual=cases(k); if k>14 && h<4,actual="Nominal";end
  runID=actual+"_"+ids(h);
  A=load(fullfile(here,runID+".mat"));T=A.T; t=T.t; W{k,h}=T;
  if h>1, assert(isequal(t,W{k,1}.t) && isequal(T.pla,W{k,1}.pla)&&isequal(T.ref,W{k,1}.ref)&&isequal(T.injected,W{k,1}.injected));end
  assert(max(abs(T.pla-interp1([0 20 20.1 50],[A.startPLA A.startPLA A.goalPLA A.goalPLA],t)))<1e-8)
  clean="Clean";if A.goalPLA==60,clean="CleanDown";elseif A.goalPLA~=64,clean="Clean"+string(A.goalPLA);end
  U=load(fullfile(here,clean+"_"+ids(h)+".mat"),'T'); U=U.T;
  pre=t>=15&t<20; post=t>=20; during=t>=A.onset&t<A.onset+15; after=t>=A.onset+15;
  direction=sign(A.goalPLA-A.startPLA);
  b=mean(U.thrust(pre)); c=mean(U.thrust(t>=45)); x=(T.thrust-b)/(c-b);
  J=@(e,q)trapz(t(q),abs(e(q)));
  D=table(cases(k),ids(h),runID,A.startPLA,A.goalPLA,A.onset,A.loss,A.RefTau,'VariableNames',{'Case','Controller','SourceRun','StartPLA','EndPLA','Onset_s','Loss_lbm_s','Tau_s'});
  if h~=4,D.Tau_s=NaN;end
  D.IAE=J(T.e,post);D.PulseIAE=J(T.e,during);D.RecoveryIAE=J(T.e,after);
  D.PeakErrorRPM=max(abs(T.e(post))); D.FinalRPMError=mean(T.e(t>=45));
  D.InitialThrust=b; D.CleanFinalThrust=c;
  D.OvershootPct=100*max(0,max(x(t>=20&t<A.onset+15))-1);
  D.RestorePeakRPM=max(abs(T.e(after)));D.SelectorSamples=nnz(T.code~=0|T.req~=T.demand);
  D.FuelMass_lbm=trapz(t(post),T.fuel(post));
  for win=["Full","Post","Pulse","Recovery"]
   switch win
    case "Full",ix=1:numel(t);
    case "Post",ix=find(post);
    case "Pulse",ix=find(during);
    case "Recovery",ix=find(after);
   end
   E=D(:,1:4);E.Window=win;E.First_s=t(ix(1));E.Last_s=t(ix(end));
   for j=1:8
    key=A.keys{j};v=T.(key);
    if j<=5,[val,ii]=max(v(ix));else,[val,ii]=min(v(ix));end
    E.(key)=val;E.([key '_s'])=t(ix(ii));
    if win=="Post",D.(key)=val;end
   end
   ex=[ex;E];
  end
  allRows=[allRows;D];
 end
end
assert(numel(unique(allRows.SourceRun))==58)
assert(~isequal(W{15,4}.command,W{1,4}.command)&&~isequal(W{16,4}.command,W{1,4}.command))
writetable(allRows,fullfile(here,'Performance.csv'));writetable(ex,fullfile(here,'Extrema.csv'));
disp(allRows(:,{'Case','Controller','IAE','OvershootPct','SelectorSamples'}))
labels=["10% loss","Delay 0.5 s","Delay 2 s","5% loss","15% loss","5% excess","10% excess","No loss","PLA 62","PLA 66","Clean 62","Clean 66","64 to 60","Clean down","Fast RM","Slow RM"];
cs=[.43 .20 .64;0.12 .33 .65;.84 .36 .07;0 .52 .40];
f=figure('Color','w','Position',[20 20 1150 860]);tiledlayout(2,3,'TileSpacing','compact')
for k=[3 5 7 13 9 15]
 nexttile;hold on
 for h=1:4
  R=W{k,h};plot(R.t,R.e,'Color',cs(h,:),'LineWidth',1.4)
 end
 title(labels(k));grid on;xlim([19.5 44]);ylabel('Speed error (rpm)');xlabel('Time (s)')
 s=allRows.Onset_s(4*k);xline(s,':','HandleVisibility','off');xline(s+15,':','HandleVisibility','off');
 if k==3,legend('C1','C2','IS','RM');end
end
sgtitle('Corrected fan-speed error   |   Dotted lines mark fuel disturbance edges')
for ax=findall(f,'Type','axes')', ax.Toolbar.Visible='off';end; exportgraphics(f,fullfile(here,'Traces.png'),'Resolution',125)
g=figure('Color','w','Position',[40 40 1100 790]);tiledlayout(1,2)
for key=["IAE","OvershootPct"]
 nexttile;z=reshape(allRows.(key),4,[])';bars=barh(z);
 for j=1:4,bars(j).FaceColor=cs(j,:);end
 set(gca,'YTick',1:16,'YTickLabel',labels,'YDir','reverse');grid on;ylim([.4 16.6])
 if key=="IAE",title('Tracking error from 20 s (rpm s)');else,title('Directional thrust overshoot before removal (%)');end
 legend('C1','C2','IS','RM','Location','southoutside','Orientation','horizontal')
end
for ax=findall(g,'Type','axes')', ax.Toolbar.Visible='off';end; exportgraphics(g,fullfile(here,'Matrix.png'),'Resolution',125)
WriteExplorer(W,allRows,ex,labels,here)
CheckSelector

PairedAnalysis
