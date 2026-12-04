function [incorrectCells, message] = checkBoard(state)
%CHECKBOARD Evaluate the current Sudoku board.
%
%   Outputs:
%       incorrectCells - Logical matrix identifying incorrect entries
%       message        - Feedback describing the board status

    % Identify filled cells that differ from the solution
    incorrectCells = ...
        state.board ~= 0 & state.board ~= state.solution;

    % Count incorrect and empty cells
    incorrectCount = nnz(incorrectCells);
    emptyCount = nnz(state.board == 0);

    % Handle a revealed solution
    if state.isRevealed

        message = 'Solution revealed. Restart to try again.';
        return;

    end

    % Report incorrect entries
    if incorrectCount == 1

        message = 'There is 1 incorrect digit.';
        return;

    elseif incorrectCount > 1

        message = sprintf( ...
            'There are %d incorrect digits.', incorrectCount);

        return;

    end

    % Check for a completed board
    if emptyCount == 0

        message = 'Congratulations! Level completed.';
        return;

    end

    % Report remaining empty cells
    if emptyCount == 1

        message = 'All entries are correct. 1 cell remaining.';

    else

        message = sprintf( ...
            'All entries are correct. %d cells remaining.', ...
            emptyCount);

    end

end