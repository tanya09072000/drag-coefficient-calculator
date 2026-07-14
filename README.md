# Drag Coefficient Calculator

A MATLAB application for computing the **free-molecular aerodynamic drag coefficient (Cx)** of a spacecraft surface element in the upper atmosphere / low Earth orbit (LEO) environment, using either the **CIRA** or **NRLMSISE-00** atmospheric model.

## 1. Project Overview

At altitudes typical of low Earth orbit (roughly above 80 km), the atmosphere is so rarefied that the mean free path of gas molecules is much larger than the characteristic size of a spacecraft. Under these conditions, classical continuum aerodynamics no longer applies, and drag must instead be evaluated using **free-molecular flow theory**, in which incoming gas molecules interact individually with the spacecraft surface rather than as a continuous fluid.

This project provides a MATLAB implementation that, for a single user-specified altitude, incidence angle, and date:

- Queries an atmospheric model (CIRA or NRLMSISE-00) for temperature, density, and mean molecular mass at that altitude and date.
- Computes the orbital velocity and shock-layer temperature at that altitude.
- Evaluates the free-molecular drag coefficient as a function of the angle between the surface normal and the incoming flow.
- Prints a summary of the resulting drag coefficient and atmospheric properties.

Overall, the project evaluates the free-molecular drag coefficient together with the corresponding atmospheric properties for a set of user-specified flight conditions (altitude, incidence angle, and date). It does not perform orbital propagation or orbital decay simulation, but the resulting Cx and atmospheric properties can be used as a reusable component within larger spacecraft aerodynamics or orbital decay analysis workflows.

## 2. Main Features

- Interactive command-line workflow (`calculateDragCoefficient.m`) that prompts the user for altitude, incidence angle, date, and atmospheric model.
- Two selectable atmospheric models:
  - **CIRA** (COSPAR International Reference Atmosphere), implemented natively in MATLAB.
  - **NRLMSISE-00**, evaluated through a bundled Python port and invoked from MATLAB via `system()`.
- Historical space-weather data (F10.7 solar flux indices and Kp/Ap geomagnetic indices) read from a bundled CSV database (`atmosphere/common/space_weather.csv`), used to drive both atmospheric models.
- Closed-form evaluation of the free-molecular drag coefficient based on molecular speed ratios and the Sentman/Schaaf–Chambre-type formulation.
- Centralized physical constants (`core/physicalConstants.m`) shared across all calculations.
- Automatic MATLAB path configuration via `startup.m`.

## 3. Project Structure

```
drag-coefficient-calculator/
├── .gitignore
├── calculateDragCoefficient.m      # Main application entry point
├── startup.m                       # Adds all project folders to the MATLAB path
├── config/
│   └── inputConfig.m               # Collects user input (altitude, angle, date, model)
├── core/
│   ├── calculateCx.m               # Free-molecular drag coefficient computation
│   ├── physicalConstants.m         # Physical and Earth constants
│   └── printResults.m              # Formatted result output
└── atmosphere/
    ├── CIRA/
    │   ├── ciraMain.m              # Interface to the CIRA model
    │   ├── cira.m                  # CIRA-72 model implementation
    │   ├── ambar.m                 # Mean molecular mass profile
    │   ├── grav.m                  # Gravitational acceleration vs. altitude
    │   ├── tlocal.m                # Local temperature profile
    │   └── space_weather.csv       # Reference copy of the space-weather database; the shared copy under atmosphere/common/ is the one used at runtime
    ├── NRLMSISE/
    │   ├── nrlWrapper.m            # MATLAB interface to the Python NRLMSISE-00 port
    │   └── Python-NRLMSISE-00-master/
    │       ├── .gitignore
    │       ├── LICENSE
    │       ├── README              # Upstream port notes
    │       ├── nrl_query.py        # Command-line entry point invoked by MATLAB
    │       ├── nrlmsise_00.py      # NRLMSISE-00 model implementation
    │       ├── nrlmsise_00_data.py # Model coefficient tables
    │       ├── nrlmsise_00_header.py # Input/output/flag data structures
    │       ├── nrlmsise_00_test.py # Upstream reference/validation script
    │       └── test_nrl.py         # Upstream reference/validation script
    └── common/
        ├── spaceWeather.m          # Space-weather lookup used by both CIRA and NRLMSISE-00 paths
        └── space_weather.csv       # Historical space-weather database actually read by spaceWeather.m
```

