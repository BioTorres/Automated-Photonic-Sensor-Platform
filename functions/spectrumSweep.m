function [difSweep, maxSweep, sumSweep, corrSweep] = spectrumSweep(oceanObject, deviceId, errorCode, arduinoObject, sweepLength, speed, samplingPeriod, analysisWavelengthsLimits, plotRepresentation,darkCorrection ,refSpectrum,corrPattern)

%Sweep algorithm: needs the ID, the OceanObject and the reference for the normalized (in
%the future make it also work with absolut spectrum). Also the Arduino
%object, the speed of the motor, the total sweep distance and the sample
%period: determinates the distance between two samples acquired (in nº steps): more
%period --> lower sample rate but less sampling time

%deviceId, OceanObject, errorCode, (referenceSpectrum -->
%getNormalizedSpectrum), ArduinoObject

%Invariable parameters
dir = "f";

%set in start and get first spectrum

%COMENTADO MIENTRAS NO ESTÁ CONECTADO EL MOTOR
%moveStepMotor(arduinoObject)
disp('go home')

try
    spectrum = getNormalizedSpectrum(oceanObject,deviceId,errorCode,refSpectrum,darkCorrection);
    normalized = true;
catch
    spectrum = getCorrectedSpectrum(oceanObject,deviceId,errorCode,darkCorrection);
    normalized = false;
    cuantification = 'intensidad';
    units = '(Digital counts)';
end    

try
    isCorr = ~isempty(corrPattern);
catch
    isCorr = 0;
end

%move and capture loop
nMoves = round(sweepLength/samplingPeriod);
%for the quantification parameters: limit analysis wavelengths filtered to avoid
%outliers: [550 750] nm, or enter a range known to be a maximum or minimum
%to follow it. That range specified on analysisWavelenghtsLimits
pixelsIndices = oceanObject.getIndicesAtAnyWavelength(deviceId,errorCode,analysisWavelengthsLimits, 2);
trueWavelengths = pixelsIndices(1):pixelsIndices(2);

sumSweep = zeros(1,nMoves+1);
sumSweep(1) = sum(spectrum(trueWavelengths)); %first capture at the start

maxSweep = zeros(1,nMoves+1);
maxSweep(1) = max(spectrum(trueWavelengths)); %first capture at the start

difSweep = zeros(1,nMoves+1);
difSweep(1) = max(spectrum(trueWavelengths)) - min(spectrum(trueWavelengths)); %first capture at the start

corrSweep = zeros(1,nMoves+1);
if isCorr == true
    pattern = corrPattern(trueWavelengths);
    corrMatrix = corrcoef(pattern,spectrum(trueWavelengths));
    corrSweep(1) = corrMatrix(1,2);
end

switch normalized

    case 0
        for x=1:nMoves
            moveStepMotor(arduinoObject,samplingPeriod,speed,dir)
            spectrum = getCorrectedSpectrum(oceanObject,deviceId,errorCode,darkCorrection);
            sumSweep(x + 1) = sum(spectrum(trueWavelengths));
            maxSweep(x + 1) = max(spectrum(trueWavelengths));
            difSweep(x + 1) = max(spectrum(trueWavelengths)) - min(spectrum(trueWavelengths));
            if isCorr == true
                corrMatrix = corrcoef(pattern,spectrum(trueWavelengths));
                corrSweep(x + 1) = corrMatrix(1,2);
            end
        end
    case 1
        for x=1:nMoves
            moveStepMotor(arduinoObject,samplingPeriod,speed,dir)
            spectrum = getNormalizedSpectrum(oceanObject,deviceId,errorCode,refSpectrum,darkCorrection);
            sumSweep(x + 1) = sum(spectrum(trueWavelengths));
            maxSweep(x + 1) = max(spectrum(trueWavelengths));
            difSweep(x + 1) = max(spectrum(trueWavelengths)) - min(spectrum(trueWavelengths));
            if isCorr == true
                corrMatrix = corrcoef(pattern,spectrum(trueWavelengths));
                corrSweep(x + 1) = corrMatrix(1,2);
            end
        end
end

if plotRepresentation == true

    steps = 0: samplingPeriod : sweepLength;
    representMax = maxSweep;
    representMaxMin = difSweep;

    if normalized == true
        representMax = 100*maxSweep;
        representMaxMin = 100*difSweep;
        cuantification = 'reflectividad';
        units = '(%)';
    end    
    
    figure
    plot(steps,sumSweep)
    title('Sumatorio')
    xlabel('Desplazamiento (nº de pasos)')
    ylabel(['Suma de ',cuantification])
    xlim([0 sweepLength])
    grid on
    
    figure
    plot(steps, representMax)
    title('Máximo')
    xlabel('Desplazamiento (nº de pasos)')
    ylabel(['Máxima ', cuantification, ' ', units])
    xlim([0 sweepLength])
    grid on
    
    figure
    plot(steps, representMaxMin)
    title('Diferencia entre máximo y mínimo')
    xlabel('Desplazamiento (nº de pasos)')
    ylabel(['Diferencia de máxima y mínima ', cuantification, ' ',units])
    xlim([0 sweepLength])
    grid on

    figure
    plot(steps, 100*corrSweep)
    title('Correlación respecto a patrón')
    xlabel('Desplazamiento (nº de pasos)')
    ylabel(['Coeficiente de correlación'])
    ytickformat('percentage')
    xlim([0 sweepLength])
    grid on
end

%moveStepMotor(arduinoObject)

end