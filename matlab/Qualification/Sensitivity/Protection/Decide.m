R=readtable('Measured.csv','TextType','string');E=readtable('Events.csv','TextType','string');A=readtable('../Grid.csv','TextType','string');
R.Key=R.ID+"-G"+compose("%02d",R.Grid);A.Key=A.ID+"-G"+compose("%02d",A.Grid);
S=["FanMin","LPCMin","HPCMin"];P=["LimitedSeconds","GapArea","PeakGap","Switches"];
R.Reserve=zeros(height(R),3);R.Excess=zeros(height(R),4);A.MinSlack=zeros(height(A),1);A.Pass=false(height(A),1);A.Flags=A.MinSlack;A.Matched=A.MinSlack;A.MaxRecovery=A.MinSlack;B=table;R.Witness=strings(height(R),1);
for k=1:8
 tag="TR0"+k;sel=R.Case==tag;base=sel&R.Grid==1;
 floors=min(R{base,S},[],1);cap=max(R{base,P},[],1);
 B=[B;table(tag,'VariableNames',{'Case'}) array2table([floors cap],'VariableNames',cellstr([S P]))];
 R.Reserve(sel,:)=R{sel,S}-floors;
 R.Excess(sel,:)=max(0,R{sel,P}-cap);
end
R.Physical=R.Hot<=2414&R.Speed1<=2300&R.Speed3<=22500&R.LowP>=120&R.HighP<=790&all(R{:,S}>0,2);
R.Functional=R.TailN<=.02&R.TailF<=.02&R.TailLimited==0&(R.Case=="TR07"|isfinite(R.Time)&R.Time>0);
R.Slack=min(R.Reserve,[],2);
R.Pass=R.Physical&R.Functional&R.Slack>=-1e-9;
R.Over=any(R.Excess>1e-10,2);
for i=find(R.LimitedSeconds>0)'
 sel=R.Case==R.Case(i)&R.Pass;
 if R.Case(i)=="TR07",F="IAE";else,F=["IAE","Time","Overshoot"];end
 d=R{:,P}-R{i,P};f=R{:,F}-R{i,F};
 ok=sel&all(f<=1e-10,2)&all(d<=1e-10,2)&any(d< -1e-10,2);
 R.Witness(i)=strjoin(R.Key(ok),' | ');
end
R.Avoidable=R.Pass&R.Witness~="";
for i=1:height(A)
 q=R.Key==A.Key(i);assert(nnz(q)==8)
 A.MinSlack(i)=min(R.Slack(q));A.Pass(i)=all(R.Pass(q));A.Flags(i)=nnz(R.Over(q));A.Matched(i)=nnz(R.Avoidable(q));A.MaxRecovery(i)=max(R.Recovery(q));
end
A.BeatsC0=A.J1<1&A.J2<A.J2(1)&A.J3<1;
A.Class=repmat("D",height(A),1);A.Class(A.Pass)="A";A.Class(A.Pass&A.Flags>0)="B";A.Class(A.Pass&A.Matched>0)="C";
A.Finalist=A.Pass&A.BeatsC0&A.Matched==0&A.Flags==0;
writetable(B,'Budgets.csv');writetable(A,'Candidates.csv');writetable(R,'Assessment.csv')
