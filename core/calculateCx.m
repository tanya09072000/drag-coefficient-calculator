function [Cx, atmosphere] = calculateCx(config)
%CALCULATECX Compute the free-molecular drag coefficient.
%
% Input:
%   config - Structure containing input parameters.
%
% Output:
%   Cx         - Drag coefficient.
%   atmosphere - Atmospheric properties.

%% Load physical constants

C = physicalConstants();    

altitudeKm = config.altitudeKm;
angleDeg   = config.angleDeg;
alpha = deg2rad(angleDeg);
date = config.date;
model = config.model;

%% Input validation

if altitudeKm < 80
    error('Altitude must be greater than 80 km.');
end

if angleDeg < 0 || angleDeg > 180
    error('Angle must be between 0 and 180 degrees.');
end

%% Compute atmospheric properties

switch model

    case "CIRA"

        [TEMP, AMMW, RHO] = ciraMain( ...
            altitudeKm, ...
            date);

    case "NRLMSISE"

        [TEMP, AMMW, RHO] = nrlWrapper( ...
            altitudeKm, ...
            date);

    otherwise

        error('Unknown atmospheric model.');

end

%% Atmospheric properties

Tinf = TEMP(1);
m = AMMW * C.aem;

%% Orbital velocity

V = sqrt(C.mu/(C.Re+altitudeKm))*1000;

%% Shock-layer temperature

Tw = 0.000201*altitudeKm^3 - 0.1164*altitudeKm^2 + 24.217*altitudeKm - 1525; % Shock-layer temperature

%% Molecular speed ratios

S = V / sqrt((2 * C.kB * Tinf) / m);    % Molecular speed ratio
Sw = V / sqrt((2 * C.kB * Tw) / m);     % Molecular speed ratio at shock-layer temperature

%% Drag coefficient terms

cosAlpha = cos(alpha);
S1 = exp(-(S*cosAlpha)^2);                                            % First drag coefficient term
S2 = sqrt(pi)*S*(cosAlpha)*(1+(1/(2*S^2)))*erf(S*cosAlpha);         % Second drag coefficient term
S3 = ((pi*S)/Sw)*(cosAlpha)^2;                                        % Third drag coefficient term

%% Drag coefficient

Cx = (2/(sqrt(pi)*S))*(S1+S2+S3);

%% Store output
atmosphere.temperature = TEMP;

atmosphere.exosphericTemperature = TEMP(1);

atmosphere.localTemperature = TEMP(2);

atmosphere.meanMolecularMass = AMMW;

atmosphere.rho = RHO;

atmosphere.Tinf = Tinf;

end