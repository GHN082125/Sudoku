function revealSolution(view, state, theme)
%REVEALSOLUTION Animate the correct Sudoku solution.
%
%   The original player board is preserved so that correct,
%   incorrect and previously empty cells remain distinguishable.

    % Load the configured animation duration
    config = getGameConfig();

    duration = config.revealDuration;

    % Identify cells requiring revelation
    revealMask = state.board ~= state.solution;

    % Determine the number of cells to reveal
    revealCount = nnz(revealMask);

    if revealCount == 0

        return;

    end

    % Remove selection highlighting
    for row = 1:9

        for col = 1:9

            view.cells(row, col).FaceColor = theme.surface;

        end

    end

    drawnow;

    % Allow the application to close during the animation
    if ~isgraphics(view.axes)

        return;

    end

    % Start animation timing
    startTime = tic;
    revealedCount = 0;

    % Reveal the solution from left to right, row by row
    for row = 1:9

        for col = 1:9

            % Skip cells that already contain the correct digit
            if ~revealMask(row, col)

                continue;

            end

            % Stop if the application has been closed
            if ~isgraphics(view.axes)

                return;

            end

            % Determine the cell appearance
            [digitColour, backgroundColour, fontWeight, fontAngle] = ...
                getRevealStyle(state, row, col, theme);

            % Update the cell background
            view.cells(row, col).FaceColor = backgroundColour;

            % Display the correct solution digit
            view.digits(row, col).String = ...
                num2str(state.solution(row, col));

            view.digits(row, col).Color = digitColour;

            view.digits(row, col).FontWeight = fontWeight;

            view.digits(row, col).FontAngle = fontAngle;

            % Refresh the graphical interface
            drawnow;

            % Maintain a consistent animation duration
            revealedCount = revealedCount + 1;

            targetTime = duration * revealedCount / revealCount;

            remainingTime = targetTime - toc(startTime);

            if remainingTime > 0

                pause(remainingTime);

            end

        end

    end

end