M=table;
for j=[1 6 28 54]
 C=load("E"+j+"_1.mat");t=C.T.t;F=C.T.F;levels=[mean(F(t>=18&t<20)) mean(F(t>=38&t<40))];
 for g=1:4
 D=load("B"+j+"_"+g+".mat");T=D.T;
 if g==4,Z=load("E"+j+"_2.mat");assert(max(abs(T.F-Z.T.F))<1e-6),end
 for k=1:2
 u=T(t>=20*k&t<20*k+20,:);w=(u.F-levels(k))/(levels(3-k)-levels(k));
 r=u.t;rt=r(find(w>=.9,1))-r(find(w>=.1,1));if isempty(rt),rt=NaN;end
 x=[j g k D.cond trapz(r,abs(u.e)) rt 100*max(0,max(w)-1) range(u.FF) max(u.ref) nnz(u.code)];
 M=[M;array2table(x,'VariableNames',strsplit('ID Variant Leg Mach Alt dT IAE Time Peak FFspan MaxRef LimitedSamples'))];
 end
 end
end
writetable(M,'Target.csv')
