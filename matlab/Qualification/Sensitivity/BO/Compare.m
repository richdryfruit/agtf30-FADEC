A=readtable('Candidates.csv','TextType','string');R=readtable('Assessment.csv','TextType','string');
ids=["C0","RM"];names=["C0","C2-RM"];v=A{:,{'J1','J2','J3'}};
A.Front=false(height(A),1);A.Pooled=A.Front;A.Relaxed=A.Front;A.WorstCase=strings(height(A),1);A.Component=A.WorstCase;
s=["Fan","LPC","HPC"];logs=table;C=table;
for h=1:2
 a=readtable(ids(h)+"_search.csv");q=A.ID==names(h);keys={'P','I','J1','J2','J3','MinSlack','Pass'};
 assert(max(abs(a{:,keys}-A{q,keys}),[],'all')<1e-8)
 for g=10:21
 D=load(ids(h)+"_"+g+"_job.mat");
 logs=[logs;table(names(h),g,'VariableNames',{'ID','Grid'}) array2table([D.G(g,:) D.meta],'VariableNames',{'P','I','wIAE','wOS','wTime','Radius','ModelPf','Acquisition'})];
 end
 for epsSM=[1e-9 .00001 .001 .01 .05 .1]
 ok=q&A.MinSlack>=-epsSM&logical(aOther(A));
 f=front(v,ok);
 C=[C;table(names(h),epsSM,nnz(ok),nnz(f),strjoin(A.Key(f),', '),'VariableNames',{'ID','Tolerance','Passing','Nondominated','Keys'})];
 if epsSM==1e-9,A.Front=A.Front|f;end
 end
 A.Relaxed=A.Relaxed|front(v,q&logical(aOther(A)));
end
A.Pooled=front(v,logical(A.Pass));
for i=1:height(A)
 r=R(R.Key==A.Key(i),:);[~,ii]=min(r{:,{'Reserve_1','Reserve_2','Reserve_3'}},[],'all');[k,j]=ind2sub([8 3],ii);
 A.WorstCase(i)=r.Case(k);A.Component(i)=s(j);
end
writetable(logs,'Acquisition.csv');writetable(C,'ToleranceAudit.csv');writetable(A,'Results.csv');writetable(A(A.Front,:),'Fronts.csv');
function ok=aOther(A)
ok=[readtable('C0_search.csv').Other;readtable('RM_search.csv').Other];
end
function f=front(y,ok)
f=ok;
for j=find(ok)'
 d=y(ok,:)-y(j,:);f(j)=~any(all(d<=1e-10,2)&any(d< -1e-10,2));
end
end
