function profileGeneration(level, seed)
%PROFILEGENERATION Profile Sudoku generation using a reproducible seed.
%
%   Inputs:
%       level - Campaign level to generate
%       seed  - Random number generator seed

    % Locate the project root
    benchmarkFolder = fileparts(mfilename('fullpath'));

    projectRoot = fileparts(benchmarkFolder);

    % Configure the MATLAB search path
    addpath(genpath(fullfile(projectRoot, 'src')));

    % Load the game configuration
    config = getGameConfig();

    % Validate the requested level
    validateattributes(level, {'numeric'}, ...
        {'scalar', 'real', 'finite', 'integer', ...
         '>=', 1, '<=', config.totalLevels});

    % Validate the random seed
    validateattributes(seed, {'numeric'}, ...
        {'scalar', 'real', 'finite', 'integer', ...
         'nonnegative', '<=', 2^32 - 1});

    % Preserve the original random generator state
    previousState = rng;

    cleanup = onCleanup(@() rng(previousState));

    % Initialise reproducible random generation
    rng(seed, 'twister');

    fprintf('\nSudoku Generation Profiler\n');
    fprintf('--------------------------\n');
    fprintf('Level: %d\n', level);
    fprintf('Seed: %d\n', seed);
    fprintf('Difficulty: %s\n\n', getLevelDifficulty(level));

    % Start profiling
    profile on;

    try

        [puzzle, solution, difficulty, source] = ...
            generateLevel(level);

    catch exception

        profile off;

        rethrow(exception);

    end

    % Stop profiling before validation
    profile off;

    % Verify the generated puzzle
    assert(isValidBoard(puzzle));
    assert(isValidBoard(solution));
    assert(countSolutions(puzzle) == 1);
    assert(isequal(solveSudoku(puzzle), solution));
    assert(strcmp(evaluateDifficulty(puzzle), difficulty));

    % Display generation information
    fprintf('Generation source: %s\n', source);
    fprintf('Number of clues: %d\n', nnz(puzzle));

    % Display the MATLAB Profiler
    profile viewer;

end