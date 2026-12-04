function exportCampaign(campaign)
%EXPORTCAMPAIGN Export the ordered Sudoku campaign to CSV.

    difficulties = {'Easy', 'Medium', 'Hard', 'Extreme'};

    % Verify the total number of levels
    if numel(campaign) ~= 20

        error('Sudoku:IncompleteCampaign', ...
            'The campaign must contain exactly 20 puzzles.');

    end

    % Prepare the output columns
    Level = (1:20).';

    Difficulty = strings(20, 1);
    Puzzle = strings(20, 1);
    Solution = strings(20, 1);

    currentLevel = 1;

    % Process difficulties in ascending order
    for i = 1:numel(difficulties)

        indices = strcmp( ...
            {campaign.difficulty}, difficulties{i});

        group = campaign(indices);

        % Verify the number of puzzles in this group
        if numel(group) ~= 5

            error('Sudoku:InvalidCampaign', ...
                'Each difficulty must contain exactly five puzzles.');

        end

        % Sort puzzles by their difficulty score
        [~, order] = sort([group.score]);

        group = group(order);

        for j = 1:numel(group)

            Difficulty(currentLevel) = string(group(j).difficulty);

            Puzzle(currentLevel) = ...
                string(encodeBoard(group(j).puzzle));

            Solution(currentLevel) = ...
                string(encodeBoard(group(j).solution));

            currentLevel = currentLevel + 1;

        end

    end

    % Create the campaign table
    campaignTable = table(Level, Difficulty, Puzzle, Solution);

    % Locate the project root directory
    projectFolder = getProjectRoot();

    % Define the campaign output file
    outputFile = fullfile(projectFolder, 'data', 'puzzles.csv');

    % Prevent accidental replacement of the campaign
    if isfile(outputFile)

        error('Sudoku:CampaignExists', ...
            'puzzles.csv already exists.');

    end

    writetable(campaignTable, outputFile);

    fprintf('Campaign exported to:\n%s\n', outputFile);

end