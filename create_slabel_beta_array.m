        function [suffix, beta] = create_slabel_beta_array(number, isMax)
            % Verificar que el número sea un entero positivo
            if ~isnumeric(number) || number <= 0 || mod(number, 1) ~= 0
                error('El número debe ser un entero positivo.');
            end
            
            % Crear un array de celdas vacías
            suffix = cell(number, 1);
            beta = zeros(number, 1);
            
            % Generar las cadenas para cada entrada del array
            for i = 1:number
                if isMax(i) == 0
                    suffix{i} = ' (min)';
                    beta(i) = -1;
                else
                    suffix{i} = ' (max)';
                    beta(i) = 1;
                end
            end
        end