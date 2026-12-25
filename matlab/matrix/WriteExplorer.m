function WriteExplorer(W,D,E,labels,here)
data=struct;
data.labels=labels;data.rows=table2struct(D);data.extrema=table2struct(E);
fields={'e','thrust','fuel','I','T4','T45','FanRPM','HPRPM','LPRPM','FanSM','LPCSM','HPCSM'};
data.t=W{1}.t(1:3:end);
data.series=cell(16,3);
for k=1:16
 for h=1:3
  data.series{k,h}=round(W{k,h}{1:3:end,fields},6);
 end
end
html=fileread(fullfile(here,'ExplorerTemplate.html'));
fid=fopen(fullfile(here,'Explore.html'),'w','n','UTF-8');
fprintf(fid,'%s',strrep(html,'__DATA__',jsonencode(data)));fclose(fid);
end

