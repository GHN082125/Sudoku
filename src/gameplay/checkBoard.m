function [incorrectCells, message] = checkBoard(state)
%CHECKBOARD Evaluate the current Sudoku board and game status.

    % Identify incorrect entries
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

    % Handle successful completion
    if state.isCompleted

        message = 'Congratulations! Level completed.';
        return;

    end

    % Count remaining mistakes
    remaining = state.maxMistakes - state.mistakes;

    % Report incorrect entries
    if any(incorrectCells(:))

        if remaining == 1

            message = 'Incorrect digit. One attempt remaining.';

        else

            message = sprintf( ...
                'Incorrect digits detected. %d attempts remaining.', ...
                remaining);

        end

        return;

    end

    % Report remaining empty cells
    emptyCount = nnz(state.board == 0);

    if emptyCount == 1

        message = 'Only one cell remaining.';

    else

        message = sprintf('%d cells remaining.', emptyCount);

    end

end