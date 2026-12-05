function isTooSmall = applyGameLayout(panel, controls)
%APPLYGAMELAYOUT Apply responsive gameplay component positions.
%
%   Returns true when the window cannot accommodate the board.

    % Obtain the current panel dimensions
    position = getpixelposition(panel);

    width = position(3);
    height = position(4);

    % Calculate the optimal layout
    layout = calculateGameLayout(width, height);

    isTooSmall = layout.isTooSmall;

    % Handle insufficient window space
    if isTooSmall

        setGameplayVisibility(controls, 'off');

        controls.sizeWarning.Position = [ ...
            5, ...
            max(1, floor(height / 2) - 40), ...
            max(1, width - 10), ...
            min(80, max(1, height))];

        controls.sizeWarning.Visible = 'on';

        return;

    end

    % Restore the normal interface
    controls.sizeWarning.Visible = 'off';

    setGameplayVisibility(controls, 'on');

    % Position header components
    controls.title.Position = layout.title;
    controls.menu.Position = layout.menu;

    controls.level.Position = layout.level;
    controls.difficulty.Position = layout.difficulty;
    controls.mistakes.Position = layout.mistakes;

    % Position gameplay components
    controls.boardPanel.Position = layout.board;
    controls.feedback.Position = layout.feedback;
    controls.action.Position = layout.action;

    % Scale typography
    scale = layout.scale;

    controls.title.FontSize = min(24, round(24 * scale));

    controls.level.FontSize = min(14, round(14 * scale));

    controls.difficulty.FontSize = min(13, round(13 * scale));

    controls.mistakes.FontSize = min(13, round(13 * scale));

    controls.feedback.FontSize = min(13, round(13 * scale));

    controls.menu.FontSize = min(12, round(12 * scale));

    controls.action.FontSize = min(13, round(13 * scale));

    % Position and resize the number pad
    for index = 1:9

        controls.numbers(index).Position = ...
            layout.numbers(index, :);

        controls.numbers(index).FontSize = ...
            layout.numberFontSize;

    end

    % Resize Sudoku digits
    resizeBoard(controls.view);

end


function setGameplayVisibility(controls, visibility)
%SETGAMEPLAYVISIBILITY Show or hide gameplay components.

    controls.title.Visible = visibility;
    controls.menu.Visible = visibility;

    controls.level.Visible = visibility;
    controls.difficulty.Visible = visibility;
    controls.mistakes.Visible = visibility;

    controls.boardPanel.Visible = visibility;

    controls.action.Visible = visibility;
    controls.feedback.Visible = visibility;

    set(controls.numbers, 'Visible', visibility);

end