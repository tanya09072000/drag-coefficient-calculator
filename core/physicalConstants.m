function C = physicalConstants()
%PHYSICALCONSTANTS Physical constants used throughout the project.
%
% Output:
%   C - Structure containing physical and Earth constants.

    C.mu  = 398600.4415;      % Earth's gravitational parameter [km^3/s^2]
    C.Re  = 6378.137;         % Earth's equatorial radius (WGS-84) [km]
    C.aem = 1.6605390666e-27; % Atomic mass unit [kg]
    C.kB  = 1.380649e-23;     % Boltzmann constant [J/K]

end