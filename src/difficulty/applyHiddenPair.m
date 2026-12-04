function [candidates, removed] = applyHiddenPair(candidates)
%APPLYHIDDENPAIR Apply one hidden pair elimination.

    units = sudokuUnits();

    mask = reshape(candidates, 81, 9);

    removed = 0;

    % Examine every Sudoku unit
    for u = 1:27

        cells = units(:, u);

        local = mask(cells, :);

        % Select the first digit
        for a = 1:8

            positions = local(:, a);

            % A hidden pair requires exactly two positions
            if nnz(positions) ~= 2
                continue;
            end

            % Select the second digit
            for b = a+1:9

                % Both digits must occupy the same two positions
                if ~isequal(positions, local(:, b))
                    continue;
                end

                pairCells = cells(positions);

                % Identify all digits outside the pair
                otherDigits = true(1, 9);

                otherDigits([a, b]) = false;

                % Count removable candidates
                removed = nnz(mask(pairCells, otherDigits));

                if removed > 0

                    % Eliminate unrelated candidates
                    mask(pairCells, otherDigits) = false;

                    candidates = reshape(mask, 9, 9, 9);

                    return;

                end

            end

        end

    end

end