function [incorrectCells, message] = checkBoard(state)
%CHECKBOARD Evaluate the current Sudoku board and game status.

    % Identify incorrect player entries
    incorrectCells = ...
        state.board ~= 0 & state.board ~= state.solution;

    % Handle solution revelation
    if state.isRevealing

        message = 'Revealing the solution.';
        return;

    end

    if state.isRevealed

        message = 'Solution revealed. Try again with a new puzzle.';
        return;

    end

    % Handle defeat
    if state.isGameOver

        message = 'Game over. You have reached the mistake limit.';
        return;

    end

    % Handle victory
    if state.isCompleted

        message = 'Congratulations! Level completed.';
        return;

    end

    % Count incorrect entries
    incorrectCount = nnz(incorrectCells);

    if incorrectCount == 1

        message = 'There is one incorrect digit.';
        return;

    elseif incorrectCount > 1

        message = sprintf( ...
            'There are %d incorrect digits.', incorrectCount);

        return;

    end

    % Count remaining empty cells
    emptyCount = nnz(state.board == 0);

    if emptyCount == 1

        message = 'Only one cell remaining.';

    else

        message = sprintf( ...
            '%d empty cells remaining.', emptyCount);

    end

end