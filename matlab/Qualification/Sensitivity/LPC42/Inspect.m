R=table;ids=["C0","RM"];B=readtable('../BO/Budgets.csv');
for h=1:2
for k=5:7
 for g=1:21
  nm="TR0"+k+"_"+ids(h)+"_"+g+".mat";if g<=9,D=load("../"+nm);else,D=load("../BO/"+nm);end
  T=D.T;[m,i]=min(T.LSM);q=T.t>=15&T.t<20;
  v=[k g m m-B.LPCMin(k) T.t(i) mean(T.LSM(q)) mean(T.LSM(T.t>=45)) T.code(i) T.fuel(i) T.LP(i) T.HP(i) T.p(i) min(T.LSM(T.t>=20&T.t<35)) min(T.LSM(T.t>=35))];
  R=[R;table(ids(h),'VariableNames',{'ID'}) array2table(v,'VariableNames',{'TR','Grid','Minimum','Slack','Time','Before','Tail','Selector','Fuel','LP','HP','Ps3','BeforeRestore','AfterRestore'})];
 end
end
end
writetable(R,'LPC.csv')
a=load('TR05_C0_D1.mat');disp(fieldnames(a.a.act));disp(fieldnames(a.a.eng.Data))
