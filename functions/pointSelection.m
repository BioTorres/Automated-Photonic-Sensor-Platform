function [points] = pointSelection(cuantificationParam, sweepLength, points)
%point selection function: select the best points according to a sweep
%parameter returned by spectrumSweep. Function returning an array of
%locations (units number of steps) where samples stand along the motor axis

% INPUTS:: previousLocation: (vector of points we want to impose) null if we got no points,
% sweepLength: length (in steps) of the sweep made previously with
% spectrumSweep (same input), cuantificationParameter: one of the output
% of the function spectrumSweep
% 
% OUTPUTS:: The return of the function meant to be: either an array of locations
% (with the selection finished) and the current points array (previous points or
% to be confirmed) empty, or the locations array empty and the current
% points selected saved in the points array for the future 

steps = 0 : sweepLength/(length(cuantificationParam)-1) : sweepLength;
if points == 0
    points = [];
end

figure
plot(steps, 100*cuantificationParam)

if ~isempty(points) %we are resuming the function
    hold on
    plotPoints = plot([points' points']', ylim);
end

title('Selección de puntos de medida')
xlabel('Desplazamiento (nº pasos)')
ylabel('Parámetro seleccionado')
ytickformat('percentage')
grid on

nSamples = length(points);
%Left button add a new sampling point, right button deletes last
finishedSelection = false;

while finishedSelection == false
    try
        [x, ~, button] = ginput(1);
        if isempty(button)
            button = 0;
        end
    catch
        %disp('Sampling points selection in process. Can be resumed');
        %locations = [];
        break;
    end

    switch button
        case 1 %left button: add point
            hold on
            nSamples = nSamples + 1;
            points(nSamples) = round(x);
            plotPoints(nSamples) = plot([points(nSamples) points(nSamples)],ylim);
        case 2 %middle button: ?
        case 3 %right button: remove last point 
            try
                points = points(1:end-1);
                delete(plotPoints(nSamples))
                nSamples = nSamples - 1;
            catch
                points = [];
                nSamples = 0;
            end
        otherwise %return: finish press ENTER
            %disp('Sampling points selection in process. Can be resumed')
            close(gcf)
            break;
    end
end

% if finishedSelection == true
%     disp('Sampling points selection finished')
%     % get the locations orderly and restart the vector in case we would
%     % like to restart the selection
%     locations = sort(points);
%     points = [];
% end
end