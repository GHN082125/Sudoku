function board = decodeBoard(encoded)
%DECODEBOARD Convert an 81-character sequence into a Sudoku board.
%
%   Input:
%       encoded - Character vector or scalar string
%
%   Output:
%       board   - A valid 9 x 9 Sudoku board

    % Accept scalar MATLAB strings
    if isstring(encoded) && isscalar(encoded)
        encoded = char(encoded);
    end

    % Validate the input type and length
    if ~ischar(encoded) || ~isrow(encoded) || ...
            numel(encoded) ~= 81

        error('Sudoku:InvalidEncoding', ...
            'The encoded board must contain exactly 81 characters.');

    end

    % Ensure that every character is a decimal digit
    if any(encoded < '0' | encoded > '9')

        error('Sudoku:InvalidEncoding', ...
            'The encoded board must contain only decimal digits.');

    end

    % Convert characters into numerical values
    digits = encoded - '0';

    % Reconstruct the original board
    board = reshape(digits, 9, 9).';

    % Validate the reconstructed board
    if ~isValidBoard(board)

        error('Sudoku:InvalidBoard', ...
            'The decoded Sudoku board is invalid.');

    end

end