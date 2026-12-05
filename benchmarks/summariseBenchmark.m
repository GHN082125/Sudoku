function summary = summariseBenchmark(results)
%SUMMARISEBENCHMARK Summarise Sudoku generation measurements.

    % Load campaign configuration
    config = getGameConfig();

    difficulties = config.difficulties;

    categoryCount = numel(difficulties);

    % Allocate summary columns
    Difficulty = strings(categoryCount, 1);
    Samples = zeros(categoryCount, 1);

    MeanTime = zeros(categoryCount, 1);
    MedianTime = zeros(categoryCount, 1);
    MinimumTime = zeros(categoryCount, 1);
    MaximumTime = zeros(categoryCount, 1);
    P95Time = zeros(categoryCount, 1);

    MeanClues = zeros(categoryCount, 1);

    GeneratedPercent = zeros(categoryCount, 1);
    RandomizedPercent = zeros(categoryCount, 1);
    CampaignPercent = zeros(categoryCount, 1);

    % Process each difficulty category
    for i = 1:categoryCount

        difficulty = difficulties{i};

        % Select measurements from the current category
        indices = results.Difficulty == string(difficulty);

        group = results(indices, :);

        if isempty(group)

            error('Sudoku:MissingBenchmarkData', ...
                'No measurements were found for %s.', difficulty);

        end

        times = group.TimeSeconds;

        % Calculate timing statistics
        Difficulty(i) = string(difficulty);

        Samples(i) = numel(times);

        MeanTime(i) = mean(times);
        MedianTime(i) = median(times);
        MinimumTime(i) = min(times);
        MaximumTime(i) = max(times);

        % Calculate the nearest-rank 95th percentile
        sortedTimes = sort(times);

        percentileIndex = ceil(0.95 * numel(sortedTimes));

        P95Time(i) = sortedTimes(percentileIndex);

        % Calculate the average clue count
        MeanClues(i) = mean(group.Clues);

        % Calculate generation source percentages
        GeneratedPercent(i) = ...
            100 * mean(group.Source == "Generated");

        RandomizedPercent(i) = ...
            100 * mean(group.Source == "Randomized");

        CampaignPercent(i) = ...
            100 * mean(group.Source == "Campaign");

    end

    % Create the summary table
    summary = table( ...
        Difficulty, ...
        Samples, ...
        MeanTime, ...
        MedianTime, ...
        MinimumTime, ...
        MaximumTime, ...
        P95Time, ...
        MeanClues, ...
        GeneratedPercent, ...
        RandomizedPercent, ...
        CampaignPercent);

    % Display timing statistics
    fprintf('\nGeneration Time Summary (seconds)\n');

    disp(summary(:, { ...
        'Difficulty', ...
        'Samples', ...
        'MeanTime', ...
        'MedianTime', ...
        'MinimumTime', ...
        'MaximumTime', ...
        'P95Time'}));

    % Display generation source statistics
    fprintf('\nGeneration Source Summary (percent)\n');

    disp(summary(:, { ...
        'Difficulty', ...
        'GeneratedPercent', ...
        'RandomizedPercent', ...
        'CampaignPercent', ...
        'MeanClues'}));

end