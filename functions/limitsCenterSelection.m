function [limits, center] = limitsCenterSelection(spectrum, wavelengths, isExperiment,isNormalized)
%algorithm to select limits of a spectrum (and a center optional in case we are setting an
% experiment maximum or minimum) already captured. INPUTS: spectrum (normalized or absolut),
% wavelengths and option to add the center (max or min): isExperiment
% (true/false)
% OUTPUTS: limits [inf sup], center wavelength

% For the moment, is assumed we work with a normalized spectrum
figure

xlabel('Wavelengths (nm)')
if isNormalized == true
    plot(wavelengths,100*spectrum)
    ylabel('Reflectivity')
    ytickformat('percentage')
    axis([wavelengths(1) wavelengths(end) 0 105])
    reset_axis = axis;
else
    plot(wavelengths,spectrum)
    ylabel('Reflectivity (Digital counts)')
    xlim([wavelengths(1) wavelengths(end)])
    reset_axis = axis;
end
grid on
title('Select limits (right click to delete):')
try
    if isExperiment == true
        nParams = 3;
    else
        nParams = 2;
    end
catch
    nParams = 2;
end

limits = [];
center = [];
pointsSelected = [];

while (length(pointsSelected) ~= nParams)
    try
    [x, ~, button] = ginput(1);
    if isempty(button)
        button = 0;
    end
    catch
        disp('Range selection cancelled');
        break;
    end

    switch button
        case 1 %left button: add point
            hold on
            pointsSelected =[pointsSelected x]; % we round to closest wavelength and add to array
            
            if length(pointsSelected) == 2
                newAxisx = [min(pointsSelected)-10 max(pointsSelected)+10];
                %to set this axis we take the max and the min values of
                %spectrum inside the box
                if isNormalized == true
                    rangey = 100*spectrum(wavelengths<max(pointsSelected) & wavelengths>min(pointsSelected));
                else
                    rangey = spectrum(wavelengths<max(pointsSelected) & wavelengths>min(pointsSelected));
                end
                newAxisy = [min(rangey) - 3 max(rangey) + 3];
                axis([newAxisx(1) newAxisx(2) newAxisy(1) newAxisy(2)])
                if isExperiment == true
                    title('Left click to confirm peak position (right click to readjust)')
                end
            end
            paramPlotted(length(pointsSelected)) = xline(pointsSelected(length(pointsSelected)),'--b',['Limit = ' num2str(pointsSelected(length(pointsSelected))), ' nm'],'LineWidth',2);
            
        case 3 %right button: remove last point 
            try
                delete(paramPlotted(length(pointsSelected)))
                pointsSelected = pointsSelected(1:end-1);
                %axis([wavelengths(1) wavelengths(end) 0 105]);
                axis(reset_axis);
                title('Select limits (right click to delete):')
            catch
                pointsSelected = [];
            end
        otherwise %nothing
    end

    if length(pointsSelected) == nParams
        pointsSelected = sort(pointsSelected);
        limits = [pointsSelected(1) pointsSelected(nParams)];
        title('Point selection completed. Close window')
        if nParams == 3
            center = pointsSelected(2);
            paramPlotted(3).Label = ['Center: ',num2str(center), ' nm'];
            paramPlotted(3).Color = 'r';
            paramPlotted(3).LineStyle = '-.';
        end
    end
end

end