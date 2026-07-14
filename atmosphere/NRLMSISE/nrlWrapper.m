function [TEMP,AMMW,RHO] = nrlWrapper(H,current_dt,lat_deg,lon_deg)
%NRLWRAPPER Interface to the NRLMSISE-00 atmospheric model.
%
% Input:
%   altitude        - Geometric altitude [km]
%   currentDateTime - Simulation date and time
%   latitude        - Geodetic latitude [deg]
%   longitude       - Geodetic longitude [deg]
%
% Output:
%   TEMP       - Atmospheric temperature vector [K]
%                       temperature(1) = Exospheric temperature
%                       temperature(2) = Local temperature
%   AMMW - Mean molecular mass [amu]
%   RHO           - Atmospheric density [kg/m^3]

%% Default coordinates

if nargin < 3
    lat_deg = 0;
    lon_deg = 0;
end

dateStr     = datestr(current_dt,'yyyy-mm-dd');
dateTimeStr = datestr(current_dt,'yyyy-mm-dd HH:MM:SS');

[f107,f107a,ap] = spaceWeather(dateStr);

%% Python interface

currentFolder = fileparts(mfilename('fullpath'));

pythonScript = fullfile( ...
    currentFolder, ...
    'Python-NRLMSISE-00-master', ...
    'nrl_query.py');

cmd = sprintf([ ...
    'python "%s" ' ...
    '%.6f "%s" %.6f %.6f %.3f %.3f %.3f'], ...
    pythonScript, ...
    H, dateTimeStr, lat_deg, lon_deg, ...
    f107, f107a, ap);

[status,out] = system(cmd);

if status ~= 0
    error(out)
end

res = jsondecode(out);

RHO  = res.rho;
AMMW = res.ammw;

% Temperature vector:
% TEMP(1) = Exospheric temperature
% TEMP(2) = Local atmospheric temperature
TEMP = [res.tinf; res.tlocal];

end