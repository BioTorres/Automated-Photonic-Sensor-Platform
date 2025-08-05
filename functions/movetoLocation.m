function currentLocation = movetoLocation(arduinoObject, speed, newLocation, currentLocation)

%Function movetolocation--> arduinoObj, velocity, newLocation,
%currentLocation
%OUTPUT: currentLocation --> same as newIndex input if motor moves.
%Otherwise currentLocation unmodified
%The correct performance of this functions strictly depends on the value
%currentLocation and this must be checked before calling this algorithm
maxMotor = 30000;
flush(arduinoObject)
dir = 'f';

%try
    if newLocation == currentLocation %in case we input same index as current
        disp('No move. Already in position')
        return;
    end

    steps = newLocation - currentLocation;
%catch %in case we exceed index or start in position 0 (home)
    if newLocation > maxMotor || newLocation < 0
        disp('Invalid location')
        return;
    end
%end

if steps < 0
    moveStepMotor(arduinoObject)
    disp('go home')
    moveStepMotor(arduinoObject,newLocation, speed, dir)
else
    moveStepMotor(arduinoObject, steps, speed, dir)
end

currentLocation = newLocation;
end