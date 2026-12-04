function [row, col, candidates] = findBestCell(board, randomize)
%FINDBESTCELL Select an empty cell using the MRV heuristic.
%
%   Inputs:
%       board     - Current Sudoku board
%       randomize - Shuffle the order of empty cells if true
%
%   Outputs:
%       row        - Selected row index
%       col        - Selected column index
%       candidates - Valid digits for the selected cell
%
%   Returns row = 0 and col = 0 if the board is complete.

    % Use deterministic selection by default
    if nargin < 2
        randomize = false;
    end

    % Initialize the result
    row = 0;
    col = 0;
    candidates = [];

    minCandidates = Inf;

    % Find all empty cells
    emptyCells = find(board == 0);

    % Randomize the search order if requested
    if randomize
        emptyCells = emptyCells(randperm(numel(emptyCells)));
    end

    % Examine each empty cell
    for k = 1:numel(emptyCells)

        [i, j] = ind2sub(size(board), emptyCells(k));

        currentCandidates = getCandidates(board, i, j);

        numCandidates = numel(currentCandidates);

        % Update the most constrained cell
        if numCandidates < minCandidates

            minCandidates = numCandidates;

            row = i;
            col = j;
            candidates = currentCandidates;

        end

        % An empty candidate set indicates a contradiction
        if minCandidates == 0
            return;
        end

    end

end