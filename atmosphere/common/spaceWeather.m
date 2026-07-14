function [f107,f107a,ap, kp] = spaceWeather(userDateStr)
%SPACEWEATHER Retrieve space weather parameters for a given date.
%
% Input:
%   dateString - Date in 'yyyy-MM-dd' format.
%
% Output:
%   f107  - Daily F10.7 solar flux index
%   f107a - 81-day averaged F10.7 solar flux index
%   ap    - Daily geomagnetic Ap index
%   kp    - Planetary geomagnetic Kp index

persistent T

 %% Load space weather database

if isempty(T)

    currentFolder = fileparts(mfilename('fullpath'));
    weatherFile = fullfile(currentFolder,'space_weather.csv');
    T = readtable(weatherFile);

end

 %% Find requested date

d = datetime(userDateStr,...
    'InputFormat','yyyy-MM-dd');

idx = T.DATE == d;

if ~any(idx)
    error('spaceWeather: Date %s was not found in space_weather.csv.',userDateStr);
end

%% Extract space weather parameters

f107  = T.F10_7_OBS(idx);

f107a = T.F10_7_OBS_LAST81(idx);

ap    = T.AP_AVG(idx);

kp    = T.KP_SUM(idx) / 80;

end