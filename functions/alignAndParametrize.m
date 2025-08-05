function dataMatrix = alignAndParametrize(sensitivity, sigma, LOD)
%input: assay results
%   This function reads properly an experiment result and shows the graph
arguments
    sensitivity = false
    sigma = false
    LOD = false
end
fig = findall(0,'Type','figure');

if isempty(fig)
    dataMatrix = [];
    return;
end

% Encuentra todos los objetos de tipo 'line' dentro de la figura
lines = findall(fig, 'Type', 'line');
lines = flipud(lines);


% Determina el número de líneas y la cantidad máxima de datos
numLines = length(lines);
maxDataLength = max(arrayfun(@(h) length(get(h, 'XData')), lines));

% Inicializa la matriz de datos con NaN
dataMatrix = NaN(numLines, maxDataLength);

% Extrae los datos de cada línea y los almacena en la matriz
for i = 1:numLines
    xData = get(lines(i), 'XData');
    yData = get(lines(i), 'YData');
    dataMatrix(i, 1:length(yData)) = yData;
end

[x,~] = ginput(2);
aPromediar = dataMatrix(:,xData < max(x) & xData > min(x));

medianaGlobal = median(aPromediar,"all");
medianas = median(aPromediar,2);
ajuste = medianas - medianaGlobal;

dataMatrix = dataMatrix - medianaGlobal;
dataMatrix = dataMatrix - ajuste;

if sensitivity == true
    title('Selecciona región para calcular desplazamiento')
    [x,~] = ginput(2);
    buscarDesplazamiento = dataMatrix(:,xData < max(x) & xData > min(x));
    despMax = max(buscarDesplazamiento,[],2);
    disp('Desplazamiento de cada sensor:')
    disp(despMax)
    disp('Desplazamiento medio:')
    disp(mean(despMax))
end

if sigma == true
    title('Selecciona región para calcular ruido')
    [x,~] = ginput(2);
    buscarRuido = dataMatrix(:,xData < max(x) & xData > min(x));
    for sample = 1:numLines
        % Paso 2: Calcular los coeficientes de la recta de regresión
        coeffs = polyfit(xData(:,xData < max(x) & xData > min(x)), buscarRuido(sample,:), 1);
        % Paso 3: Evaluar la recta de regresión
        y_fit = polyval(coeffs, xData(:,xData < max(x) & xData > min(x)));
        residuos = buscarRuido(sample,:) - y_fit;
        % Paso 4: Calcular el ruido (sigma)
        ruido(sample) = std(residuos);
    end
    
    disp('Ruido de cada sensor:')
    disp(ruido')
    disp('Ruido medio:')
    disp(mean(ruido))
end
figure
plot(xData,dataMatrix)
% 
% 
% plot(data.assayTime,data.results,'-o')
% legend(data.labels)
% hold on
% 
% 
% 
% if isfield(data,'highlights') == 1
%     xline(cell2mat(data.highlights(2,:)),'--k',data.highlights(1,:),'HandleVisibility','off')
% end
% 
% xlabel('Time (min)')
% ylabel('Spectrum shift (nm)')
% title('Peak tracking results')
% grid on
% hold off
% 
% end