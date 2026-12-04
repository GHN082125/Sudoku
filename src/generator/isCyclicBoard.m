function cyclic = isCyclicBoard(board)
%ISCYCLICBOARD Detect boards formed entirely from cyclic shifts
%of their first row or first column.

    cyclic = hasCyclicRows(board) || hasCyclicRows(board.');

end


function cyclic = hasCyclicRows(board)
%HASCYCLICROWS Determine whether every row is a cyclic shift
%of the first row.

    reference = board(1, :);

    cyclic = true;

    for row = 2:9

        matchFound = false;

        for shift = 0:8

            shifted = circshift(reference, [0, shift]);

            if isequal(board(row, :), shifted)

                matchFound = true;

                break;

            end

        end

        if ~matchFound

            cyclic = false;

            return;

        end

    end

end