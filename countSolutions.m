function count = countSolutions(board, limit)
%COUNTSOLUTIONS Count Sudoku solutions up to a specified limit.
%
%   countSolutions(board) stops after finding two solutions.
%   countSolutions(board, limit) uses a custom search limit.

    % Set the default search limit
    if nargin < 2
        limit = 2;
    end

    % Validate the search limit
    validateattributes(limit, {'numeric'}, ...
        {'scalar', 'real', 'finite', 'integer', 'positive'});

    % Invalid boards have no valid completions
    if ~isValidBoard(board)
        count = 0;
        return;
    end

    % Count solutions using deterministic search
    [~, count] = searchSudoku(board, double(limit), false);

end