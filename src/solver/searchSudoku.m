function [solution, count] = searchSudoku(board, limit, randomize)
%SEARCHSUDOKU Search for Sudoku solutions using MRV and backtracking.
%
%   Inputs:
%       board     - Valid Sudoku board
%       limit     - Maximum number of solutions to find
%       randomize - Enable randomized search
%
%   Outputs:
%       solution  - First solution found, or [] if none exists
%       count     - Number of solutions found, capped at limit
%
%   This function assumes that the initial board has been validated.

    % Initialize the search result
    solution = [];
    count = 0;

    % Select the most constrained empty cell
    [row, col, candidates] = findBestCell(board, randomize);

    % Base case: the board is complete
    if row == 0

        solution = board;
        count = 1;

        return;

    end

    % Prune branches containing contradictions
    if isempty(candidates)
        return;
    end

    % Randomize candidate ordering if requested
    if randomize
        candidates = candidates(randperm(numel(candidates)));
    end

    % Try each valid candidate
    for digit = candidates

        board(row, col) = digit;

        % Search the remaining board
        [currentSolution, currentCount] = searchSudoku( ...
            board, limit - count, randomize);

        % Store the first solution found
        if currentCount > 0 && isempty(solution)
            solution = currentSolution;
        end

        % Accumulate the number of solutions
        count = count + currentCount;

        % Stop once the required limit is reached
        if count >= limit
            return;
        end

        % Restore the selected cell
        board(row, col) = 0;

    end

end