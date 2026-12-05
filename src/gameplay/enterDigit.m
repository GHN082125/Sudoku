function [state, message] = enterDigit(state, row, col, digit)
%ENTERDIGIT Process player input on the Sudoku board.
%
%   A level ends when the player completes the puzzle
%   or reaches the maximum number of mistakes.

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

    % Prevent interaction during solution revelation
    if state.isRevealing

        message = 'Revealing the solution.';
        return;

    end

    % Prevent interaction after defeat
    if state.isGameOver || state.isRevealed

        message = 'Game over. Try again to play a new puzzle.';
        return;

    end

    % Prevent interaction after victory
    if state.isCompleted

        message = 'Level completed.';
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

    % Clear the selected cell
    if digit == 0

        state.board(row, col) = 0;

        message = 'Cell cleared.';
        return;

    end

    % Store the previous digit
    previousDigit = state.board(row, col);

    % Enter the new digit
    state.board(row, col) = digit;

    % Handle an incorrect digit
    if digit ~= state.solution(row, col)

        % Avoid counting repeated identical mistakes
        if previousDigit ~= digit

            state.mistakes = state.mistakes + 1;

        end

        % Check whether the player has lost
        if state.mistakes >= state.maxMistakes

            state.isGameOver = true;

            message = 'Game over. You have reached the mistake limit.';
            return;

        end

        % Display remaining attempts
        remaining = state.maxMistakes - state.mistakes;

        if remaining == 1

            message = 'Incorrect digit. One attempt remaining.';

        else

            message = sprintf( ...
                'Incorrect digit. %d attempts remaining.', ...
                remaining);

        end

        return;

    end

    % Check for successful completion
    if isequal(state.board, state.solution)

        state.isCompleted = true;

        message = 'Congratulations! Level completed.';
        return;

    end

    message = 'Correct digit.';

end