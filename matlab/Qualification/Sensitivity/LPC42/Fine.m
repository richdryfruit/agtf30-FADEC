V=table;
for k=5:7
 tag="TR0"+k;C=load(tag+"_C0_S4.mat",'T');D=load(tag+"_RM_S4.mat",'T');F=readtable('../Protection/Budgets.csv');
 for g=[22 24 36]
 Z=load(tag+"_RM_Fine"+g+".mat",'T');A=load(tag+"_RM_"+g+".mat",'T');
 assert(abs(median(diff(Z.T.t))-.00375)<1e-9)
 v=[k g min(A.T.LSM) min(Z.T.LSM) min(A.T.LSM)-F.LPCMin(k) min(Z.T.LSM)-min([C.T.LSM;D.T.LSM])];
 V=[V;array2table(v,'VariableNames',{'TR','Grid','Coarse','Fine','CoarseSlack','FineSlack'})];
 end
end
writetable(V,'Fine.csv')
