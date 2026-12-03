function [row, col, digit, unit] = findHiddenSingle(candidates)
%FINDHIDDENSINGLE Find a digit with only one possible position
%in a row, column or subgrid.
%
%   unit identifies the type of group containing the hidden single.
%
%   Returns zero indices and an empty unit if none exists.

    % Initialize the result
    row = 0;
    col = 0;
    digit = 0;
    unit = '';

    % Examine each digit
    for d = 1:9

        % Extract all possible positions for digit d
        positions = candidates(:, :, d);

        % Check each row
        for i = 1:9

            if nnz(positions(i, :)) == 1

                row = i;
                col = find(positions(i, :), 1);
                digit = d;
                unit = 'row';

                return;

            end

        end

        % Check each column
        for j = 1:9

            if nnz(positions(:, j)) == 1

                row = find(positions(:, j), 1);
                col = j;
                digit = d;
                unit = 'column';

                return;

            end

        end

        % Check each 3 x 3 subgrid
        for startRow = 1:3:9
            for startCol = 1:3:9

                box = positions( ...
                    startRow:startRow + 2, ...
                    startCol:startCol + 2);

                if nnz(box) == 1

                    [localRow, localCol] = find(box, 1);

                    row = startRow + localRow - 1;
                    col = startCol + localCol - 1;
                    digit = d;
                    unit = 'box';

                    return;

                end

            end
        end

    end

end