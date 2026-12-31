% Which candidates survive if a metric is dropped? All metrics minimized.
A=readtable('Grid.csv','TextType','string');A.Full=false(height(A),1);A.NoTime=A.Full;A.NoIAE=A.Full;
for id=["C0","C2-RM"]
 k=find(A.ID==id);V=round(A{k,{'J1','J2','J3'}},10);
 for i=1:numel(k)
  d=V-V(i,:);
  A.Full(k(i))=~any(all(d<=0,2)&any(d<0,2));
  A.NoTime(k(i))=~any(all(d(:,1:2)<=0,2)&any(d(:,1:2)<0,2));
  A.NoIAE(k(i))=~any(all(d(:,2:3)<=0,2)&any(d(:,2:3)<0,2));
 end
end
writetable(A,'Fronts.csv')
