function [state, message] = enterDigit(state, row, col, digit)
%ENTERDIGIT Process player input on the Sudoku board.
%
%   Inputs:
%       state   - Current game state
%       row     - Selected row between 1 and 9
%       col     - Selected column between 1 and 9
%       digit   - Digit between 0 and 9, where 0 clears the cell
%
%   Outputs:
%       state   - Updated game state
%       message - Feedback describing the action

    % Validate input coordinates and digit
    validateattributes(row, {'numeric'}, ...
        {'scalar', 'real', 'finite', 'integer', ...
         '>=', 1, '<=', 9});

    validateattributes(col, {'numeric'}, ...
        {'scalar', 'real', 'finite', 'integer', ...
         '>=', 1, '<=', 9});

    validateattributes(digit, {'numeric'}, ...
        {'scalar', 'real', 'finite', 'integer', ...
         '>=', 0, '<=', 9});

    % Prevent interaction during automatic solving
    if state.isSolving

        message = 'The solver is currently running.';
        return;

    end

    % Prevent interaction after revealing the solution
    if state.isRevealed

        message = 'Restart the level to play again.';
        return;

    end

    % Prevent interaction after completing the level
    if state.isCompleted

        message = 'This level has already been completed.';
        return;

    end

    % Update the selected cell
    state.selectedRow = row;
    state.selectedCol = col;

    % Protect original clues
    if state.fixedCells(row, col)

        message = 'Original clues cannot be changed.';
        return;

    end

    % Clear the selected cell and its pencil marks
    if digit == 0

        state.board(row, col) = 0;
        state.notes(row, col, :) = false;

        message = 'Cell cleared.';
        return;

    end

    % Process pencil marks
    if state.notesMode

        if state.board(row, col) ~= 0

            message = 'Pencil marks require an empty cell.';
            return;

        end

        state.notes(row, col, digit) = ...
            ~state.notes(row, col, digit);

        if state.notes(row, col, digit)

            message = 'Pencil mark added.';

        else

            message = 'Pencil mark removed.';

        end

        return;

    end

    % Store the previous value
    previousDigit = state.board(row, col);

    % Enter the new digit
    state.board(row, col) = digit;

    % Remove pencil marks from the selected cell
    state.notes(row, col, :) = false;

    % Check whether the entered digit is correct
    if digit ~= state.solution(row, col)

        if previousDigit ~= digit

            state.mistakes = state.mistakes + 1;

        end

        message = 'Incorrect digit. Try again.';
        return;

    end

    % Remove obsolete pencil marks from related cells
    state = removePeerNotes(state, row, col, digit);

    % Check whether the puzzle has been completed
    if isequal(state.board, state.solution)

        state.isCompleted = true;

        message = 'Congratulations! Level completed.';
        return;

    end

    message = 'Correct digit.';

end