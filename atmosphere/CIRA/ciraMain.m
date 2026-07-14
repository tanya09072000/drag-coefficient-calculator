function [TEMP, AMMW, RHO,f107,f81,kp] = ciraMain(altitudeKm, dateString)

%CIRAMAIN Interface to the CIRA atmospheric model.
%
% Input:
%   altitudeKm - Geometric altitude [km]
%   dateString - Date in 'yyyy-MM-dd' format
%
% Output:
%   TEMP  - Atmospheric temperature vector [K]
%   AMMW  - Mean molecular mass [amu]
%   RHO   - Atmospheric density [kg/m^3]
%   f107  - Daily F10.7 solar flux index
%   f81   - 81-day averaged F10.7 solar flux index
%   Kp    - Planetary geomagnetic index

%% Space weather

[f107, f81, ~, kp] = spaceWeather(dateString);

%% Solar and geomagnetic activity parameters

GEO = [f107; f81; kp];

%% CIRA model parameters

ALSA = 0.0;
DESA = 0.0;

ALSO = 0.0;
DESO = pi / 2;

myDate = datetime(dateString, ...
    'InputFormat','yyyy-MM-dd');

RJDAYS = juliandate(myDate);

%% Evaluate CIRA model

[TEMP, AL10N, AMMW, RHO] = cira( ...
    altitudeKm, ALSA, DESA, ...
    ALSO, DESO, ...
    RJDAYS, GEO);

end