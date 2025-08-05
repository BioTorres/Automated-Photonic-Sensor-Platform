clc % Clears cmd window
clear % Clear variables

errorCode = 0;
netPath = 'C:\Program Files\Ocean Insight\OceanDirect SDK\lib\NetOceanDirect.dll';
[ocean, errorCodeOut, deviceId, wavelengths]=startUpSpectrometer(netPath);
%% 
subplot(1,1,2,"Nex",'')
clear arduinoObj
%portsAvailable = serialportlist("available");
arduinoObj = serialport("COM5",9600); %hay que ajustar lo del puerto
configureTerminator(arduinoObj,"CR/LF") %final de línea
flush(arduinoObj)
isConnected = arduinoConnectionStartUp(arduinoObj);
%%
figure
captureStoreDarkSpectrum(ocean,deviceId,errorCode,10000);
waitforbuttonpress
a = getCorrectedSpectrum(ocean,deviceId,errorCode,true);
b = getCorrectedSpectrum(ocean,deviceId,errorCode,false);
plot(wavelengths,a)
hold on
plot(wavelengths,b)
legend('Dark correction enabled','Dark correction disabled')

%%
for i = 1:10
integrationTime = 10000;
ocean.setIntegrationTimeMicros(deviceId,errorCode,integrationTime);
scansTA = 5;
ocean.setScansToAverage(deviceId,errorCode,scansTA);
a = getCorrectedSpectrum(ocean,deviceId,errorCode,true);
b = getCorrectedSpectrum(ocean,deviceId,errorCode,false);
c = ocean.getSpectrum(deviceId,errorCode);
c = double(c);

ma(i) = mean(a);
mb(i) = mean(b);
mc(i) = mean(c);

sa(i) = std(a);
sb(i) = std(b);
sc(i) = std(c);

end
disp('media')
mean(ma)
mean(mb)
mean(mc)
disp('desviación típica')
mean(sa)
mean(sb)
mean(sc)
%%
intensidadMax = ocean.getMaximumIntensity(deviceId,errorCode);
tic
tiempoIntegracionAjustado = ajustarTiempoIntegracion(intensidadMax,ocean,deviceId,errorCode);
toc
ocean.setIntegrationTimeMicros(deviceId,errorCode,tiempoIntegracionAjustado);
%Algorithm acquiring referenceSpectrum and DarkSpectrum    
figRef = figure;
%captureStoreDarkSpectrum(ocean, deviceId, errorCode);

xlabel('Wavelengths (nm)')
ylabel('Intensity (digital counts)')
axis([0.9*wavelengths(1) 1.1*wavelengths(end) 0 1.1*ocean.getMaximumIntensity(deviceId,errorCode)])
grid on
set(gca,'NextPlot','replacechildren')

%ocean.applyNonLinearityCorrection(deviceId,errorCode,true)
%ocean.applyElectricDarkCorrection(deviceId,errorCode,false)
while ishandle(figRef)
    RefSpectrum = getCorrectedSpectrum(ocean,deviceId,errorCode,false);
    plot(wavelengths,RefSpectrum)
    pause(0.1)
end
%aquí sería poner un CallBack que almacene en variable el último espectro
%que había antes de presionar esta. Y que no se almacene el último que hay
%en el plot como pasa hasta ahora

%%
figNor = figure;
xlabel('Wavelengths (nm)')
ylabel('Reflectivity')
ytickformat('percentage')
axis([0.9*wavelengths(1) 1.1*wavelengths(end) 0 105])
grid on
set(gca,'NextPlot','replacechildren')

while ishandle(figNor)
    normalizedSpectrum = getNormalizedSpectrum(ocean,deviceId,errorCode,RefSpectrum,true);
    plot(wavelengths,100*normalizedSpectrum)
    pause(0.001)
    
end
%% 
%algorithm to select limits of a spectrum (and a center optional in case we are setting an
% experiment maximum or minimum) already captured

[limits, ~] = limitsCenterSelection(spectrum,wavelengths,false,false);

%% 
%Sweeping algorithm: needs the ID, the OceanObject and the reference for the normalized (in
%the future make it also work with absolut spectrum). Also the Arduino
%object, the speed of the motor, the total sweep distance and the sample
%period: determinates the distance between two samples acquired (in nº steps): more
%period --> lower sample rate but less sampling time

%deviceId, OceanObject, errorCode, (referenceSpectrum -->
%getNormalizedSpectrum), ArduinoObject
velocidad = 4000;
distanciaBarrido = 20000;
periodoMuestreo = 50;
plotOn = true;

[sweepParam, maxParam, sumParam] = spectrumSweep(ocean,deviceId,errorCode,arduinoObj,distanciaBarrido,velocidad,periodoMuestreo,limits,plotOn,false,[],spectrum);

%% 
%point selection function: select the best points according to a sweep
%parameter returned by spectrumSweep. Function returning an array of
%locations (units number of steps) where samples stand along the motor axis
% INPUTS:: previousLocation: (vector of points we want to impose) null if we got no points,
% sweepLength: length (in steps) of the sweep made previously with
% spectrumSweep (same input), cuantificationParameter: one of the output
% of the function spectrumSweep
% 
[pointsVector] = pointSelection(normalizedParameterDif, 7500, pointsVector);

%% 
newIndex = 4;
currentIndex = movetoLocation(arduinoObj, location, velocidad, newIndex);
%% 
%this algorithm has to set the motor in position of start, start the
%road to the sample we choose to set limit and center and return.
%INPUTS: location, OceanObject, deviceId, errorCode, RefSpectrum,
%wavelengths, arduinoObject, velocidad, dataAnterior, sample, current
%position

%To set up all the limits: for. But this function is to set up one, the
%index we input as sample.

