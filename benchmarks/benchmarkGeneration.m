function results = benchmarkGeneration(repetitions)
%BENCHMARKGENERATION Measure Sudoku level generation performance.
%
%   Input:
%       repetitions - Number of measurements per campaign level
%
%   Output:
%       results     - Table containing individual measurements

    % Default to five measurements per level
    if nargin < 1

        repetitions = 5;

    end

    % Validate the number of repetitions
    validateattributes(repetitions, {'numeric'}, ...
        {'scalar', 'real', 'finite', 'integer', 'positive'});

    repetitions = double(repetitions);

    % Locate the project root
    benchmarkFolder = fileparts(mfilename('fullpath'));
    projectRoot = fileparts(benchmarkFolder);

    % Configure the MATLAB search path
    addpath(genpath(fullfile(projectRoot, 'src')));

    % Load the campaign configuration
    config = getGameConfig();

    totalLevels = config.totalLevels;
    totalRuns = totalLevels * repetitions;

    % Preserve the original random number generator state
    previousState = rng;
    cleanup = onCleanup(@() rng(previousState));

    % Initialise reproducible benchmark settings
    rng(82125, 'twister');

    % Allocate measurement arrays
    Level = zeros(totalRuns, 1);
    Difficulty = strings(totalRuns, 1);
    Source = strings(totalRuns, 1);
    Seed = zeros(totalRuns, 1);
    TimeSeconds = zeros(totalRuns, 1);
    Clues = zeros(totalRuns, 1);

    % Prepare a balanced, randomised execution order
    levels = repmat(1:totalLevels, 1, repetitions);
    levels = levels(randperm(totalRuns));

    % Assign independent reproducible seeds
    seeds = randi([1, 1000000000], totalRuns, 1);

    fprintf('\nSudoku Generation Benchmark\n');
    fprintf('---------------------------\n');
    fprintf('Campaign levels: %d\n', totalLevels);
    fprintf('Repetitions per level: %d\n', repetitions);
    fprintf('Total measurements: %d\n\n', totalRuns);

    % Warm up the generator for each difficulty category
    fprintf('Warming up the generator...\n');

    for level = 1:config.levelsPerDifficulty:totalLevels

        generateLevel(level);

    end

    fprintf('Warm-up completed.\n\n');

    % Measure individual generation calls
    for i = 1:totalRuns

        level = levels(i);

        % Reset the random generator for this measurement
        rng(seeds(i), 'twister');

        % Measure generation time
        startTime = tic;

        [puzzle, ~, difficulty, source] = generateLevel(level);

        elapsedTime = toc(startTime);

        % Store measurement results
        Level(i) = level;
        Difficulty(i) = string(difficulty);
        Source(i) = string(source);
        Seed(i) = seeds(i);
        TimeSeconds(i) = elapsedTime;
        Clues(i) = nnz(puzzle);

        % Display progress
        fprintf(['[%3d/%3d] Level %2d | %-7s | ' ...
            '%-10s | %.4f s | %2d clues\n'], ...
            i, totalRuns, level, difficulty, ...
            source, elapsedTime, Clues(i));

    end

    % Create the result table
    results = table( ...
        Level, Difficulty, Source, Seed, TimeSeconds, Clues);

    fprintf('\nBenchmark completed.\n');
    fprintf('Total measured generation time: %.2f seconds\n', ...
        sum(TimeSeconds));

end