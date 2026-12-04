function solution = generateSolution()
%GENERATESOLUTION Generate a randomized completed Sudoku board.
%
%   Uses randomized MRV selection and candidate ordering.

    % Start with an empty Sudoku board
    board = zeros(9, 9);

    % Find one randomized solution
    [solution, count] = searchSudoku(board, 1, true);

    % Ensure that generation succeeded
    if count ~= 1
        error('Sudoku:GenerationFailed', ...
            'Unable to generate a completed Sudoku board.');
    end

end