## 4. Supported Atmospheric Models

### CIRA

The **COSPAR International Reference Atmosphere (CIRA-72)** model is implemented natively in MATLAB (`atmosphere/CIRA/cira.m`), following the original CIRA-72 formulation for exospheric and thermospheric density/temperature profiles. It computes:

- Exospheric temperature from solar and geomagnetic activity (`ciraMain.m` → `cira.m`).
- Local temperature via altitude-dependent profiles (`tlocal.m`).
- Mean molecular mass and gravitational acceleration profiles (`ambar.m`, `grav.m`).
- Atmospheric density through numerical (Simpson-type) integration of the barometric equation between 90 km and the requested altitude, including corrections for seasonal, solar, geomagnetic, and helium effects at high altitude.

The model is driven by historical daily and 81-day-averaged F10.7 solar flux and Kp geomagnetic index values, retrieved from `atmosphere/common/space_weather.csv` via `spaceWeather.m`.

### NRLMSISE-00

The **NRLMSISE-00** empirical atmospheric model is evaluated through a bundled Python port (`atmosphere/NRLMSISE/Python-NRLMSISE-00-master/`) of the reference C implementation by Dominik Brodowski. MATLAB invokes this model as an external process:

- `nrlWrapper.m` retrieves space-weather parameters (F10.7, F10.7A, Ap) for the requested date via `spaceWeather.m`.
- It builds and executes a system call to `nrl_query.py`, passing altitude, date/time, geodetic latitude/longitude, and space-weather indices as command-line arguments.
- The Python script runs the NRLMSISE-00 model (`nrlmsise_00.py`) and returns density, exospheric/local temperature, and derived mean molecular mass as a JSON payload, which MATLAB decodes with `jsondecode`.

If geodetic latitude/longitude are not supplied, `nrlWrapper.m` defaults both to 0°.

## 5. Theory Overview

### Free-Molecular Drag Coefficient

For a surface element in free-molecular flow, `core/calculateCx.m` evaluates the drag coefficient using the molecular speed ratio formulation:

1. **Orbital velocity** at the given altitude is computed from the circular orbit relation:

   `V = sqrt(mu / (Re + h))`

2. **Molecular speed ratio**, comparing orbital velocity to the thermal speed of the ambient gas:

   `S = V / sqrt(2 kB Tinf / m)`

   where `Tinf` is the exospheric temperature and `m` is the mean molecular mass of the atmosphere at the given altitude, converted to kilograms.

3. **Shock-layer temperature** `Tw` is obtained from an empirical cubic polynomial in altitude, hard-coded in `calculateCx.m`. A corresponding speed ratio `Sw` is computed at that temperature.

