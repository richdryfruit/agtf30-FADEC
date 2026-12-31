S=readtable('../Protection/Candidates.csv','TextType','string');ids=["C0","RM"];names=["C0","C2-RM"];
for h=1:2
 a=S(S.ID==names(h),:);assert(height(a)==9&&nnz(a.Pass)==1)
 a.Other=ones(9,1);A{h}=a(:,{'P','I','J1','J2','J3','MinSlack','Pass','Other'});
end
while true
 for h=1:2
 g=height(A{h})+1;if g>21,continue,end
 job=ids(h)+"_"+g+"_job.mat";
 if ~isfile(job)
 [p,meta]=choose(A{h},h,g);G=[A{h}{:,1:2};p];save('job.mat','G','meta');movefile('job.mat',job);disp([h g p])
 end
 if all(isfile("TR0"+(1:8)+"_"+ids(h)+"_"+g+".mat"))
 row=scoreBO(ids(h),g);A{h}=[A{h};row];writetable(A{h},ids(h)+"_search.csv")
 end
 end
 if all(cellfun(@height,A)==21),break,end
 pause(.6)
end
