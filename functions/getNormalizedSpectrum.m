function [normalizedSpectrum, errorCodeOut] = getNormalizedSpectrum(oceanObject, deviceId, errorCode, referenceSpectrum, darkCorrection)
% Needs the ID, the instance of the OceanDirect with the Dark
% Spectrum stored acquired with a low Integration Time (work with the time
% used for the reference sample)
% Reference spectrum: output from getCorrectedSpectrum() has to be double

%   Make sure corrections are enabled calling them in main or calling
%   before this function getCorrectedSpectrum or getDarkSpectrum

[spectrum,errorCodeOut] = oceanObject.getSpectrum(deviceId, errorCode);
if darkCorrection == true
    %   Save the dark spectrum stored
    [darkSpectrum,errorCodeOut] = oceanObject.getStoredDarkSpectrum(deviceId, errorCode);
    %   Correct it properly
    [spectrum,errorCodeOut] = oceanObject.nonlinearityCorrectSpectrum(deviceId, errorCode, darkSpectrum, spectrum);
    [referenceSpectrum,errorCodeOut] = oceanObject.nonlinearityCorrectSpectrum(deviceId, errorCode, darkSpectrum, referenceSpectrum);
    referenceSpectrum = referenceSpectrum.double;
end

% Normalize the spectrum according to reference sample
spectrum = spectrum.double;

normalizedSpectrum = spectrum./referenceSpectrum;

end