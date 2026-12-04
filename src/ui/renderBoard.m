function renderBoard(view, state, theme)
%RENDERBOARD Update the graphical Sudoku board.
%
%   Updates cell backgrounds, digit colours and digit styles.

    % Identify incorrect player entries
    [incorrectCells, ~] = checkBoard(state);

    for row = 1:9

        for col = 1:9

            % Determine the cell background
            backgroundColour = getCellColour( ...
                state, row, col, theme);

            view.cells(row, col).FaceColor = backgroundColour;

            digit = state.board(row, col);

            % Handle empty cells
            if digit == 0

                view.digits(row, col).String = '';
                continue;

            end

            % Display the digit
            view.digits(row, col).String = num2str(digit);

            % Determine digit appearance
            if state.fixedCells(row, col)

                digitColour = theme.fixedDigit;
                fontWeight = 'bold';

            elseif incorrectCells(row, col)

                digitColour = theme.incorrectDigit;
                fontWeight = 'normal';

            else

                digitColour = theme.playerDigit;
                fontWeight = 'normal';

            end

            % Apply digit appearance
            view.digits(row, col).Color = digitColour;
            view.digits(row, col).FontWeight = fontWeight;

        end

    end

end