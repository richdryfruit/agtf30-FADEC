for iter=1:300
 if numel(dir('A*_*.mat'))>=40&&numel(dir('B*_*.mat'))==16,break,end
 pause(2)
end
Effect
Spot
VerifyMath
disp('Finished analysis')
