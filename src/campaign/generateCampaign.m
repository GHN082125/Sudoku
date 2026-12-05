function campaign = generateCampaign(maxAttempts, useReferences)
%GENERATECAMPAIGN Collect puzzles for the Sudoku campaign.
%
%   generateCampaign(100, false)
%       Generate all puzzles through the MATLAB generator.
%
%   generateCampaign(100, true)
%       Include the verified Extreme reference candidates.
%
%   Progress is saved between calls.

    % Default parameters
    if nargin < 1
        maxAttempts = 100;
    end

    if nargin < 2
        useReferences = false;
    end

    validateattributes(maxAttempts, {'numeric'}, ...
        {'scalar', 'integer', 'nonnegative', 'finite'});

    % Load campaign configuration
    config = getGameConfig();

    difficulties = config.difficulties;
    levelsPerDifficulty = config.levelsPerDifficulty;
    totalLevels = config.totalLevels;

    levelsPerDifficulty = 5;

    % Define the checkpoint location
    saveFolder = fullfile(prefdir, 'SudokuDevelopment');

    if ~isfolder(saveFolder)
        mkdir(saveFolder);
    end

    checkpoint = fullfile(saveFolder, 'campaignProgress.mat');

    % Preserve the user's random number generator state
    previousState = rng;

    cleanup = onCleanup(@() rng(previousState));

    % Load existing progress
    if isfile(checkpoint)

        data = load(checkpoint);

        campaign = data.campaign;
        totalAttempts = data.totalAttempts;

        rng(data.randomState);

        disp('Previous campaign progress loaded.');

    else

        % Initialize a new campaign
        campaign = struct( ...
            'difficulty', {}, ...
            'puzzle', {}, ...
            'solution', {}, ...
            'score', {});

        totalAttempts = 0;

        rng(82125, 'twister');

        disp('New campaign initialized.');

    end

    % Optionally include Extreme reference puzzles
    if useReferences

        references = extremeCandidates();

        for i = 1:numel(references)

            puzzle = decodeBoard(references{i});

            [solution, solved] = solveSudoku(puzzle);

            if solved
                acceptPuzzle(puzzle, solution);
            end

        end

    end

    % Generate additional puzzles
    for attempt = 1:maxAttempts

        counts = getCounts();

        % Stop when all 20 levels have been collected
        if all(counts == levelsPerDifficulty)
            break;
        end

        % Select a target clue count
        if counts(1) < levelsPerDifficulty

            targetClues = randi([38, 45]);

        elseif counts(2) < levelsPerDifficulty

            targetClues = randi([30, 35]);

        else

            targetClues = randi([24, 29]);

        end

        % Generate a unique puzzle
        [puzzle, solution] = generatePuzzle(targetClues);

        totalAttempts = totalAttempts + 1;

        % Evaluate and potentially retain the puzzle
        acceptPuzzle(puzzle, solution);

        % Save intermediate progress
        if mod(totalAttempts, 10) == 0

            saveCheckpoint();

            fprintf('Completed %d generation attempts.\n', ...
                totalAttempts);

        end

    end

    % Save the final state
    saveCheckpoint();

    % Display campaign progress
    counts = getCounts();

    fprintf('\nCampaign progress\n');

    for i = 1:numel(difficulties)

        fprintf('%s: %d/%d\n', ...
            difficulties{i}, ...
            counts(i), ...
            levelsPerDifficulty);

    end

    fprintf('Total levels: %d/%d\n', ...
        numel(campaign), totalLevels);
    fprintf('Generation attempts: %d\n', totalAttempts);

    if numel(campaign) == totalLevels
        disp('All campaign puzzles have been collected.');
    else
        disp('Run generateCampaign again to continue.');
    end


    function acceptPuzzle(board, answer)
    % Retain an eligible puzzle.

        % Reject cyclic solutions
        if isCyclicBoard(answer)
            return;
        end

        % Reject duplicate puzzles and solutions
        for k = 1:numel(campaign)

            if isequal(board, campaign(k).puzzle) || ...
                    isequal(answer, campaign(k).solution)

                return;

            end

        end

        % Evaluate the puzzle
        [difficulty, stats] = evaluateDifficulty(board);

        % Reject unsupported difficulty levels
        index = find(strcmp(difficulties, difficulty), 1);

        if isempty(index)
            return;
        end

        % Reject puzzles from completed difficulty groups
        currentCounts = getCounts();

        if currentCounts(index) >= levelsPerDifficulty
            return;
        end

        % Calculate a heuristic score for ordering levels
        score = stats.nakedSingles ...
              + 3 * stats.hiddenSingles ...
              + 6 * stats.pointing ...
              + 6 * stats.claiming ...
              + 8 * stats.nakedPairs ...
              + 10 * stats.hiddenPairs ...
              + 15 * stats.xWings;

        % Store the accepted puzzle
        entry.difficulty = difficulty;
        entry.puzzle = board;
        entry.solution = answer;
        entry.score = score;

        campaign(end + 1) = entry;

        fprintf('Accepted %s puzzle. Total: %d/%d\n', ...
            difficulty, numel(campaign), totalLevels);

        saveCheckpoint();

    end


    function counts = getCounts()
    % Count the collected puzzles in each difficulty group.

        counts = zeros(1, numel(difficulties));

        for k = 1:numel(difficulties)

            counts(k) = sum(strcmp( ...
                {campaign.difficulty}, difficulties{k}));

        end

    end


    function saveCheckpoint()
    % Save campaign generation progress.

        randomState = rng;

        save(checkpoint, ...
            'campaign', ...
            'totalAttempts', ...
            'randomState');

    end

end