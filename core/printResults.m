function printResults(Cx, atmosphere)
%PRINTRESULTS Display drag coefficient calculation results.

fprintf('\n========== Results ==========\n\n');

fprintf('Drag coefficient (Cx): %.6f\n', Cx);
fprintf('Density: %.6e kg/m^3\n', atmosphere.rho);
fprintf('Exospheric temperature: %.2f K\n', ...
    atmosphere.exosphericTemperature);
fprintf('Local temperature: %.2f K\n', ...
    atmosphere.localTemperature);
fprintf('Mean molecular mass: %.4f amu\n', ...
    atmosphere.meanMolecularMass);

end