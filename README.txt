# Multisensor Platform for Spectroscopy

## Requirements

- Compatible Ocean Optics spectrometer.
- Ocean Optics Ocean Direct SDK (must be installed and have a valid license, as it is a paid product): https://www.oceanoptics.com/software/
- MATLAB (recommended version: R2021a or newer).
- Windows operating system.

## Installation and Setup

1. **Install the Ocean Direct SDK** following the manufacturer's instructions. Make sure the spectrometer is recognized by the Ocean Optics software.
2. **Clone or download this repository** to your computer.
3. Open MATLAB and set the project root folder as your working directory.
4. Add the `functions/` subfolders to the MATLAB path if needed (functions can be pasted directly to the main.mlapp folder):
   ```matlab
   addpath(genpath('functions'));
   ```
5. Connect the Ocean Optics spectrometer to your PC and ensure it is powered on.

## Usage

1. Run the main application `main.mlapp` from MATLAB to start the platform.
2. Follow the graphical interface instructions to capture spectra, configure parameters, and save results.
3. If you need to change motor or spectrometer settings, use the included auxiliary applications (`motorSettingsApp.mlapp`, `saveSpectrumSettingsApp.mlapp`, etc.).

## Important Notes

- The Ocean Direct SDK is essential for communication with the spectrometer. If it is not installed or the license is not valid, the platform will not work.
- Refer to the official Ocean Optics documentation for troubleshooting SDK installation or connection issues.

## Contact

For questions or support, contact vicsas10@gmail.com.