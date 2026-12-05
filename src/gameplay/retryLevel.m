function newState = retryLevel(state)
%RETRYLEVEL Start a different puzzle at the current campaign level.
%
%   Retrying is available only after defeat and completion
%   of the solution revelation.

    % Require a failed attempt
    if ~state.isGameOver

        error('Sudoku:RetryUnavailable', ...
            'A level can only be retried after game over.');

    end

    % Prevent retries during solution revelation
    if state.isRevealing

        error('Sudoku:RevealInProgress', ...
            'Wait until the solution has been revealed.');

    end

    % Require completion of solution revelation
    if ~state.isRevealed

        error('Sudoku:RevealRequired', ...
            'The solution must be revealed before retrying.');

    end

    % Generate a different puzzle at the same level
    newState = createGameState( ...
        state.level, state.initialBoard);

end