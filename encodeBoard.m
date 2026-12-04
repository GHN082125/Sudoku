function encoded = encodeBoard(board)
%ENCODEBOARD Convert a Sudoku board into an 81-character sequence.
%
%   Input:
%       board   - A valid 9 x 9 Sudoku board
%
%   Output:
%       encoded - Character vector in row-major order

    % Validate the board
    if ~isValidBoard(board)

        error('Sudoku:InvalidBoard', ...
            'The Sudoku board is invalid.');

    end

    % Serialize the board in row-major order
    encoded = sprintf('%d', board.');

end