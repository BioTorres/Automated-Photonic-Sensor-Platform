function moveStepMotor(arduinoObject,numSteps,velocity,dir)
%   numSteps, velocity: int
%   dir: char b or f
%   go back home: no inputs (only Arduino instance required)
flush(arduinoObject)
try
    movingCode = "A_" + num2str(numSteps) + "_" + num2str(velocity) + "_" + dir + "_Z"; %montamos estructura del mensaje
    write(arduinoObject,movingCode,'string') %se manda el mensaje por el puerto serial
catch
    write(arduinoObject,"R",'string')
end
confirmacion = ""; %variable que vamos a llenar con los mensajes que manda el arduino
timeOut = tic;

%%while confirmacion ~= "OK" && toc < 120 %aqui deberíamos poner un arduinoObject.numberBytesAvailables>0
while  toc(timeOut) < 30

    %para que no se pase toda la vida buscando. Pero el problema es que parece que después
    %de algunos ciclos tarda más a mandar el OK en algunos casos y hay unos
    %milisegundos que antes del OK no hay información para mandar y deja de
    %escuchar antes de recibir el OK: dando error
    %alomejor otra solución sería poner un temporizador que en caso de no
    %encuentre un OK por lo que sea se detenga el programa y muestre el
    %error -- lo he probado: parece que esta opcion va bastante bien

    if arduinoObject.NumBytesAvailable>0
        confirmacion = readline(arduinoObject); %Lee del serial hasta el terminator o hasta que pase el TimeOut
        if contains(confirmacion,'OK')
            disp(confirmacion) %si por lo que sea no llega la confirmacion se detiene el programa
            return;
        elseif contains(confirmacion, 'ERROR')
            error(confirmacion)
        end
    end
end

%if confirmacion ~= "OK" ~= "ERROR"

error('Arduino confirmation not found')

end