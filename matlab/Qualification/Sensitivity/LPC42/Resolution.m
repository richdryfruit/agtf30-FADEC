ids=["C0","RM"];C=table;
for h=1:2
for k=5:7
 prefix="TR0"+k+"_"+ids(h)+"_";B=load("../"+prefix+"1.mat");D=load(prefix+"D1.mat");T=D.T;
 [m,i]=min(T.LSM);vb=D.a.act.VBVact.Data(:);vc=D.a.cntrl.VBVdmd.Data(:);
 pre=T.t>=15&T.t<20;last=T.t>=45;
 vals=[max(abs(T.LSM-B.T.LSM)) mean(vb(pre)) vb(i) vc(i) mean(vb(last)) mean(T.LP(pre)) T.LP(i) mean(T.LP(last))];
 for j=[1 2 4]
  file=prefix+"S"+j+".mat";v=nan(1,4);
  if isfile(file)
   L=load(file,'T');[M,z]=min(L.T.LSM);v=[median(diff(L.T.t)) M L.T.t(z) max(abs(interp1(L.T.t,L.T.LSM,T.t,'linear','extrap')-T.LSM))];
  end
  vals=[vals v];
 end
 C=[C;table(ids(h),k,'VariableNames',{'ID','TR'}) array2table(vals,'VariableNames',{'ReplayMax','VBVpre','VBVatMin','CommandAtMin','VBVend','LPpre','LPatMin','LPend','dt1','Min1','Time1','Drift1','dt2','Min2','Time2','Drift2','dt4','Min4','Time4','Drift4'})];
end
end
writetable(C,'Resolution.csv');disp(fieldnames(D.a.eng.Data.LPC_Data))
