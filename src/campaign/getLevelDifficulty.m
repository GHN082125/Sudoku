function difficulty = getLevelDifficulty(level)
%GETLEVELDIFFICULTY Return the difficulty associated with a level.

    % Load the game configuration
    config = getGameConfig();

    % Validate the requested level
    validateattributes(level, {'numeric'}, ...
        {'scalar', 'real', 'finite', 'integer', ...
         '>=', 1, '<=', config.totalLevels});

    % Determine the corresponding difficulty category
    index = ceil(double(level) / config.levelsPerDifficulty);

    difficulty = config.difficulties{index};

end