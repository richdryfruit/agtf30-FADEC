load job33.mat G
A=readtable("Search42.csv");
G=[G;1 1 .685 .5 1;1 1 .685 .525 1;1 1 .685 .575 1;1 1 .685 .6 1;1 1 .50 .55 1;1 1 .40 .55 1];
for g=34:39,save("job"+g+".mat",'G');end
for g=34:39
 for step=1:600,if all(isfile("TR0"+(1:8)+"_RM_"+g+".mat")),break,end;pause(1);end
 a=score42("RM",g);A=[A;a];writetable(A,'Expanded.csv');disp(a)
end
