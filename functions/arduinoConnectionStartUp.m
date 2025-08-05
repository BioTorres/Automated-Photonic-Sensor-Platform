function isConnected = arduinoConnectionStartUp(arduinoObject)
%UNTITLED Summary of this function goes here
%   Detailed explanation goes here

confirmation = "";
pause(5)
if arduinoObject.NumBytesAvailable > 0
    confirmation = readline(arduinoObject);
end
if contains(confirmation,'H')
    write(arduinoObject,"H",'string')
    while arduinoObject.NumBytesAvailable > 0 && ~contains(confirmation,'OK')
        confirmation = readline(arduinoObject);
    end
    if contains(confirmation,'OK')
        isConnected = true;
    else
        isConnected = false;
    end
else
    isConnected = false;
end
