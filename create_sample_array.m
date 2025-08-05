function samples = create_sample_array(number)
    % Se introduce un número como entrada y a la salida se crea una celda de filas con los nombres,
    % tantos como el número del input
    % Verificar que el número sea un entero positivo
    if ~isnumeric(number) || number <= 0 || mod(number, 1) ~= 0
        error('El número debe ser un entero positivo.');
    end
    
    % Crear un array de celdas vacías
    samples = cell(number, 1);
    
    % Generar las cadenas para cada entrada del array
    for i = 1:number
        samples{i} = ['Sample ' num2str(i)];
    end
end