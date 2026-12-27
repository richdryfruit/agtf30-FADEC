% TP02. Sensor and command history only. Calibration is C1.
metrics=table;
for name=["C1","RM"]
 A=readtable("../Takeoff/"+name+"_history.csv");
 i=find(A.t>=20&A.t<=30);J=[A.T45sen A.Ps3 A.CoreSen A.Demand];
 U=[J(i,:) J(i,:)-J(i-4,:)];Y=[A.T4(i+10) A.T45(i+10)];
 if name=="C1",coef=fitLinear(U,Y);end
 pred=[ones(numel(i),1) U]*coef;
 if name=="RM"
 Q=table(A.t(i+10),Y(:,1),pred(:,1),Y(:,2),pred(:,2),A.T45sen(i),'VariableNames',{'target','T4','T4hat','T45','T45hat','hold'});
 writetable(Q,'SensorForecast.csv')
 end
 metrics=[metrics;table(name,mean(abs(pred-Y)),max(Y-pred),mean(abs(Y(:,2)-A.T45sen(i))),'VariableNames',{'Run','MAE','WorstUnder','SensorHold45'})];
end
writetable(metrics,'SensorMetrics.csv');disp(metrics)
load Identification.mat
% TP03. Candidate held for ten samples. One-sample delayed state.
U=features(D,idx);Y=[D.T4(idx+10) D.T45(idx+10)];
G=fitLinear(U,Y);B=G(:,2)';assert(B(end)>0)
soft=mean(R.T45(R.t>45))+.1*(mean(R.T45(R.t>45))-mean(R.T45(R.t>=15&R.t<20)));
disp(B);disp(soft);xIC=[R.s(1) R.p(1) R.n(1)];save Fit.mat G B soft coef xIC
writetable(D,'Excitation.csv')
Z=table;
for k=1:numel(H)
 T=H{k};j=find(T.candidate>0,1);
 assert(isequal(T{1:j-1,1:end-1},R{1:j-1,:}))
 y=[1 features(T,j)]*G;
 Z=[Z;array2table([T.t(j) T.candidate(j) mean(T.u(j:j+9)) T.fuel(j+10) T.T4(j+10) y(1) T.T45(j+10) y(2) nnz(T.code(j:j+9))],'VariableNames',{'Origin','Candidate','MeanSelected','DeliveredAtTarget','T4','Pred4','T45','Pred45','LimitedSamples'})];
end
disp(Z);writetable(Z,'Branches.csv')
function U=features(T,j)
U=[T.s(j-1) T.p(j-1) T.n(j-1) T.u(j-1) T.u(j-6) T.u(j-11) T.candidate(j)];
end
function G=fitLinear(U,Y)
mu=mean(U);sd=std(U);Z=(U-mu)./sd;C=(Z'*Z+.1*eye(size(Z,2)))\(Z'*(Y-mean(Y)));C=C./sd';G=[mean(Y)-mu*C;C];
end
