function calculateDragCoefficient()
%CALCULATEDRAGCOEFFICIENT Main entry point for drag coefficient calculation.

%% Initialize project

startup();

%% Read user input

config = inputConfig();

%% Compute drag coefficient

[Cx, atmosphere] = calculateCx(config);

%% Display results

printResults(Cx, atmosphere);

end