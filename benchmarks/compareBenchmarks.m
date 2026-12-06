function comparison = compareBenchmarks(baselineFile, updatedFile)
%COMPAREBENCHMARKS Compare two Sudoku generation benchmarks.

    % Read the measurement tables
    baseline = readtable(baselineFile, ...
        'TextType', 'string');

    updated = readtable(updatedFile, ...
        'TextType', 'string');

    % Verify that both benchmarks use the same measurement schedule
    if ~isequal(baseline.Level, updated.Level) || ...
            ~isequal(baseline.Seed, updated.Seed)

        error('Sudoku:IncompatibleBenchmarks', ...
            'Benchmark levels and random seeds must match.');

    end

    % Verify that difficulty assignments are unchanged
    if ~isequal(baseline.Difficulty, updated.Difficulty)

        error('Sudoku:DifficultyMismatch', ...
            'Benchmark difficulty assignments do not match.');

    end

    % Load the difficulty categories
    config = getGameConfig();

    categories = [config.difficulties, {'Overall'}];

    n = numel(categories);

    Difficulty = strings(n, 1);

    BaselineMean = zeros(n, 1);
    UpdatedMean = zeros(n, 1);

    Speedup = zeros(n, 1);
    ReductionPercent = zeros(n, 1);
    SameSourcePercent = zeros(n, 1);

    % Compare each category
    for i = 1:n

        Difficulty(i) = string(categories{i});

        if i == n

            indices = true(height(baseline), 1);

        else

            indices = baseline.Difficulty == Difficulty(i);

        end

        BaselineMean(i) = mean( ...
            baseline.TimeSeconds(indices));

        UpdatedMean(i) = mean( ...
            updated.TimeSeconds(indices));

        Speedup(i) = BaselineMean(i) / UpdatedMean(i);

        ReductionPercent(i) = ...
            100 * (1 - UpdatedMean(i) / BaselineMean(i));

        SameSourcePercent(i) = 100 * mean( ...
            baseline.Source(indices) == updated.Source(indices));

    end

    % Create the comparison table
    comparison = table( ...
        Difficulty, ...
        BaselineMean, ...
        UpdatedMean, ...
        Speedup, ...
        ReductionPercent, ...
        SameSourcePercent);

    disp(comparison);

end