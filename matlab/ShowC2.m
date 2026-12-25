a=r.out_Dyn;
s=r.logsout.get('SpeedError').Values;
t=s.Time(:); e=s.Data(:);
F=r.C2_FF.Data(:); P=r.C2_P.Data(:); I=r.C2_I.Data(:);
u=r.C2_Request.Data(:); y=a.eng.Perf.Fnet.Data(:);
assert(isequal(t,r.C2_FF.Time(:),r.C2_P.Time(:),r.C2_I.Time(:),r.C2_Request.Time(:),a.eng.Perf.Fnet.Time(:),results.C2.Time_s))
b=mean(y(t>=15&t<20)); c=mean(y(t>=45)); [pk,j]=max(y);
k=find(t>=20.1&e<=0,1); [~,m]=max(I);
T=table(t,F,P,I,u,e,y);
format long g
disp(T([find(t<20,1,'last') find(t>=20.1,1) m find(t>20&y>=c,1) k j end],:))
disp([b c pk 100*(pk-c)/(c-b) max(abs(u-(F+(P+I)))) max(abs(y-results.C2.Thrust_lbf))])
writetable(T,fullfile(dest,'C2terms.csv'))

