function candidates = buildCandidateMatrix(board)
%BUILDCANDIDATEMATRIX Construct the candidate matrix of a Sudoku board.
%
%   candidates(i, j, d) is true if digit d is a valid candidate
%   for the empty cell at row i and column j.

    % Initialize the candidate matrix
    candidates = false(9, 9, 9);

    % Examine every cell in the board
    for row = 1:9
        for col = 1:9

            % Skip filled cells
            if board(row, col) ~= 0
                continue;
            end

            % Determine the valid digits
            digits = getCandidates(board, row, col);

            % Mark all valid candidates
            for digit = digits
                candidates(row, col, digit) = true;
            end

        end
    end

end