% DATA ANTERIOR ES UN PARÁMETRO QUE SERÁ UNA MATRIZ TIPO LA QUE DEVOLVERÁ
% LA MISMA FUNCIÓN, YA QUE EN CASO DE QUERER RETOMAR LA SELECCIÓN DESDE UN
% PUNTO PODAMOS HACERLO--> SI ES UNA TABLA CON PROPIEDADES MEJOR (si no hay
% datos anteriores la pasamos vacía, si no está completa (los únicos
% valores 0 pueden ser los de la última columna que significará que
% seguimos un máximo (o un mínimo todavía no está decidido)) no funcionará
% el experimento. Pero esta función puede devolver una matriz con valores
% vacíos ya que se puede retomar más adelante
caracteristics = zeros(length(location),5);
caracteristics(:,1) = location;


%OUTPUTS: matriz para hacer input en función final, y un valor que indique
%si la matriz está completa para activar el estado de que podemos empezar a
%medir

%muestra actual será la que presionemos u ordenemos ir
currentIndex = 0;
moveStepMotor(arduinoObj) 
%% 

newIndex = 1;
boolMax = 1; %this will be editable as the same time with a callback
% determinates if we follow either a maximum or minimum (1 or 0)


currentIndex = movetoLocation(arduinoObj, location, velocidad, newIndex, currentIndex);

figNor = figure;
xlabel('Wavelengths (nm)')
ylabel('Reflectivity')
ytickformat('percentage')
axis([550 750 0 105])
grid on
set(gca,'NextPlot','replacechildren')

while ishandle(figNor)
    normalizedSpectrum = getNormalizedSpectrum(ocean,deviceId,errorCode,RefSpectrum);
    plot(wavelengths,100*normalizedSpectrum)
    pause(0.1)
    
end%when closed captures the last for the limits and center selection, in the app will be a button
% and the window will be unclosable

caracteristics(currentIndex,5) = boolMax; %we add to matrix

[limits, center] = limitsCenterSelection(normalizedSpectrum,wavelengths, true);

if ~isempty(limits)
    caracteristics(currentIndex,2:4) = [limits center];
end
%% 
%%start experiment loop: following max or min in a range specified along
%%the time: starts a counter. Need: locations, arduinoObj, spectrumRef, OceanObject,
% deviceId, errorCode and speed. Can be paused so to be resumed we will
% input another param (empty for the first runtime): this param will
% contain all the data needed for resume the experiment

% RefSpectrum;
% arduinoObj;
% ocean;
% deviceId;
% errorCode;
% velocidad;
%dataResume;

%aquí podría hacer una variable (tabla) que junte estos 4 valores (limite son 2) para no tener que pasarle
%tantos inputs a la variable pero eso ya lo haré: realmente imagino que
%siempre se seguirá el mismo máximo o mínimo relativamente por lo que
%boolMax podría ser solo un valor global, pero de momento lo dejo como
%varios: filas serían las muestras y las columnas serían las características (límite, max o min,
%localización) de cada muestra. table(nCarac x nSamples): podría ser una
%función que se llame sortData

%SAMPLE 1: location limmin limmax center boolMax
%SAMPLE 2: 
%SAMPLE 3:
%SAMPLE 4:
%SAMPLE 5:
location = caracteristics(:,1); 
limitArray = caracteristics(:,[2 3]); %contains the limits of every sample to look at
centerArray = caracteristics(:,4);
isMax = caracteristics(:,5);
nSamples = length(location);

%M done for the legend
m=[];
for x = 1:nSamples
    if isMax(x) == 0
        m = [m; ' (min)'];
    else
        m = [m; ' (max)'];
    end
end
%1 we will follow a max, 0 we will follow a min


pixelsCenter = [];
indexLimit = [];

for x = 1 : nSamples

    pixelsIndices = ocean.getIndicesAtAnyWavelength(deviceId,errorCode,limitArray(x,:), 2);
    pixelsCenter(x) = ocean.getIndexAtWavelength(deviceId,errorCode,0, centerArray(x));
    indexLimit(x,:) = pixelsIndices.double;
end

flush(arduinoObj)

%tic we start chronometer as an status of the experiment
cycle = 0;
experiment = true;
%big matrix of data: column time and each row one sample
experimentFigure = figure;
result = [];
moveStepMotor(arduinoObj)
currentIndex = 0;

while experiment == true
    cycle = cycle + 1;
    
    for x = 1 : nSamples
        currentIndex = movetoLocation(arduinoObj,location,velocidad,x,currentIndex);
        %moveStepMotor(arduinoObj,desplazamientosMotor(x),velocidad, 'f') %ponemos el movetoposition
        [spectrum, errorCode] = getNormalizedSpectrum(ocean, deviceId, errorCode, RefSpectrum);
        switch isMax(x)
            case 0
            [~,wlMax] = min(spectrum(indexLimit(x,1):indexLimit(x,2)));
            case 1
            [~,wlMax] = max(spectrum(indexLimit(x,1):indexLimit(x,2)));
        end
        wlMax = wlMax + indexLimit(x,1) - 1;
        wlMax = ocean.getWavelength(deviceId,errorCode,wlMax);
        result(x,cycle) = wlMax - centerArray(x);
    end
    
    
    timeVector = linspace(0,cycle,cycle);
    
    plot(timeVector,result(:,1:cycle),'LineWidth',2);
    ylabel('Desplazamiento (nm)')
    xlabel('tiempo');
    grid on
    
    axis([0,timeVector(cycle),min(result,[],'all')-5,max(result,[],'all')+5]);
    txt = repmat('Muestra ', nSamples, 1);
    n = num2str((1:nSamples)');
    legend([txt n  m])
    drawnow;
    
    pause(0.001)
end
