here=fileparts(mfilename('fullpath'));
P=readtable(fullfile(here,'Performance.csv'),'TextType','string');
flags=table;
for id=unique(P.SourceRun)'
 A=load(fullfile(here,id+".mat"));T=A.T;ix=T.code~=0|T.req~=T.demand;
 if any(ix)
 Q=T(ix,{'t','code','req','demand','e'});Q.SourceRun=repmat(id,height(Q),1);
 flags=[flags;Q];
 end
end
disp(flags);writetable(flags,fullfile(here,'SelectorEvents.csv'))

