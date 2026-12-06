function candidates = updateCandidates(candidates, row, col, digit)
%UPDATECANDIDATES Update candidates after placing a digit.
%
%   Removes all candidates from the selected cell and eliminates
%   the placed digit from every peer in its row, column and box.
%
%   Existing logical eliminations are preserved.
%
%   Inputs:
%       candidates - 9-by-9-by-9 logical candidate matrix
%       row        - Selected row
%       col        - Selected column
%       digit      - Digit placed on the board
%
%   Output:
%       candidates - Updated candidate matrix

    % Remove all candidates from the filled cell
    candidates(row, col, :) = false;

    % Remove the digit from the selected row
    candidates(row, :, digit) = false;

    % Remove the digit from the selected column
    candidates(:, col, digit) = false;

    % Determine the boundaries of the selected box
    firstRow = 3 * floor((row - 1) / 3) + 1;
    firstCol = 3 * floor((col - 1) / 3) + 1;

    boxRows = firstRow:firstRow + 2;
    boxCols = firstCol:firstCol + 2;

    % Remove the digit from the selected box
    candidates(boxRows, boxCols, digit) = false;

end