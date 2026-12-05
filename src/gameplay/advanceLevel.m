function newState = advanceLevel(state)
%ADVANCELEVEL Advance to the next Sudoku campaign level.
%
%   The current puzzle must be completed successfully before
%   the player can advance to the next level.

    % Load the game configuration
    config = getGameConfig();

    % Prevent advancement after defeat or revelation
    if state.isGameOver || state.isRevealing || state.isRevealed

        error('Sudoku:InvalidAdvancement', ...
            'A revealed or failed puzzle cannot unlock the next level.');

    end

    % Verify successful completion
    if ~state.isCompleted || ~isequal(state.board, state.solution)

        error('Sudoku:IncompleteLevel', ...
            'The current level must be completed first.');

    end

    % Prevent advancement beyond the final level
    if state.level >= config.totalLevels

        error('Sudoku:CampaignCompleted', ...
            'The final campaign level has already been completed.');

    end

    % Initialise the next level
    newState = createGameState(state.level + 1);

end