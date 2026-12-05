function state = moveSelection(state, rowOffset, colOffset)
%MOVESELECTION Move the selected cell within the Sudoku board.
%
%   Inputs:
%       state     - Current game state
%       rowOffset - Vertical movement
%       colOffset - Horizontal movement

    % Prevent movement after the level has ended
    if state.isCompleted || state.isGameOver || ...
            state.isRevealing || state.isRevealed

        return;

    end

    % Calculate the new coordinates
    newRow = state.selectedRow + rowOffset;
    newCol = state.selectedCol + colOffset;

    % Restrict movement to the board boundaries
    state.selectedRow = max(1, min(9, newRow));
    state.selectedCol = max(1, min(9, newCol));

end