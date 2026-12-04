function [candidates, removed] = applyXWing(candidates)
%APPLYXWING Apply one row-based or column-based X-Wing.

    removed = 0;

    % Examine every digit
    for digit = 1:9

        positions = candidates(:, :, digit);

        % Search for a row-based X-Wing
        [updated, removed] = scanRows(positions);

        if removed > 0

            candidates(:, :, digit) = updated;

            return;

        end

        % Search for a column-based X-Wing
        [updated, removed] = scanRows(positions.');

        if removed > 0

            candidates(:, :, digit) = updated.';

            return;

        end

    end

end


function [positions, removed] = scanRows(positions)
%SCANROWS Detect an X-Wing formed by two rows.

    removed = 0;

    % Select the first row
    for r1 = 1:8

        columns = positions(r1, :);

        % Exactly two candidate positions are required
        if nnz(columns) ~= 2
            continue;
        end

        % Select the second row
        for r2 = r1+1:9

            % Both rows must share identical candidate positions
            if ~isequal(columns, positions(r2, :))
                continue;
            end

            % Identify all rows outside the X-Wing
            otherRows = true(9, 1);

            otherRows([r1, r2]) = false;

            % Count removable candidates
            removed = nnz(positions(otherRows, columns));

            if removed > 0

                % Eliminate the candidates
                positions(otherRows, columns) = false;

                return;

            end

        end

    end

end