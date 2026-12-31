anchor=pwd;
for indexR=[22 23 40 41]
 cd(anchor)
 for waitR=1:180
 if isfile("fail"+indexR+".txt")||isfile("E"+indexR+"_2.mat"),break,end
 pause(2);
 end
 if isfile("fail"+indexR+".txt"),retryCases=indexR;Ramp;end
end
