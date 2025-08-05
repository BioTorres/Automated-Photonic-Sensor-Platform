function tiempoIntegracionAdecuado = ajustarTiempoIntegracion(limiteEspectrometro,ocean,deviceId,errorCode)
    % Definir la intensidad objetivo
    targetIntensity = 0.85 * limiteEspectrometro;
    %si la normalización está activada: el targetIntensity tiene que ser 0.85


    % Inicializar los límites de tiempo de integración (ajusta estos valores según tu sistema)
    tiempoMin = 10;  % Tiempo mínimo de integración en segundos
    tiempoMax = 50000;  % Tiempo máximo de integración en segundos
    
    % Definir un umbral de tolerancia para la convergencia
    tolerancia = 50;  % Ajusta este valor según la precisión deseada
    
    % Iniciar el proceso de bisección
    while (tiempoMax - tiempoMin) > tolerancia
        tiempoMedio = (tiempoMin + tiempoMax) / 2;
        ocean.setIntegrationTimeMicros(deviceId, errorCode, tiempoMedio);
        actualSpectrum = getCorrectedSpectrum(ocean, deviceId, errorCode, false);
        maxSpectrum = max(actualSpectrum);
        if maxSpectrum > targetIntensity
            tiempoMax = tiempoMedio;  % Reducir el tiempo de integración
        else
            tiempoMin = tiempoMedio;  % Aumentar el tiempo de integración
        end
    end
    % El tiempo de integración adecuado está en el rango [tiempoMin, tiempoMax]
    % Podemos devolver el punto medio como resultado
    tiempoIntegracionAdecuado = (tiempoMin + tiempoMax) / 2;
end