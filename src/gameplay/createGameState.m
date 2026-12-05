function state = createGameState(level, previousPuzzle)
%CREATEGAMESTATE Initialise a new Sudoku game level.
%
%   Inputs:
%       level          - Current campaign level
%       previousPuzzle - Optional puzzle to exclude when retrying
%
%   Output:
%       state          - Initialised game state

    % Load the game configuration
    config = getGameConfig();

    % Allow normal level creation without a previous puzzle
    if nargin < 2

        previousPuzzle = [];

    end

    % Generate a puzzle for the requested level
    [puzzle, solution, difficulty, source] = generateLevel(level);

    % Prevent repetition of the previous puzzle
    if isequal(puzzle, previousPuzzle)

        % Identify campaign levels with the same difficulty
        groupSize = config.levelsPerDifficulty;

        firstLevel = groupSize * ...
            floor((double(level) - 1) / groupSize) + 1;

        lastLevel = firstLevel + groupSize - 1;

        availableLevels = firstLevel:lastLevel;

        % Search the available levels in random order
        availableLevels = availableLevels(randperm(groupSize));

        for candidateLevel = availableLevels

            [candidate, candidateSolution, candidateDifficulty] = ...
                loadPuzzle(candidateLevel);

            if ~isequal(candidate, previousPuzzle) && ...
                    strcmp(candidateDifficulty, difficulty)

                puzzle = candidate;
                solution = candidateSolution;

                source = 'Campaign';

                break;

            end

        end

        % Ensure that the replacement succeeded
        if isequal(puzzle, previousPuzzle)

            error('Sudoku:RepeatedPuzzle', ...
                'Unable to obtain a different puzzle.');

        end

    end

    % Store campaign information
    state.level = level;
    state.difficulty = difficulty;
    state.source = source;

    % Store Sudoku boards
    state.initialBoard = puzzle;
    state.board = puzzle;
    state.solution = solution;

    % Protect original clues
    state.fixedCells = puzzle ~= 0;

    % Select the first editable cell
    [row, col] = find(puzzle == 0, 1);

    if isempty(row)

        error('Sudoku:InvalidPuzzle', ...
            'The puzzle contains no editable cells.');

    end

    state.selectedRow = row;
    state.selectedCol = col;

    % Initialise mistake limits
    state.mistakes = 0;
    state.maxMistakes = config.maxMistakes;

    % Initialise gameplay status
    state.isCompleted = false;
    state.isGameOver = false;
    state.isRevealing = false;
    state.isRevealed = false;

end