function difficulty = getLevelDifficulty(level)
%GETLEVELDIFFICULTY Return the difficulty associated with a level.

    % Validate the requested level
    validateattributes(level, {'numeric'}, ...
        {'scalar', 'real', 'finite', 'integer', ...
         '>=', 1, '<=', 20});

    % Define difficulty categories
    difficulties = {'Easy', 'Medium', 'Hard', 'Extreme'};

    % Determine the corresponding difficulty
    index = ceil(double(level) / 5);

    difficulty = difficulties{index};

end