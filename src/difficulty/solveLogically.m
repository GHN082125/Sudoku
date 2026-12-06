function [board, solved, stats] = solveLogically(board)
%SOLVELOGICALLY Solve Sudoku using logical deductions.

    % Validate the initial board
    if ~isValidBoard(board)

        error('Sudoku:InvalidBoard', ...
            'The initial board is invalid.');

    end

    % Initialize statistics
    stats.nakedSingles = 0;
    stats.hiddenSingles = 0;
    stats.pointing = 0;
    stats.claiming = 0;
    stats.nakedPairs = 0;
    stats.hiddenPairs = 0;
    stats.xWings = 0;
    stats.eliminations = 0;
    stats.status = 'stalled';

    solved = false;

    % Construct the initial candidate matrix
    candidates = buildCandidateMatrix(board);

    while any(board(:) == 0)

        % Detect contradictions
        counts = sum(candidates, 3);

        if any(counts(board == 0) == 0)

            stats.status = 'contradiction';

            return;

        end

        % Attempt a Naked Single
        [row, col, digit] = findNakedSingle(candidates);

        if row ~= 0

            stats.nakedSingles = stats.nakedSingles + 1;

        else

            % Attempt a Hidden Single
            [row, col, digit] = findHiddenSingle(candidates);

            if row ~= 0
                stats.hiddenSingles = stats.hiddenSingles + 1;
            end

        end

        % Apply a successful placement
        if row ~= 0

            % Place the logically determined digit
            board(row, col) = digit;

            % Update candidates while preserving previous eliminations
            candidates = updateCandidates( ...
                candidates, row, col, digit);

            continue;

        end

        % Attempt Locked Candidates
        [candidates, technique, removed] = ...
            applyLockedCandidates(candidates);

        if removed > 0

            stats.(technique) = stats.(technique) + 1;

            stats.eliminations = ...
                stats.eliminations + removed;

            continue;

        end

        % Attempt a Naked Pair
        [candidates, removed] = ...
            applyNakedPair(candidates);

        if removed > 0

            stats.nakedPairs = stats.nakedPairs + 1;

            stats.eliminations = ...
                stats.eliminations + removed;

            continue;

        end

        % Attempt a Hidden Pair
        [candidates, removed] = applyHiddenPair(candidates);

        if removed > 0

            stats.hiddenPairs = stats.hiddenPairs + 1;

            stats.eliminations = ...
                stats.eliminations + removed;

            continue;

        end

        % Attempt an X-Wing
        [candidates, removed] = applyXWing(candidates);

        if removed > 0

            stats.xWings = stats.xWings + 1;

            stats.eliminations = ...
                stats.eliminations + removed;

            continue;

        end

        % No available logical deductions
        return;

    end

    % Verify the completed board
    solved = isValidBoard(board);

    if solved
        stats.status = 'solved';
    else
        stats.status = 'contradiction';
    end

end