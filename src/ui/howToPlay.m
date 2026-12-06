function instructionsPanel = howToPlay(window, menuPanel, ...
    backgroundColour, primaryColour, textColour, buttonColour)

    % Load the shared application theme
    theme = getTheme();

    % Create the instructions panel
    instructionsPanel = uipanel( ...
        'Parent', window, ...
        'Units', 'normalized', ...
        'Position', [0, 0, 1, 1], ...
        'BackgroundColor', backgroundColour, ...
        'BorderType', 'none', ...
        'Visible', 'off');

    % Create a viewport for the instructions
    viewport = uipanel( ...
        'Parent', instructionsPanel, ...
        'Units', 'pixels', ...
        'BorderType', 'none', ...
        'BackgroundColor', backgroundColour);

    % Create the content panel
    contentPanel = uipanel( ...
        'Parent', viewport, ...
        'Units', 'pixels', ...
        'BorderType', 'none', ...
        'BackgroundColor', backgroundColour);

    % Load campaign settings
    config = getGameConfig();

    % Define the instruction sections
    headings = {
        'Objective'
        'Sudoku Rules'
        'Campaign'
        'Controls'
        'Mistakes'
        'Solution Reveal'
        'Completing the Game'
    };

    % Generate campaign descriptions dynamically
    difficultyCount = numel(config.difficulties);

    campaignText = cell(difficultyCount + 2, 1);

    campaignText{1} = sprintf( ...
        'The campaign consists of %d levels across %d difficulty categories.', ...
        config.totalLevels, difficultyCount);

    for i = 1:difficultyCount

        firstLevel = (i - 1) * config.levelsPerDifficulty + 1;

        lastLevel = i * config.levelsPerDifficulty;

        campaignText{i + 1} = sprintf( ...
            'Levels %d-%d: %s', ...
            firstLevel, lastLevel, config.difficulties{i});

    end

    campaignText{end} = ...
        'Complete each level to advance to the next.';

    % Define the instruction descriptions
    descriptions = {
        {
            'Complete the Sudoku grid by filling every empty cell with a digit from 1 to 9.'
        }

        {
            '1. Each row must contain every digit exactly once.'
            '2. Each column must contain every digit exactly once.'
            '3. Each 3 x 3 box must contain every digit exactly once.'
            '4. Original clues cannot be changed.'
        }

        campaignText

        {
            'Mouse: Select a cell or press a number button.'
            'Arrow keys or WASD: Move between cells.'
            'Numbers 1-9: Enter a digit.'
            'Backspace, Delete or 0: Erase a digit.'
            'Escape: Return to the main menu.'
        }

        {
            'Incorrect digits appear in red and count towards your mistake limit.'
            sprintf('Making %d mistakes ends the current attempt.', ...
                config.maxMistakes)
            'The correct solution is then revealed.'
            'Select Try Again to receive a different puzzle at the same level.'
            'The mistake counter resets at the beginning of each attempt.'
        }

        {
            'After your final mistake, the completed solution is revealed.'
            'Navy: Original clues.'
            'Blue: Correct digits entered by the player.'
            'Green: Solution digits for previously empty cells.'
            'Red: Corrected digits for previously incorrect entries.'
        }

        {
            sprintf('Complete all %d levels to finish the campaign.', ...
                config.totalLevels)
            'Progress is kept only during the current game.'
            'Returning to the main menu or closing the application ends your campaign.'
        }
    };

    % Determine the number of instruction sections
    sectionCount = numel(headings);

    % Create the title
    titleText = uicontrol( ...
        'Parent', contentPanel, ...
        'Style', 'text', ...
        'Units', 'pixels', ...
        'FontName', theme.fontName, ...
        'String', 'Instructions', ...
        'FontWeight', 'bold', ...
        'ForegroundColor', textColour, ...
        'BackgroundColor', backgroundColour);

    % Create the section headings and descriptions
    headingText = gobjects(1, sectionCount);
    descriptionText = gobjects(1, sectionCount);

    for i = 1:sectionCount

        headingText(i) = uicontrol( ...
            'Parent', contentPanel, ...
            'Style', 'text', ...
            'Units', 'pixels', ...
            'FontName', theme.fontName, ...
            'String', headings{i}, ...
            'FontWeight', 'bold', ...
            'HorizontalAlignment', 'left', ...
            'ForegroundColor', primaryColour, ...
            'BackgroundColor', backgroundColour);

        descriptionText(i) = uicontrol( ...
            'Parent', contentPanel, ...
            'Style', 'text', ...
            'Units', 'pixels', ...
            'FontName', theme.fontName, ...
            'HorizontalAlignment', 'left', ...
            'ForegroundColor', textColour, ...
            'BackgroundColor', backgroundColour);

    end

    % Create the scroll bar
    scrollBar = uicontrol( ...
        'Parent', instructionsPanel, ...
        'Style', 'slider', ...
        'Units', 'pixels', ...
        'Min', 0, ...
        'Max', 1, ...
        'Value', 1, ...
        'Visible', 'off', ...
        'Callback', @scrollContent);

    % Create the Back button
    backButton = uicontrol( ...
        'Parent', instructionsPanel, ...
        'Style', 'pushbutton', ...
        'Units', 'pixels', ...
        'FontName', theme.fontName, ...
        'String', 'Back', ...
        'FontWeight', 'bold', ...
        'BackgroundColor', primaryColour, ...
        'ForegroundColor', buttonColour, ...
        'Callback', @(~, ~) showScreen(instructionsPanel, menuPanel));

    % Update the layout when the panel is resized
    instructionsPanel.SizeChangedFcn = @updateLayout;

    updateLayout([], []);

    % Update the positions and font sizes
    function updateLayout(~, ~)

        panelPosition = getpixelposition(instructionsPanel);

        width = panelPosition(3);
        height = panelPosition(4);

        % Calculate the scaling factor
        scale = min(width / 600, height / 650);
        scale = max(0.75, min(scale, 1.5));

        % Calculate the font sizes
        titleFontSize = round(28 * scale);
        headingFontSize = round(17 * scale);
        bodyFontSize = round(13 * scale);
        buttonFontSize = round(16 * scale);

        % Calculate the layout dimensions
        margin = round(0.08 * width);
        gap = round(12 * scale);

        buttonWidth = round(0.60 * width);
        buttonHeight = round(50 * scale);

        viewportY = buttonHeight + 3 * gap;
        viewportHeight = max(1, height - viewportY - gap);
        contentWidth = max(1, width - 2 * margin - 20);

        viewport.Position = [margin, viewportY, ...
            contentWidth, viewportHeight];

        % Position the Back button
        backButton.Position = [ ...
            (width - buttonWidth) / 2, ...
            gap, ...
            buttonWidth, ...
            buttonHeight];

        backButton.FontSize = buttonFontSize;

        % Calculate the title height
        titleText.FontSize = titleFontSize;
        titleHeight = ceil(titleText.Extent(4)) + 6;

        headingHeight = zeros(1, sectionCount);
        descriptionHeight = zeros(1, sectionCount);

        % Calculate the required height of each section
        for j = 1:sectionCount

            headingText(j).FontSize = headingFontSize;
            headingHeight(j) = ceil(headingText(j).Extent(4)) + 4;

            descriptionText(j).FontSize = bodyFontSize;
            descriptionText(j).Position = [0, 0, contentWidth, 100];

            wrappedText = textwrap( ...
                descriptionText(j), descriptions{j});

            descriptionText(j).String = wrappedText;

            descriptionHeight(j) = ...
                ceil(descriptionText(j).Extent(4)) + 8;

        end

        % Calculate the total content height
        contentHeight = titleHeight + 2 * gap;

        for j = 1:sectionCount
            contentHeight = contentHeight ...
                + headingHeight(j) ...
                + descriptionHeight(j) ...
                + 2 * gap;
        end

        contentPanel.Position = [ ...
            0, ...
            viewportHeight - contentHeight, ...
            contentWidth, ...
            contentHeight];

        % Position the title
        y = contentHeight - titleHeight;

        titleText.Position = [0, y, contentWidth, titleHeight];

        y = y - 2 * gap;

        % Position the sections
        for j = 1:sectionCount

            y = y - headingHeight(j);

            headingText(j).Position = [ ...
                0, y, contentWidth, headingHeight(j)];

            y = y - descriptionHeight(j);

            descriptionText(j).Position = [ ...
                0, y, contentWidth, descriptionHeight(j)];

            y = y - 2 * gap;

        end

        % Display the scroll bar if necessary
        if contentHeight > viewportHeight

            scrollBar.Visible = 'on';

            scrollBar.Position = [ ...
                margin + contentWidth + 4, ...
                viewportY, ...
                16, ...
                viewportHeight];

            scrollBar.Value = 1;

            scrollBar.SliderStep = [ ...
                0.05, ...
                min(1, viewportHeight / contentHeight)];

        else

            scrollBar.Visible = 'off';

        end

    end

    % Scroll through the instructions
    function scrollContent(src, ~)

        viewportHeight = viewport.Position(4);
        contentHeight = contentPanel.Position(4);

        offset = max(0, contentHeight - viewportHeight);

        contentPanel.Position(2) = -src.Value * offset;

    end

end