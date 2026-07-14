function config = inputConfig()
%INPUTCONFIG Request input parameters from the user.

fprintf('=== Drag Coefficient Calculation ===\n\n')

config.altitudeKm = input('Geodetic altitude [km]: ');

config.angleDeg = input( ...
    'Angle between surface normal and velocity [deg]: ');

dateString = input( ...
    'Date [yyyy-mm-dd]: ', 's');

config.date = datetime(dateString, ...
    'InputFormat','yyyy-MM-dd');

fprintf('\nAvailable atmospheric models:\n')
fprintf('1 - CIRA\n')
fprintf('2 - NRLMSISE-00\n\n')

model = input('Select model: ');

switch model
    case 1
        config.model = "CIRA";
    case 2
        config.model = "NRLMSISE";
    otherwise
        error('Unknown atmospheric model.')
end