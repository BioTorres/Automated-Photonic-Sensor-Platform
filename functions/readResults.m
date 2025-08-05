function readResults(dataString, correctOutliers)
%input: assay results
%   This function reads properly an experiment result and shows the graph
arguments
    dataString = ""
    correctOutliers = false
end

if dataString == ""
    list = dir('*.mat');
    dataString = list(1).name;
end
data = importdata(dataString);

if correctOutliers == true
    for sample = 1:size(data.results,1)
        while correctOutliers == true
            [~,time_pos] = findpeaks(data.results(sample,:),data.assayTime,"MinPeakProminence",0.2,'MaxPeakWidth',2*median(diff(data.assayTime)));
            [~,time_neg] = findpeaks(-data.results(sample,:),data.assayTime,"MinPeakProminence",0.2,'MaxPeakWidth',2*median(diff(data.assayTime)));
            time = [time_pos,time_neg];
            if isempty(time), break; end
            data_to_change = find(ismember(data.assayTime,time));
            data.results(sample,data_to_change) = mean([data.results(sample,data_to_change - 1); data.results(sample,data_to_change + 1)]);
        end
    end
end

figure
plot(data.assayTime,data.results,'-o')
legend(data.labels)
hold on

if isfield(data,'highlights') == 1
    xline(cell2mat(data.highlights(2,:)),'--k',data.highlights(1,:),'HandleVisibility','off')
end

xlabel('Time (min)')
ylabel('Spectrum shift (nm)')
title('Peak tracking results')
grid on
hold off

end