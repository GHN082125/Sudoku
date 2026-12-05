function layout = calculateGameLayout(width, height)
%CALCULATEGAMELAYOUT Calculate responsive gameplay component positions.
%
%   Inputs:
%       width  - Available panel width in pixels
%       height - Available panel height in pixels
%
%   Output:
%       layout - Structure containing component positions

    % Define layout constants
    margin = 16;
    gap = 8;

    minimumWidth = 360;
    minimumBoardSize = 252;

    headerHeight = 96;
    footerHeight = 52;

    % Calculate available gameplay space
    availableWidth = width - 2 * margin;

    availableHeight = ...
        height - headerHeight - footerHeight;

    % Calculate the landscape layout
    sideGap = 20;

    sideButtonSize = min(66, ...
        floor((availableHeight - 40 - 3 * gap) / 3));

    sideButtonSize = max(44, sideButtonSize);

    sideWidth = 3 * sideButtonSize + 2 * gap;

    sideHeight = 3 * sideButtonSize + 3 * gap + 40;

    landscapeBoardSize = floor(min( ...
        availableWidth - sideWidth - sideGap, ...
        availableHeight));

    % Reject landscape layout if the controls do not fit
    if sideHeight > availableHeight

        landscapeBoardSize = 0;

    end

    % Calculate the portrait layout
    bottomControlsHeight = 100;

    portraitBoardSize = floor(min( ...
        availableWidth, ...
        availableHeight - bottomControlsHeight));

    % Determine whether a usable layout is available
    layout.isTooSmall = ...
        width < minimumWidth || ...
        max(landscapeBoardSize, portraitBoardSize) ...
        < minimumBoardSize;

    if layout.isTooSmall

        layout.mode = 'compact';

        return;

    end

    % Calculate responsive typography
    scale = min(width / 600, height / 650);

    layout.scale = max(0.75, min(scale, 1.25));

    % Position the title and main menu button
    layout.title = [ ...
        margin, height - 54, width - 160, 42];

    layout.menu = [ ...
        width - margin - 120, height - 52, 120, 36];

    % Position campaign information
    layout.level = [ ...
        margin, height - 88, ...
        0.34 * availableWidth, 26];

    layout.difficulty = [ ...
        margin + 0.34 * availableWidth, ...
        height - 88, ...
        0.26 * availableWidth, 26];

    layout.mistakes = [ ...
        margin + 0.60 * availableWidth, ...
        height - 88, ...
        0.40 * availableWidth, 26];

    % Position the feedback bar
    layout.feedback = [ ...
        margin, 6, availableWidth, 42];

    % Allocate number button positions
    layout.numbers = zeros(9, 4);

    % Choose the layout with the larger board
    if landscapeBoardSize >= portraitBoardSize

        layout.mode = 'landscape';

        boardSize = landscapeBoardSize;

        totalWidth = boardSize + sideGap + sideWidth;

        boardX = floor((width - totalWidth) / 2);

        boardY = footerHeight + ...
            floor((availableHeight - boardSize) / 2);

        layout.board = [ ...
            boardX, boardY, boardSize, boardSize];

        % Centre controls vertically beside the board
        controlsX = boardX + boardSize + sideGap;

        controlsTop = footerHeight + ...
            floor((availableHeight + sideHeight) / 2);

        % Arrange number buttons in a 3-by-3 grid
        for digit = 1:9

            row = floor((digit - 1) / 3);
            col = mod(digit - 1, 3);

            x = controlsX + ...
                col * (sideButtonSize + gap);

            y = controlsTop - sideButtonSize - ...
                row * (sideButtonSize + gap);

            layout.numbers(digit, :) = [ ...
                x, y, sideButtonSize, sideButtonSize];

        end

        % Position the action button
        layout.action = [ ...
            controlsX, controlsTop - sideHeight, ...
            sideWidth, 40];

        layout.numberFontSize = ...
            round(sideButtonSize * 0.32);

    else

        layout.mode = 'portrait';

        boardSize = portraitBoardSize;

        boardX = floor((width - boardSize) / 2);

        boardY = footerHeight + bottomControlsHeight + ...
            floor((availableHeight - ...
            bottomControlsHeight - boardSize) / 2);

        layout.board = [ ...
            boardX, boardY, boardSize, boardSize];

        % Position controls below the board
        controlsWidth = min(540, availableWidth);

        controlsX = floor((width - controlsWidth) / 2);

        smallGap = 4;

        buttonWidth = ...
            (controlsWidth - 8 * smallGap) / 9;

        % Arrange all nine digits in one row
        for digit = 1:9

            x = controlsX + ...
                (digit - 1) * (buttonWidth + smallGap);

            layout.numbers(digit, :) = [ ...
                x, footerHeight + 46, buttonWidth, 40];

        end

        % Position the action button
        layout.action = [ ...
            controlsX, footerHeight, controlsWidth, 38];

        layout.numberFontSize = ...
            min(17, max(11, round(buttonWidth * 0.42)));

    end

end