function main()
%MAIN Launch the Sudoku application.

    % Determine the project root directory
    projectRoot = fileparts(mfilename('fullpath'));

    % Add all source directories to the MATLAB search path
    addpath(genpath(fullfile(projectRoot, 'src')));

    % Initialise random number generation
    rng('shuffle');

    % Launch the main menu
    mainMenu();

end