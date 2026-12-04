function state = restartLevel(state)
%RESTARTLEVEL Reset the current Sudoku level.
%
%   Restores the original puzzle while preserving the level,
%   difficulty, solution and generation source.

    % Restore the original puzzle
    state.board = state.initialBoard;

    % Restore original clue protection
    state.fixedCells = state.initialBoard ~= 0;

    % Clear all pencil marks
    state.notes = false(9, 9, 9);

    % Select the first editable cell
    [row, col] = find(state.initialBoard == 0, 1);

    if isempty(row)

        error('Sudoku:InvalidPuzzle', ...
            'The puzzle contains no editable cells.');

    end

    state.selectedRow = row;
    state.selectedCol = col;

    % Reset gameplay information
    state.mistakes = 0;
    state.notesMode = false;

    % Reset game status
    state.isCompleted = false;
    state.isRevealed = false;
    state.isSolving = false;

end