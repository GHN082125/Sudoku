function comparison = benchmarkFallback()
%BENCHMARKFALLBACK Compare baseline generation with direct fallback.

    % Locate the benchmark and project directories
    benchmarkFolder = fileparts(mfilename('fullpath'));

    projectRoot = fileparts(benchmarkFolder);

    addpath(genpath(fullfile(projectRoot, 'src')));

    % Locate the published baseline measurements
    baselineFile = fullfile( ...
        projectRoot, ...
        'docs', ...
        'performance', ...
        'baselineMeasurements.csv');

    if ~isfile(baselineFile)

        error('Sudoku:MissingBaseline', ...
            'The baseline measurement file could not be found.');

    end

    % Read the original benchmark
    baseline = readtable(baselineFile, ...
        'TextType', 'string');

    % Load the game configuration
    config = getGameConfig();

    % Preserve the original random generator state
    previousState = rng;

    cleanup = onCleanup(@() rng(previousState));

    totalRuns = height(baseline);

    fallbackTimes = zeros(totalRuns, 1);

    fallbackSources = strings(totalRuns, 1);

    % Warm up the fallback generator
    rng(82125, 'twister');

    for level = 1:config.levelsPerDifficulty:config.totalLevels

        generateLevel(level, 0);

    end

    fprintf('\nDirect Fallback Benchmark\n');
    fprintf('-------------------------\n');

    % Repeat the baseline level and seed schedule
    for i = 1:totalRuns

        level = baseline.Level(i);
        seed = baseline.Seed(i);

        rng(seed, 'twister');

        % Measure direct fallback generation
        startTime = tic;

        [puzzle, solution, difficulty, source] = ...
            generateLevel(level, 0);

        fallbackTimes(i) = toc(startTime);

        fallbackSources(i) = string(source);

        % Validate the generated puzzle outside the timed section
        assert(strcmp(difficulty, getLevelDifficulty(level)));
        assert(isValidBoard(puzzle));
        assert(isValidBoard(solution));
        assert(countSolutions(puzzle) == 1);
        assert(isequal(solveSudoku(puzzle), solution));

        fprintf('[%3d/%3d] Level %2d | %-10s | %.4f s\n', ...
            i, totalRuns, level, source, fallbackTimes(i));

    end

    % Allocate comparison columns
    categoryCount = numel(config.difficulties);

    Difficulty = strings(categoryCount, 1);
    BaselineMean = zeros(categoryCount, 1);
    FallbackMean = zeros(categoryCount, 1);
    Speedup = zeros(categoryCount, 1);
    ReductionPercent = zeros(categoryCount, 1);

    RandomizedPercent = zeros(categoryCount, 1);
    CampaignPercent = zeros(categoryCount, 1);

    % Calculate the performance comparison
    for i = 1:categoryCount

        difficulty = string(config.difficulties{i});

        indices = baseline.Difficulty == difficulty;

        Difficulty(i) = difficulty;

        BaselineMean(i) = ...
            mean(baseline.TimeSeconds(indices));

        FallbackMean(i) = ...
            mean(fallbackTimes(indices));

        Speedup(i) = ...
            BaselineMean(i) / FallbackMean(i);

        ReductionPercent(i) = ...
            100 * (1 - FallbackMean(i) / BaselineMean(i));

        RandomizedPercent(i) = ...
            100 * mean(fallbackSources(indices) == "Randomized");

        CampaignPercent(i) = ...
            100 * mean(fallbackSources(indices) == "Campaign");

    end

    % Create the comparison table
    comparison = table( ...
        Difficulty, ...
        BaselineMean, ...
        FallbackMean, ...
        Speedup, ...
        ReductionPercent, ...
        RandomizedPercent, ...
        CampaignPercent);

    % Display the performance comparison
    fprintf('\nBaseline and Direct Fallback Comparison\n');

    disp(comparison);

    % Save individual fallback measurements
    measurements = baseline(:, ...
        {'Level', 'Difficulty', 'Seed'});

    measurements.Source = fallbackSources;

    measurements.TimeSeconds = fallbackTimes;

    % Create a local directory for generated benchmark results
    outputFolder = fullfile(benchmarkFolder, 'results');

    if ~isfolder(outputFolder)

        mkdir(outputFolder);

    end

    writetable(measurements, ...
        fullfile(outputFolder, 'fallbackMeasurements.csv'));

    writetable(comparison, ...
        fullfile(outputFolder, 'fallbackComparison.csv'));

end