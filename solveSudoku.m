function [solution, solved] = solveSudoku(board)
%SOLVESUDOKU Find a valid solution to a Sudoku puzzle.
%
%   Inputs:
%       board    - Initial Sudoku board
%
%   Outputs:
%       solution - Completed board, or [] if no solution exists
%       solved   - True if a solution exists

    % Validate the initial board
    if ~isValidBoard(board)

        solution = [];
        solved = false;

        return;

    end

    % Find one solution using deterministic backtracking
    [solution, count] = searchSudoku(board, 1, false);

    solved = count == 1;

end