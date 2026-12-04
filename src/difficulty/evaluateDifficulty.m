function [difficulty, stats] = evaluateDifficulty(board)
%EVALUATEDIFFICULTY Classify a uniquely solvable Sudoku puzzle.
%
%   Easy    - Naked Singles
%   Medium  - Hidden Singles
%   Hard    - Locked Candidates or Pairs
%   Extreme - X-Wing
%   Unrated - Unsupported solving techniques may be required

    % Validate the puzzle
    if ~isValidBoard(board) || ~any(board(:) == 0)

        error('Sudoku:InvalidPuzzle', ...
            'Provide a valid, incomplete Sudoku board.');

    end

    % Verify uniqueness
    if countSolutions(board, 2) ~= 1

        error('Sudoku:NotUnique', ...
            'The puzzle must have exactly one solution.');

    end

    % Attempt to solve the puzzle logically
    [~, solved, stats] = solveLogically(board);

    % Determine the difficulty
    if ~solved

        difficulty = 'Unrated';

    elseif stats.xWings > 0

        difficulty = 'Extreme';

    elseif stats.eliminations > 0

        difficulty = 'Hard';

    elseif stats.hiddenSingles > 0

        difficulty = 'Medium';

    else

        difficulty = 'Easy';

    end

end