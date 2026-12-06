function [row, col, candidates] = findBestCell(board, randomize)
%FINDBESTCELL Select an empty cell using the MRV heuristic.
%
%   The selected cell has the smallest number of valid candidates.
%   Randomised selection breaks ties in a shuffled cell order.

    % Use deterministic selection by default
    if nargin < 2

        randomize = false;

    end

    % Initialise outputs
    row = 0;
    col = 0;
    candidates = [];

    % Locate empty cells
    emptyCells = find(board == 0);

    % Stop if the board is complete
    if isempty(emptyCells)

        return;

    end

    % Randomise the evaluation order when requested
    if randomize

        emptyCells = emptyCells(randperm(numel(emptyCells)));

    end

    % Calculate all candidate sets
    candidateMatrix = buildCandidateMatrix(board);

    % Count available digits for every cell
    candidateCounts = sum(candidateMatrix, 3);

    % Select the first cell with the minimum candidate count
    [~, position] = min(candidateCounts(emptyCells));

    selectedCell = emptyCells(position);

    % Recover the selected coordinates
    [row, col] = ind2sub([9 9], selectedCell);

    % Extract the available digits as a row vector
    available = reshape(candidateMatrix(row, col, :), 1, 9);

    candidates = find(available);

end