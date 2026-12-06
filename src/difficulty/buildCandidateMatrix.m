function candidates = buildCandidateMatrix(board)
%BUILDCANDIDATEMATRIX Calculate candidates for all Sudoku cells.
%
%   candidates(row, col, digit) is true when the digit can
%   legally occupy the corresponding empty cell.
%
%   Row, column and subgrid occupancy are calculated once
%   and reused across all candidate evaluations.

    % Allocate occupancy matrices
    rowUsed = false(9, 9);
    colUsed = false(9, 9);
    boxUsed = false(9, 9);

    % Locate all filled cells
    [rows, cols, digits] = find(double(board));

    % Calculate subgrid indices
    boxes = 3 * floor((rows - 1) / 3) ...
        + floor((cols - 1) / 3) + 1;

    % Record existing digits in each row
    rowIndices = sub2ind([9 9], rows, digits);

    rowUsed(rowIndices) = true;

    % Record existing digits in each column
    colIndices = sub2ind([9 9], cols, digits);

    colUsed(colIndices) = true;

    % Record existing digits in each subgrid
    boxIndices = sub2ind([9 9], boxes, digits);

    boxUsed(boxIndices) = true;

    % Reuse the subgrid mapping between function calls
    persistent boxMap

    if isempty(boxMap)

        [rowGrid, colGrid] = ndgrid(1:9, 1:9);

        boxMap = 3 * floor((rowGrid - 1) / 3) ...
            + floor((colGrid - 1) / 3) + 1;

    end

    % Reshape occupancy matrices for implicit expansion
    rowBlocked = reshape(rowUsed, 9, 1, 9);

    colBlocked = reshape(colUsed, 1, 9, 9);

    boxBlocked = reshape(boxUsed(boxMap(:), :), 9, 9, 9);

    % Calculate candidates for every empty cell
    candidates = (board == 0) ...
        & ~rowBlocked ...
        & ~colBlocked ...
        & ~boxBlocked;

end