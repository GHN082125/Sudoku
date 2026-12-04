function [candidates, removed] = applyNakedPair(candidates)
%APPLYNAKEDPAIR Apply one naked pair elimination.

    units = sudokuUnits();

    mask = reshape(candidates, 81, 9);

    removed = 0;

    % Examine every Sudoku unit
    for u = 1:27

        cells = units(:, u);

        local = mask(cells, :);

        % Examine every cell in the unit
        for k = 1:9

            digits = local(k, :);

            % A naked pair requires exactly two candidates
            if nnz(digits) ~= 2
                continue;
            end

            % Find cells with identical candidate sets
            matches = all(local == digits, 2);

            % Exactly two cells must contain this pair
            if nnz(matches) ~= 2
                continue;
            end

            % Find all remaining cells in the unit
            others = cells(~matches);

            % Count removable candidates
            removed = nnz(mask(others, digits));

            if removed > 0

                % Eliminate the pair from other cells
                mask(others, digits) = false;

                candidates = reshape(mask, 9, 9, 9);

                return;

            end

        end

    end

end