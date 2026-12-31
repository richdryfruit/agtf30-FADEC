function [p,meta]=choose(A,h,g)
rng(4100+h*100+g)
X=A{:,{'P','I'}};Y=A{:,{'J1','J2','J3'}};ok=logical(A.Pass);
w=[.15 .7 .15;.45 .1 .45;.34 .33 .33;.1 .8 .1;.6 .2 .2;.2 .2 .6];
w=w(mod(g-10,6)+1,:);
y=(Y-min(Y))./max(range(Y),[.02 .1 .02]).*w;
loss=max(y,[],2)+.05*sum(y,2);
% search global domain and progressively finer neighborhoods of feasible designs
rad=[.2 .08 3.0 .025 .008 .002 .0005 .06 .0001 .00002 .000005 .000001];
r=rad(g-9);
Q=.2+3.8*rand(3000,2);
if r<1
 F=X(ok,:);u=rand(6000,2)*2-1;u(1:1000,1)=0;u(1001:2000,2)=0;
 Q=F(randi(size(F,1),6000,1),:)+r*u;
end
Q=round(Q,9);Q=Q(all(Q>=.2&Q<=4,2)&min(pdist2(Q,X),[],2)>r*.025,:);
% Matérn 5/2 fixed local length for objective and log constraint GPs
scale=max(.000005,min(.28,1.4*r));
K=@(d)(1+sqrt(5)*d+5*d.^2/3).*exp(-sqrt(5)*d);
L=chol(K(pdist2(X,X)/scale)+1e-9*eye(height(A)),'lower');
H=L\K(pdist2(X,Q)/scale);sigma=sqrt(max(1e-14,1-sum(H.^2,1)'));
s=A.MinSlack+1e-9;s(~logical(A.Other))=-1;
V=[loss,-sign(s).*log1p(abs(s)/1e-9)];
mu=mean(V)+H'*(L\(V-mean(V)));sd=sigma*max(std(V),[.02 .2]);
b=min(loss(ok))-mu(:,1);z=b./sd(:,1);ei=b.*normcdf(z)+sd(:,1).*normpdf(z);
pf=normcdf(-mu(:,2)./sd(:,2));acq=pf.*(ei+.005*sd(:,1));
[~,i]=max(acq);p=Q(i,:);meta=[w r pf(i) acq(i)];
end