4. The drag coefficient is assembled from three terms depending on the angle `α` between the surface normal and the velocity vector:

   - `S1 = exp(-(S cos α)²)`
   - `S2 = √π · S · cos α · (1 + 1/(2S²)) · erf(S cos α)`
   - `S3 = (π S / Sw) · cos² α`

   combined as:

   `Cx = (2 / (√π S)) · (S1 + S2 + S3)`

   This form corresponds to the standard flat-plate/element free-molecular drag expression (Sentman's formulation, as adapted by Schaaf and Chambre) used in satellite aerodynamics.

   The presence of the shock-layer (wall) temperature term `S3` reflects the assumption of **diffuse molecular reflection with full thermal accommodation**: incident molecules are re-emitted from the surface with a Maxwellian distribution at the shock-layer temperature rather than being specularly reflected.

### Atmospheric Properties Used in the Calculation

For each evaluation, the selected atmospheric model returns:

- **Exospheric temperature** (`TEMP(1)`) — used to compute the ambient molecular speed ratio `S`.
- **Local temperature** (`TEMP(2)`) — reported alongside the results.
- **Mean molecular mass** (`AMMW`) — converted to kilograms using the atomic mass unit constant and used in the thermal speed calculation.
- **Atmospheric density** (`RHO`) — reported as part of the output, characterizing the ambient gas density at the requested altitude and date.

These properties are obtained consistently from either the CIRA or NRLMSISE-00 model, both of which are driven by the same historical space-weather database.

## 6. Installation

1. Ensure that MATLAB is installed and available.
2. Ensure a Python 3 interpreter is installed and available on the system `PATH` as `python` — this is required for the NRLMSISE-00 model, since `nrlWrapper.m` invokes it via `system()`.
3. Clone or copy this repository to a local directory.
4. Launch MATLAB and set the project root as the current folder (or add it to the path).

## 7. Requirements

- MATLAB, with the functions `datetime`, `juliandate`, `readtable`, `jsondecode`, and `system` available (the specific MATLAB release/toolbox requirements for `juliandate` were not verified as part of this project).
- Python 3, accessible via the `python` command on the system `PATH`, for the NRLMSISE-00 model path.
- The `atmosphere/common/space_weather.csv` file must remain in place, as both atmospheric models depend on it (via `spaceWeather.m`) for historical solar and geomagnetic activity data.

## 8. How to Run

From the MATLAB command window, with the project root as the current folder:

```matlab
calculateDragCoefficient
```

This will:

1. Run `startup.m` to add all project subfolders to the MATLAB path.
2. Prompt for the required inputs via `inputConfig.m`:
   - Geodetic altitude [km]
   - Angle between surface normal and velocity [deg]
   - Date (`yyyy-mm-dd`)
   - Atmospheric model selection (`1` = CIRA, `2` = NRLMSISE-00)
3. Compute the drag coefficient and atmospheric properties via `calculateCx.m`.
4. Print the results via `printResults.m`.

## 9. Example Workflow

```
=== Drag Coefficient Calculation ===

Geodetic altitude [km]: 400
Angle between surface normal and velocity [deg]: 0
Date [yyyy-mm-dd]: 2020-01-01

Available atmospheric models:
1 - CIRA
2 - NRLMSISE-00

Select model: 1
```

The requested date must be present in `atmosphere/common/space_weather.csv`, and the altitude must be at least 80 km (values between 0° and 180° are accepted for the incidence angle); otherwise `calculateCx.m` raises an error.

## 10. Output Description

`printResults.m` prints the following to the console:

- **Drag coefficient (Cx)** — dimensionless free-molecular drag coefficient for the specified angle of incidence.
- **Density** — ambient atmospheric density [kg/m³] at the requested altitude and date.
- **Exospheric temperature** [K] — from the selected atmospheric model.
- **Local temperature** [K] — from the selected atmospheric model.
- **Mean molecular mass** [amu] — of the ambient atmosphere at the requested altitude.

## 11. References

- Sentman, L. H., "Free Molecule Flow Theory and Its Application to the Determination of Aerodynamic Forces," Lockheed Missiles and Space Company, Technical Report LMSC-448514, 1961 (basis of the diffuse-reflection drag coefficient expression implemented in `calculateCx.m`).
- Schaaf, S. A., and Chambre, P. L., "Flow of Rarefied Gases," Princeton University Press, 1961 (general free-molecular flow theory).
- COSPAR International Reference Atmosphere (CIRA-72), as implemented in `atmosphere/CIRA/cira.m`.
- Picone, J. M., Hedin, A. E., Drob, D. P., and Aikin, A. C., "NRLMSISE-00 empirical model of the atmosphere: Statistical comparisons and scientific issues," *Journal of Geophysical Research*, 2002.
- NRLMSISE-00 Python port based on the C implementation by Dominik Brodowski (`atmosphere/NRLMSISE/Python-NRLMSISE-00-master/README`).
