function state = removePeerNotes(state, row, col, digit)
%REMOVEPEERNOTES Remove obsolete pencil marks from related cells.
%
%   Removes the specified digit from all cells sharing the same
%   row, column or 3-by-3 subgrid.

    % Remove pencil marks from the same row
    state.notes(row, :, digit) = false;

    % Remove pencil marks from the same column
    state.notes(:, col, digit) = false;

    % Determine the top-left corner of the subgrid
    startRow = 3 * floor((row - 1) / 3) + 1;
    startCol = 3 * floor((col - 1) / 3) + 1;

    % Determine the subgrid boundaries
    rows = startRow:startRow + 2;
    cols = startCol:startCol + 2;

    % Remove pencil marks from the same subgrid
    state.notes(rows, cols, digit) = false;

end