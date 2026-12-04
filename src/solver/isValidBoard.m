function valid = isValidBoard(board)
%ISVALIDBOARD Check whether a Sudoku board satisfies its constraints.
%
%   valid = isValidBoard(board)
%
%   Empty cells are represented by 0.
%   Both complete and incomplete boards are supported.

    valid = false;

    % Check the board type and dimensions
    if ~isnumeric(board) || ~isreal(board) || ...
            ~isequal(size(board), [9, 9])
        return;
    end

    % Check whether all entries are finite integers from 0 to 9
    if any(~isfinite(board(:))) || ...
            any(board(:) < 0) || ...
            any(board(:) > 9) || ...
            any(board(:) ~= floor(board(:)))
        return;
    end

    % Validate all rows and columns
    for i = 1:9

        if ~isValidGroup(board(i, :))
            return;
        end

        if ~isValidGroup(board(:, i))
            return;
        end

    end

    % Validate all 3 x 3 subgrids
    for row = 1:3:9
        for col = 1:3:9

            box = board(row:row + 2, col:col + 2);

            if ~isValidGroup(box)
                return;
            end

        end
    end

    % All Sudoku constraints are satisfied
    valid = true;

end


function valid = isValidGroup(group)
%ISVALIDGROUP Check whether a group contains duplicate nonzero digits.

    used = false(1, 9);

    for i = 1:numel(group)

        digit = group(i);

        % Ignore empty cells
        if digit == 0
            continue;
        end

        % Reject repeated digits
        if used(digit)
            valid = false;
            return;
        end

        used(digit) = true;

    end

    valid = true;

end