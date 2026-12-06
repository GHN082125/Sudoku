function renderBoard(view, state, theme)
%RENDERBOARD Update the graphical Sudoku board.

    % Identify incorrect player entries
    incorrectCells = ...
        state.board ~= 0 & state.board ~= state.solution;

    for row = 1:9

        for col = 1:9

            % Display the revealed solution
            if state.isRevealed

                [digitColour, backgroundColour, fontWeight, fontAngle] = ...
                    getRevealStyle(state, row, col, theme);

                view.cells(row, col).FaceColor = backgroundColour;

                view.digits(row, col).String = ...
                    num2str(state.solution(row, col));

                view.digits(row, col).Color = digitColour;

                view.digits(row, col).FontWeight = fontWeight;

                view.digits(row, col).FontAngle = fontAngle;

                continue;

            end

            % Restore normal typography during gameplay
            view.digits(row, col).FontAngle = 'normal';

            % Determine the normal gameplay background
            backgroundColour = getCellColour( ...
                state, row, col, theme);

            view.cells(row, col).FaceColor = backgroundColour;

            digit = state.board(row, col);

            % Handle empty cells
            if digit == 0

                view.digits(row, col).String = '';
                continue;

            end

            % Display the current digit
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