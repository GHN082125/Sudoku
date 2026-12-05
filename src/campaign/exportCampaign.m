function exportCampaign(campaign)
%EXPORTCAMPAIGN Export the ordered Sudoku campaign to CSV.

    % Load the game configuration
    config = getGameConfig();

    difficulties = config.difficulties;
    totalLevels = config.totalLevels;

    % Verify the total number of levels
    if numel(campaign) ~= totalLevels

        error('Sudoku:IncompleteCampaign', ...
            'The campaign must contain exactly %d puzzles.', ...
            totalLevels);

    end

    % Prepare the output columns
    Level = (1:totalLevels).';

    Difficulty = strings(totalLevels, 1);
    Puzzle = strings(totalLevels, 1);
    Solution = strings(totalLevels, 1);

    currentLevel = 1;

    % Process difficulties in ascending order
    for i = 1:numel(difficulties)

        indices = strcmp( ...
            {campaign.difficulty}, difficulties{i});

        group = campaign(indices);

        % Verify the number of puzzles in this group
        if numel(group) ~= config.levelsPerDifficulty

            error('Sudoku:InvalidCampaign', ...
                'Each difficulty must contain exactly %d puzzles.', ...
                config.levelsPerDifficulty);

        end

        % Sort puzzles by their difficulty score
        [~, order] = sort([group.score]);

        group = group(order);

        for j = 1:numel(group)

            Difficulty(currentLevel) = ...
                string(group(j).difficulty);

            Puzzle(currentLevel) = ...
                string(encodeBoard(group(j).puzzle));

            Solution(currentLevel) = ...
                string(encodeBoard(group(j).solution));

            currentLevel = currentLevel + 1;

        end

    end

    % Create the campaign table
    campaignTable = table(Level, Difficulty, Puzzle, Solution);

    % Locate the campaign output file
    outputFile = fullfile( ...
        getProjectRoot(), 'data', 'puzzles.csv');

    % Prevent accidental replacement of the campaign
    if isfile(outputFile)

        error('Sudoku:CampaignExists', ...
            'puzzles.csv already exists.');

    end

    writetable(campaignTable, outputFile);

    fprintf('Campaign exported to:\n%s\n', outputFile);

end