function candidates = getCandidates(board, row, col)
%GETCANDIDATES Return the valid digits for a Sudoku cell.
%
%   candidates = getCandidates(board, row, col)
%
%   Inputs:
%       board - 9 x 9 Sudoku board, with 0 representing an empty cell
%       row   - Row index of the selected cell
%       col   - Column index of the selected cell
%
%   Output:
%       candidates - Row vector containing valid digits

    % A filled cell does not require candidates
    if board(row, col) ~= 0
        candidates = [];
        return;
    end

    % Find the starting position of the corresponding subgrid
    startRow = 3 * floor((row - 1) / 3) + 1;
    startCol = 3 * floor((col - 1) / 3) + 1;

    % Extract the corresponding row, column and subgrid
    rowValues = board(row, :);
    colValues = board(:, col);
    boxValues = board(startRow:startRow + 2, ...
                      startCol:startCol + 2);

    % Mark all unavailable digits
    available = true(1, 9);

    usedValues = [rowValues, colValues.', boxValues(:).'];
    usedValues = usedValues(usedValues ~= 0);

    available(usedValues) = false;

    % Return all available digits
    candidates = find(available);

end