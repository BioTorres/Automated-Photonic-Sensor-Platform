function [spectrumCorrected, errorCodeOut] = getCorrectedSpectrum(oceanObject, deviceId, errorCode, darkCorrection)
% Needs the ID, the instance of the OceanDirect with the Dark
% Spectrum stored acquired with a low Integration Time (work with the time
% used for the reference sample)

%   Save the dark spectrum stored
[darkSpectrum,errorCodeOut] = oceanObject.getStoredDarkSpectrum(deviceId, errorCode);

%   Acquire an spectrum and correct it properly
[spectrumCorrected,errorCodeOut] = oceanObject.getSpectrum(deviceId, errorCode);
if darkCorrection == false
    spectrumCorrected = spectrumCorrected.double;
    return;
end
[spectrumCorrected,errorCodeOut] = oceanObject.darkCorrectSpectrum(deviceId, errorCode, darkSpectrum, spectrumCorrected);
spectrumCorrected = spectrumCorrected.double;
end