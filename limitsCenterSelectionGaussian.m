function [limits, center] = limitsCenterSelectionGaussian(spectrum, wavelengths, isMax, isNormalized)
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
    ylabel('Intensity (Digital counts)')
    xlim([wavelengths(1) wavelengths(end)])
    reset_axis = axis;
end
grid on
title('Select limits (right click to delete):')

if isMax == true
    beta0_1 = 1;
else
    beta0_1 = -1;
end

nParams = 3;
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
            
            %paramPlotted(length(pointsSelected)) = plot([pointsSelected(length(pointsSelected)) pointsSelected(length(pointsSelected))],ylim);
            
            if length(pointsSelected) == 2
                clf
                BW_fitted = wavelengths(wavelengths>min(pointsSelected) & wavelengths<max(pointsSelected));
                %to set this axis we take the max and the min values of
                %spectrum inside the box
                if isNormalized == true
                    spectrumFitted = 100*spectrum(wavelengths<max(pointsSelected) & wavelengths>min(pointsSelected));
                    plot(wavelengths,100*spectrum)
                else
                    spectrumFitted = spectrum(wavelengths<max(pointsSelected) & wavelengths>min(pointsSelected));
                    plot(wavelengths,spectrum)
                end
                hold on
                %grid on
                beta0 = [beta0_1,BW_fitted(end)-BW_fitted(1),(BW_fitted(end)+BW_fitted(1))/2,(min(spectrumFitted)+max(spectrumFitted))/2/abs(max(spectrumFitted)-min(spectrumFitted))];
                [res_position, beta0] = spectrum_fitting_function(BW_fitted,spectrumFitted,beta0,isMax,'gaussian',1,isNormalized);
                newAxisx = [BW_fitted(1)-10 BW_fitted(end)+10];
                newAxisy = [min(spectrumFitted) - 3 max(spectrumFitted) + 3];
                axis([newAxisx(1) newAxisx(2) newAxisy(1) newAxisy(2)])
                %paramPlotted(1) = plot([pointsSelected(1) pointsSelected(1)],ylim);
                paramPlotted(1) = xline(pointsSelected(1),'--b',['Limit = ' num2str(pointsSelected(1)), ' nm'],'LineWidth',2);
                title('Left click to confirm fitting (right click to readjust)')
            end
            if length(pointsSelected) ~= nParams
                %paramPlotted(length(pointsSelected)) = plot([pointsSelected(length(pointsSelected)) pointsSelected(length(pointsSelected))],ylim);
                paramPlotted(length(pointsSelected)) = xline(pointsSelected(length(pointsSelected)),'--b',['Limit = ' num2str(pointsSelected(length(pointsSelected))), ' nm'],'LineWidth',2);
            end

        case 3 %right button: remove last point 
            try
                title('Select limits (right click to delete):')
                delete(paramPlotted(length(pointsSelected)))
                pointsSelected = pointsSelected(1:end-1);
                %axis([wavelengths(1) wavelengths(end) 0 105]);
                axis(reset_axis);
            catch
                pointsSelected = [];
            end
        otherwise %nothing
    end

    if length(pointsSelected) == nParams
        limits = sort(pointsSelected(1:2));
        title('Point selection completed. Close window')
        if nParams == 3
            center = res_position;
        end
    end
end

end