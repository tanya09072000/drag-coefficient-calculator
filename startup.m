function startup()
%STARTUP Add all project folders to the MATLAB search path.

projectRoot = fileparts(mfilename('fullpath'));

addpath(genpath(projectRoot));

fprintf('Project path added successfully.\n');

end