B=readtable('Reference/Reference.csv','TextType','string');R=table;
f=figure('Visible','off','Position',[10 10 1330 800]);theme(f,'light');l=tiledlayout(2,3,'TileSpacing','compact');title(l,'Does the fuel disturbance coincide with the throttle change?')
for c=1:2
 k=[8 10];b=B(B.Case=="VA"+compose("%02d",k(c))&B.ID=="C0",:);
 span=b.Target-b.Initial;
 for m=1:3
 idx=[10+c k(c) 12+c];i=idx(m);
 nexttile;hold on
 for g=1:4
 D=load("A"+i+"_"+g+".mat");T=D.T;Z=load("A"+(10+c)+"_"+g+".mat");assert(isequal(T.ref,Z.T.ref))
 t=T.t-20;w=(T.F-b.Initial)/span;inc=(T.F-Z.T.F)/span;
 on=D.onset-20;sel=t>=on&t<on+15;at=find(sel);
 [pk,ix]=max(w(sel));p=at(ix);off=t>=on+15;
 n=find(t>=.105,1);
 z=[c m g D.loss on max(0,pk-1)*100 t(p) 100*max(inc(sel)) 100*inc(p) max(0,1-min(w(off)))*100 nnz(T.code(sel)) T.FF(n)-T.FF(1) T.P(n) T.I(n) T.req(n)-T.req(find(t<0,1,'last')) T.cmd(n) T.weight(n) max(abs(T.cmd(sel))) max(abs(T.res(sel))) min(T.LSM) max(T.T45)];
 R=[R;array2table(z,'VariableNames',strsplit('Direction Mode Variant Loss Onset Peak At PeakIncrement IncrementAtPeak ReverseAfterRelease LimitedSamples FFstep P I RequestStep Q Weight MaxQ MaxResidual MinLPC MaxT45'))];
 plot(t,100*w,'LineWidth',1.5)
 end
 yline(100,'k:');if m>1,xline(on,'k--');xline(on+15,'k--');end
 xlim([-.25 27]);grid on;xlabel('Seconds from PLA change');ylabel('Thrust progress (%)')
 tit=["60 to 64","64 to 60"];nm=["Clean","Simultaneous","5 s delay"];title(tit(c)+"  |  "+nm(m));if c==1&&m==1,legend('Neither','FF only','Weight only','G36','Location','southeast');end
 end
end
writetable(R,'Pulses.csv');exportgraphics(f,'Disturbance.png','Resolution',135)

