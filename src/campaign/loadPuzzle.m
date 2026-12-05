function [puzzle, solution, difficulty] = loadPuzzle(level)
%LOADPUZZLE Load a Sudoku puzzle from the campaign database.
%
%   Input:
%       level      - Requested campaign level
%
%   Outputs:
%       puzzle     - Initial Sudoku board
%       solution   - Completed Sudoku board
%       difficulty - Difficulty classification

    % Load the game configuration
    config = getGameConfig();

    % Validate the requested level
    validateattributes(level, {'numeric'}, ...
        {'scalar', 'real', 'finite', 'integer', ...
         '>=', 1, '<=', config.totalLevels});

    % Locate the project root directory
    projectFolder = getProjectRoot();

    % Locate the campaign database
    filePath = fullfile(projectFolder, 'data', 'puzzles.csv');

    % Verify that the database exists
    if ~isfile(filePath)

        error('Sudoku:MissingCampaign', ...
            'The campaign database could not be found.');

    end

    % Configure CSV import
    options = detectImportOptions(filePath);

    options = setvartype(options, ...
        {'Difficulty', 'Puzzle', 'Solution'}, 'string');

    % Read the campaign database
    campaign = readtable(filePath, options);

    % Locate the requested level
    index = find(campaign.Level == level);

    if numel(index) ~= 1

        error('Sudoku:InvalidLevel', ...
            'The requested level is missing or duplicated.');

    end

    % Decode the stored boards
    puzzle = decodeBoard(campaign.Puzzle(index));

    solution = decodeBoard(campaign.Solution(index));

    difficulty = char(campaign.Difficulty(index));

    % Verify consistency between the puzzle and its solution
    if any(solution(:) == 0) || ...
            ~isequal(puzzle(puzzle ~= 0), solution(puzzle ~= 0))

        error('Sudoku:InvalidCampaign', ...
            'The puzzle and solution are inconsistent.');

    end

end