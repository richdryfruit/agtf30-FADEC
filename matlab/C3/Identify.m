load('../FourWay/Start60.mat','initial');MWS=initial;save Trim.mat MWS
InitC3
mdl='AGTF30_C2_RM';load_system(mdl)
sys=[mdl '/Control System/Fuel Flow Demand Calculation'];
r=sim(mdl,'ReturnWorkspaceOutputs','on');R=traceC3(r);writetable(R,'Baseline.csv')
disp([R.req(1300) max(R.req) R.T45(1300) max(R.T45) R.T45(end)])
delete_line(sys,'Wf Controller/1','Limit Select/1')
add_block('simulink/Sources/From Workspace',[sys '/Candidate'],'VariableName','pulse','Interpolate','off','OutputAfterFinalValue','Holding final value','SampleTime','0.015')
add_block('simulink/Signal Routing/Switch',[sys '/Test'],'Criteria','u2 > Threshold','Threshold','0')
add_line(sys,'Candidate/1','Test/1');add_line(sys,'Candidate/1','Test/2');add_line(sys,'Wf Controller/1','Test/3');add_line(sys,'Test/1','Limit Select/1')
rng(19); t=R.t; q=zeros(size(t)); A=find(t>=10,1); idx=A:10:numel(t)-11;
for j=idx,q(j:j+9)=.74+.29*rand;end
H={};for k=0:9
 if k>0
 q=zeros(size(t));j=find(t>=20,1)+20*floor((k-1)/3);q(j:j+9)=[1]* (.81+.075*mod(k-1,3));
 end
 pulse=[t-1e-7 q];disp(k)
 r=sim(mdl,'ReturnWorkspaceOutputs','on','StopTime',num2str(50-27*(k>0)));T=traceC3(r);T.candidate=q(1:height(T));
 if k==0,D=T;else,H{k}=T;assert(isequal(T{1:j-1,1:end-1},R{1:j-1,:}));end
 save Identification.mat R D idx H
end
close_system(mdl,0)
