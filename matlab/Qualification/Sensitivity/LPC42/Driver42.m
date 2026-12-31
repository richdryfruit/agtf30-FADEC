A=readtable('../BO/Results.csv','TextType','string');A=A(A.ID=="C2-RM",:);
R=readtable('../BO/Assessment.csv','TextType','string');L=zeros(21,1);
for j=1:21,L(j)=min(R.LPCMin(R.Key==A.Key(j)));end
A.Tau=.685*ones(21,1);A.FF=ones(21,1);A.Residual=A.FF;A.Other=A.FF;A.LPC=L;
A=A(:,{'P','I','Tau','FF','Residual','J1','J2','J3','MinSlack','Pass','Other','LPC'});
seeds=[1 1 .685 .55 1;1 1 .685 .25 1;1 1 .35 .65 .8;1 .9 .95 .45 1.1];
for g=22:33
 file="job"+g+".mat";
 if ~isfile(file)
 if g<=25,p=seeds(g-21,:);meta=[];else,[p,meta]=propose(A,g);end
 G=[A{:,1:5};p];save('pending.mat','G','meta');movefile('pending.mat',file);disp([g p])
 end
 for step=1:900,if all(isfile("TR0"+(1:8)+"_RM_"+g+".mat")),break,end;pause(1);end
 a=score42("RM",g);A=[A;a];writetable(A,'Search42.csv');disp(a)
end
function [p,meta]=propose(A,g)
rng(34200+g);lo=[.75 .75 .25 .1 .65];hi=[1.35 1.2 1.15 1 1.3];
X=(A{:,1:5}-lo)./(hi-lo);Q=rand(12000,5);
Q(1:2000,[1 2 5])=X(ones(2000,1),[1 2 5]);
Q(2001:4000,[1 2 3 5])=X(ones(2000,1),[1 2 3 5]);
Q=Q(min(pdist2(Q,X),[],2)>.025,:);
Y=A{:,6:8}./[1 3.29804968987113 1];
W=[1 1 1;1 .75 1;1 .5 1;1 .35 1;1 1 1;.75 1 1;1 .65 1;1 1 1];w=W(g-25,:);
loss=max(Y.*w,[],2)+.05*sum(Y.*w,2);
K=@(x)(1+sqrt(5)*x+5*x.^2/3).*exp(-sqrt(5)*x);
L=chol(K(pdist2(X,X)/.62)+1e-7*eye(height(A)),'lower');
H=L\K(pdist2(X,Q)/.62);sigma=sqrt(max(1e-14,1-sum(H.^2,1)'));
V=[loss A.LPC-10 asinh(A.MinSlack/.01)];V(~logical(A.Other),2)=-1;
mu=mean(V)+H'*(L\(V-mean(V)));sd=sigma*max(std(V),[.02 .05 .02]);
ok=A.Other>0&A.LPC>=10;
b=min(loss(ok))-mu(:,1);z=b./sd(:,1);ei=b.*normcdf(z)+sd(:,1).*normpdf(z);
pf=normcdf(mu(:,2)./sd(:,2));preserve=normcdf(mu(:,3)./sd(:,3));
acq=pf.*(ei+.01*sd(:,1)).*(.35+.65*preserve);
[~,i]=max(acq);p=round(lo+Q(i,:).*(hi-lo),7);meta=[w pf(i) preserve(i) acq(i)];
end
