V=table;
for i=1:10
 D=load("A"+i+"_4.mat");T=D.T;
 q=T.cmd;h=57.1;s=T.e-q.^3./(h^2+q.^2);
 x=T.ref-q;dx=diff(x)-(1-exp(-.015/.685))*q(1:end-1);
 err=[i max(abs(T.e-T.res-q)) max(abs(s-T.weighted)) max(abs(dx)) max(abs(q.*T.weight)) max(abs(T.req-T.FF-T.P-T.I))];
 V=[V;array2table(err,'VariableNames',{'VA','ErrorSplit','WeightedIdentity','StateUpdate','PeakWeightedCommand','FuelBalance'})];
end
writetable(V,'ProofChecks.csv')
