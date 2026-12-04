function state = createGameState(level)
%CREATEGAMESTATE Initialise the game state for a campaign level.
%
%   Input:
%       level - Campaign level between 1 and 20
%
%   Output:
%       state - Structure containing the current game state

    % Generate a puzzle for the requested level
    [puzzle, solution, difficulty, source] = generateLevel(level);

    % Store campaign information
    state.level = level;
    state.difficulty = difficulty;
    state.source = source;

    % Store Sudoku boards
    state.initialBoard = puzzle;
    state.board = puzzle;
    state.solution = solution;

    % Identify immutable cells
    state.fixedCells = puzzle ~= 0;

    % Initialise pencil marks
    state.notes = false(9, 9, 9);

    % Select an editable cell
    [row, col] = find(puzzle == 0, 1);

    if isempty(row)

        error('Sudoku:InvalidPuzzle', ...
            'The puzzle contains no editable cells.');

    end

    state.selectedRow = row;
    state.selectedCol = col;

    % Initialise gameplay information
    state.mistakes = 0;
    state.notesMode = false;

    % Initialise game status
    state.isCompleted = false;
    state.isRevealed = false;
    state.isSolving = false;

end