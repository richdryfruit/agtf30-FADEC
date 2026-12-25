src=[getenv('AGTF30_ROOT') filesep];
A=load([src 'NASA_Baseline.mat']); B=load([src 'C1_ClosedLoop.mat']);
disp(setxor(fieldnames(A),fieldnames(B)))
d=B.PI_Difference;fprintf('PI n %d finite %d nonzero %d max %.16g rms %.16g aligned %d\n',numel(d.Data),all(isfinite(d.Data(:))),nnz(d.Data),max(abs(d.Data(:))),sqrt(mean(d.Data(:).^2)),isequal(d.Time,B.out_Dyn.eng.Perf.Fnet.Time))
fprintf('config equal %d\n',isequaln(A.MWS.In,B.MWS.In))
n=0;
for k=string(fieldnames(A))'
if startsWith(k,'out_'), n=n+check(A.(k),B.(k),k);end
end
disp(n)
for r={A,B}
s=r{1}; a=s.out_Dyn.eng.Perf.Fnet;t=a.Time(:);y=a.Data(:);b=mean(y(t>=15&t<20));c=mean(y(t>=45));z=(y-b)/(c-b);
i=find(t>=20&z>=.1,1);j=find(t>=20&z>=.9,1);h=find(t>=20&abs(z-1)>.02,1,'last')+1;
fprintf('n %d end %.12g final %.15g rise %.12g settling %.12g\n',numel(t),t(end),c,t(j)-t(i),t(h)-20)
for v={s.out_S45.Tt,s.out_FANmp.Nmech,s.out_Dyn.eng.SM.SMHPC,s.out_Dyn.eng.SM.SMLPC,s.out_Dyn.eng.SM.SMFan}
a=v{1};fprintf('%.15g %.15g\n',min(a.Data(:)),max(a.Data(:)))
end
end
function n=check(a,b,path)
n=0;
if isa(a,'timeseries')
n=1;
if ~isequal(a.Time,b.Time)||~isequaln(a.Data,b.Data),disp("Mismatch "+path);end
if isnumeric(a.Data)&&any(~isfinite(a.Data(:))),disp("Nonfinite "+path);end
elseif isstruct(a)&&isscalar(a)
assert(isempty(setxor(fieldnames(a),fieldnames(b))))
for f=string(fieldnames(a))', n=n+check(a.(f),b.(f),path+"."+f);end
end
end

