function errorCodeOut = captureStoreDarkSpectrum(oceanObject, deviceId, errorCode, integrationTime)
% Needs the ID, the instance of the OceanDirect and can be called with a
% new integration time. Integration time used for the reference sample
% recommended
% Acquires a darkSpectrum and stores it

try
    oceanObject.setIntegrationTimeMicros(deviceId ,errorCode, integrationTime);
catch
end

%   Make sure these corrections are enabled
oceanObject.applyElectricDarkCorrection(deviceId, errorCode, true); 
oceanObject.applyNonLinearityCorrection(deviceId, errorCode, true);

%   Get the previous scans to average value to reset after dark spectrum acquisition
scansTA = oceanObject.getScansToAverage(deviceId, errorCode);
oceanObject.setScansToAverage(deviceId, errorCode, 50);

%   Acquire the dark spectrum
[darkSpectrum,errorCodeOut] = oceanObject.getSpectrum(deviceId, errorCode);
oceanObject.setScansToAverage(deviceId, errorCode, scansTA);
if errorCodeOut ~= 0
    return;
end

%   Store the previously captured spectrum
errorCodeOut = oceanObject.setStoredDarkSpectrum(deviceId, errorCode, darkSpectrum);