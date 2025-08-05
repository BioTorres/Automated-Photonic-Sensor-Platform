function [OceanObject, errorCodeOut, deviceId, wavelengths, info] = startUpSpectrometer(path)

%StartUp function editable for a new adjust params specification. Only
%output of the library path. Returns necessary variables for the program as
%the ID, the OceanDirect instance and the wavelengths array of the
%spectrometer. Also returns the error code, necessary in case we got a
%Start up error: errorCodeOut
info = "";
errorCode = 0; % We need this as a dummy variable input to functions
errorCodeOut = 0; % We need this as the output variable

%Set here the spectrum adjust params wanted 
newIntegrationTime = 7000; 
newScansTA = 5;
newBoxcarWidth = 3;
try
    NET.addAssembly(path); % Access the .NET dll. Change if it NOT in the default directory
catch
    OceanObject = [];
    errorCodeOut = 27;
    deviceId = [];
    wavelengths = [];
    return;
end

OceanObject = NetOceanDirect.OceanDirect.getInstance(); % Creates an object to call functions on
devices = OceanObject.findDevices(); % Finds all attached Ocean spectrometers
dLength = devices.Length;
if(dLength == 0)
    disp('Nothing attached');
    deviceId = [];
    wavelengths = [];
    errorCodeOut = 2;
    return;
end

 % We need this variable to call functions
deviceId = devices(dLength).Id; % The default Id is 2
disp(['Device Id = ', num2str(devices(dLength).Id)]);
if( deviceId == 0 )
    disp('Device Id no valid');
    wavelengths = [];
    return;
end
errorCodeOut = OceanObject.openDevice(deviceId, errorCode); % Note left-hand sided variable
if (~errorCodeOut == 0)
    disp(['Failed to open device: ',num2str(deviceId),' . It might have been disconnected']);
    wavelengths = [];
else
    disp(['Device Opened with ID: ',num2str(deviceId)]);
    deviceName = char(devices(1).Name); % This is a property of the spectrometer
    nPixels = OceanObject.getNumberOfPixels(deviceId,errorCode);
    disp(['Device model: ',deviceName,' // Sensor with ', num2str(nPixels), ' pixels'])
    
    %Apply the params set above
    OceanObject.setIntegrationTimeMicros(deviceId,errorCode,newIntegrationTime);
    OceanObject.setScansToAverage(deviceId,errorCode,newScansTA);
    OceanObject.setBoxcarWidth(deviceId,errorCode,newBoxcarWidth);

    %   Make sure these corrections are enabled for the correct acquisition
    %   and correction of the dark spectrum
    OceanObject.applyElectricDarkCorrection(deviceId, errorCode, true);
    OceanObject.applyNonLinearityCorrection(deviceId, errorCode, true);
    
    % Array of wavelengths available
    [wavelengths, errorCodeOut] = OceanObject.getWavelengths(deviceId, errorCode);
    wavelengths = wavelengths.double;
    disp(['Wavelengths found in the range: [' , num2str(wavelengths(1)), ' - ', num2str(wavelengths(end)), ']'])
    

    disp('Start up done')

    info = "Device Opened with ID: " + num2str(deviceId);
    info = [info;"Device model: " + deviceName + " // Sensor with " + num2str(nPixels) + " pixels"];
    info = [info;"Wavelengths found in the range: [" + num2str(wavelengths(1)) + " - " + num2str(wavelengths(end)) + "]"];
    info = [info;"Start up done"];
end
end