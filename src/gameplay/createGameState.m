function state = createGameState(level)
%CREATEGAMESTATE Initialise the game state for a campaign level.
%
%   Input:
%       level - Campaign level between 1 and 20
%
%   Output:
%       state - Structure containing the current game state

    % Generate a puzzle for the requested level
    [puzzle, solution, difficulty, source] = generateLevel(level);

    % Store campaign information
    state.level = level;
    state.difficulty = difficulty;
    state.source = source;

    % Store the original puzzle and its solution
    state.initialBoard = puzzle;
    state.solution = solution;

    % Initialise the playable board
    state = restartLevel(state);

end