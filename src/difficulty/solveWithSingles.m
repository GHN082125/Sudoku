function [board, solved, stats] = solveWithSingles(board)
%SOLVEWITHSINGLES Solve a Sudoku puzzle using logical singles.
%
%   Techniques:
%       Naked Singles
%       Hidden Singles
%
%   Outputs:
%       board  - Resulting complete or partially solved board
%       solved - True if the puzzle was completed
%       stats  - Number of times each technique was used

    % Validate the initial board
    if ~isValidBoard(board)

        error('Sudoku:InvalidBoard', ...
            'The initial Sudoku board is invalid.');

    end

    % Initialize solving statistics
    stats.nakedSingles = 0;
    stats.hiddenSingles = 0;

    solved = false;

    % Continue until the board is complete
    while any(board(:) == 0)

        % Recalculate candidates
        candidates = buildCandidateMatrix(board);

        % Detect empty cells with no valid candidates
        candidateCounts = sum(candidates, 3);

        if any(candidateCounts(board == 0) == 0)
            return;
        end

        % Attempt to find a naked single
        [row, col, digit] = findNakedSingle(candidates);

        if row ~= 0

            board(row, col) = digit;

            stats.nakedSingles = stats.nakedSingles + 1;

            continue;

        end

        % Attempt to find a hidden single
        [row, col, digit] = findHiddenSingle(candidates);

        if row ~= 0

            board(row, col) = digit;

            stats.hiddenSingles = stats.hiddenSingles + 1;

            continue;

        end

        % Neither technique can make further progress
        return;

    end

    % Verify the completed board
    solved = isValidBoard(board);

end