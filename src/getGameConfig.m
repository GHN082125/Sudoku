function config = getGameConfig()
%GETGAMECONFIG Return shared Sudoku game configuration.
%
%   Centralises campaign settings, gameplay rules and animation
%   parameters used throughout the application.

    % Campaign difficulty categories
    config.difficulties = { ...
        'Easy', ...
        'Medium', ...
        'Hard', ...
        'Extreme'};

    % Number of levels in each difficulty category
    config.levelsPerDifficulty = 5;

    % Calculate the total campaign length
    config.totalLevels = ...
        numel(config.difficulties) * config.levelsPerDifficulty;

    % Maximum mistakes allowed per attempt
    config.maxMistakes = 3;

    % Solution revelation duration in seconds
    config.revealDuration = 1.8;

end