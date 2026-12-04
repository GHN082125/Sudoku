function units = sudokuUnits()
%SUDOKUUNITS Return the linear cell indices of all 27 Sudoku units.
%
%   Columns 1-9 represent rows.
%   Columns 10-18 represent columns.
%   Columns 19-27 represent boxes.

    ids = reshape(1:81, 9, 9);

    units = zeros(9, 27);

    % Store all rows
    units(:, 1:9) = ids.';

    % Store all columns
    units(:, 10:18) = ids;

    % Store all subgrids
    boxNumber = 0;

    for row = 1:3:9
        for col = 1:3:9

            boxNumber = boxNumber + 1;

            box = ids(row:row+2, col:col+2);

            units(:, 18 + boxNumber) = box(:);

        end
    end

end