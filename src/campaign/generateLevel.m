function [puzzle, solution, difficulty, source] = ...
    generateLevel(level, maxAttempts)
%GENERATELEVEL Generate a puzzle for a specified campaign level.
%
%   The function attempts fresh puzzle generation before
%   falling back to a randomized campaign puzzle.

    % Determine the required difficulty
    difficulty = getLevelDifficulty(level);

    % Configure generation parameters
    switch difficulty

        case 'Easy'

            clueRange = [38, 45];
            defaultAttempts = 3;

        case 'Medium'

            clueRange = [30, 35];
            defaultAttempts = 5;

        case 'Hard'

            clueRange = [24, 29];
            defaultAttempts = 5;

        case 'Extreme'

            clueRange = [24, 27];
            defaultAttempts = 3;

    end

    % Set the default generation limit
    if nargin < 2
        maxAttempts = defaultAttempts;
    end

    validateattributes(maxAttempts, {'numeric'}, ...
        {'scalar', 'real', 'finite', 'integer', 'nonnegative'});

    % Attempt fresh puzzle generation
    for attempt = 1:maxAttempts

        targetClues = randi(clueRange);

        [candidate, answer] = generatePuzzle(targetClues);

        % Reject cyclic solutions
        if isCyclicBoard(answer)
            continue;
        end

        % Evaluate the actual difficulty
        actualDifficulty = evaluateDifficulty(candidate);

        if strcmp(actualDifficulty, difficulty)

            puzzle = candidate;

            solution = answer;

            source = 'Generated';

            return;

        end

    end

    % Load the base campaign puzzle
    [basePuzzle, baseSolution, baseDifficulty] = ...
        loadPuzzle(level);

    % Verify campaign consistency
    if ~strcmp(baseDifficulty, difficulty)

        error('Sudoku:DifficultyMismatch', ...
            'The base puzzle has an unexpected difficulty.');

    end

    % Attempt randomized fallback generation
    for attempt = 1:5

        [candidate, answer] = ...
            randomizePuzzle(basePuzzle, baseSolution);

        if isCyclicBoard(answer)
            continue;
        end

        if isequal(candidate, basePuzzle)
            continue;
        end

        % Verify the resulting difficulty
        actualDifficulty = evaluateDifficulty(candidate);

        if strcmp(actualDifficulty, difficulty)

            puzzle = candidate;

            solution = answer;

            source = 'Randomized';

            return;

        end

    end

    % Use the original campaign puzzle as the final fallback
    puzzle = basePuzzle;

    solution = baseSolution;

    source = 'Campaign';

end