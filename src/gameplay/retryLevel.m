function newState = retryLevel(state)
%RETRYLEVEL Start another puzzle at the current campaign level.
%
%   The new puzzle must differ from the previous puzzle.

    % Only allow retries after losing the level
    if ~state.isGameOver

        error('Sudoku:RetryUnavailable', ...
            'A level can only be retried after game over.');

    end

    % Prevent retries during solution revelation
    if state.isRevealing

        error('Sudoku:RevealInProgress', ...
            'Wait until the solution has been revealed.');

    end

    % Generate a different puzzle at the same level
    newState = createGameState(state.level, state.initialBoard);

end