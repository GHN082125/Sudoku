function panel = gameScreen(window, menuPanel, level)
%GAMESCREEN Create the interactive Sudoku gameplay screen.
%
%   Inputs:
%       window    - Main application window
%       menuPanel - Main menu panel
%       level     - Current campaign level
%
%   Output:
%       panel     - Gameplay panel

    % Load application settings
    theme = getTheme();
    config = getGameConfig();

    % Initialise the current level
    state = createGameState(level);

    % Track puzzle generation
    isGenerating = false;

    % Create the gameplay panel
    panel = uipanel( ...
        'Parent', window, ...
        'Units', 'normalized', ...
        'Position', [0 0 1 1], ...
        'BackgroundColor', theme.background, ...
        'BorderType', 'none');

    % Create the application title
    titleLabel = uicontrol( ...
        'Parent', panel, ...
        'Style', 'text', ...
        'Units', 'pixels', ...
        'String', 'Sudoku', ...
        'FontName', theme.fontName, ...
        'FontSize', 26, ...
        'FontWeight', 'bold', ...
        'HorizontalAlignment', 'left', ...
        'BackgroundColor', theme.background, ...
        'ForegroundColor', theme.text);

    % Create the level label
    levelLabel = uicontrol( ...
        'Parent', panel, ...
        'Style', 'text', ...
        'Units', 'pixels', ...
        'String', sprintf('Level %d / %d', ...
            state.level, config.totalLevels), ...
        'FontName', theme.fontName, ...
        'FontSize', 15, ...
        'FontWeight', 'bold', ...
        'HorizontalAlignment', 'left', ...
        'BackgroundColor', theme.background, ...
        'ForegroundColor', theme.text);

    % Create the difficulty label
    difficultyLabel = uicontrol( ...
        'Parent', panel, ...
        'Style', 'text', ...
        'Units', 'pixels', ...
        'String', state.difficulty, ...
        'FontName', theme.fontName, ...
        'FontSize', 14, ...
        'HorizontalAlignment', 'left', ...
        'BackgroundColor', theme.background, ...
        'ForegroundColor', theme.primary);

    % Create the mistake counter
    mistakeLabel = uicontrol( ...
        'Parent', panel, ...
        'Style', 'text', ...
        'Units', 'pixels', ...
        'FontName', theme.fontName, ...
        'FontSize', 14, ...
        'FontWeight', 'bold', ...
        'HorizontalAlignment', 'right', ...
        'BackgroundColor', theme.background, ...
        'ForegroundColor', theme.text);

    % Create the main menu button
    menuButton = uicontrol( ...
        'Parent', panel, ...
        'Style', 'pushbutton', ...
        'Units', 'pixels', ...
        'String', 'Main Menu', ...
        'FontName', theme.fontName, ...
        'FontSize', 12, ...
        'BackgroundColor', theme.surface, ...
        'ForegroundColor', theme.text, ...
        'Callback', @returnToMenu);

    % Create the board container
    boardPanel = uipanel( ...
        'Parent', panel, ...
        'Units', 'pixels', ...
        'BackgroundColor', theme.background, ...
        'BorderType', 'none');

    % Create the graphical Sudoku board
    view = createBoardView(boardPanel, theme);

    view.axes.Position = [0.01 0.01 0.98 0.98];

    % Register cell selection callbacks
    for cellRow = 1:9

        for cellCol = 1:9

            view.cells(cellRow, cellCol).ButtonDownFcn = ...
                @(~, ~) selectCell(cellRow, cellCol);

        end

    end

    % Create the number buttons
    numberButtons = gobjects(1, 9);

    for buttonDigit = 1:9

        numberButtons(buttonDigit) = uicontrol( ...
            'Parent', panel, ...
            'Style', 'pushbutton', ...
            'Units', 'pixels', ...
            'String', num2str(buttonDigit), ...
            'FontName', theme.fontName, ...
            'FontSize', 20, ...
            'FontWeight', 'bold', ...
            'BackgroundColor', theme.surface, ...
            'ForegroundColor', theme.primary, ...
            'Callback', @(~, ~) inputDigit(buttonDigit));

    end

    % Create the erase button
    eraseButton = uicontrol( ...
        'Parent', panel, ...
        'Style', 'pushbutton', ...
        'Units', 'pixels', ...
        'String', 'Erase', ...
        'FontName', theme.fontName, ...
        'FontSize', 13, ...
        'BackgroundColor', theme.surface, ...
        'ForegroundColor', theme.text, ...
        'Callback', @(~, ~) inputDigit(0));

    % Create the feedback bar
    feedbackLabel = uicontrol( ...
        'Parent', panel, ...
        'Style', 'text', ...
        'Units', 'pixels', ...
        'String', 'Select an empty cell and enter a digit.', ...
        'FontName', theme.fontName, ...
        'FontSize', 13, ...
        'HorizontalAlignment', 'center', ...
        'BackgroundColor', theme.background, ...
        'ForegroundColor', theme.secondaryText);

    % Register the resize callback
    panel.SizeChangedFcn = @updateLayout;

    % Preserve the previous window callbacks
    previousKeyCallback = window.WindowKeyPressFcn;
    previousCloseCallback = window.CloseRequestFcn;

    % Register gameplay callbacks
    window.WindowKeyPressFcn = @handleKeyPress;
    window.CloseRequestFcn = @handleWindowClose;

    % Restore previous callbacks when leaving gameplay
    panel.DeleteFcn = @restoreCallbacks;

    % Initialise the interface
    updateLayout([], []);
    refreshScreen();
    updateFeedback();

    % Handle keyboard input
    function handleKeyPress(~, event)

        % Ignore shortcuts involving modifier keys
        if any(ismember(event.Modifier, ...
                {'control', 'alt', 'command'}))

            return;

        end

        % Ignore input when the gameplay panel is inactive
        if ~isgraphics(panel) || strcmp(panel.Visible, 'off')

            return;

        end

        % Prevent interruption during revelation or generation
        if state.isRevealing || isGenerating

            return;

        end

        % Allow the player to return to the main menu
        if strcmp(event.Key, 'escape')

            returnToMenu([], []);
            return;

        end

        % Prevent gameplay input after victory or defeat
        if state.isCompleted || state.isGameOver || ...
                state.isRevealed

            return;

        end

        % Process keyboard controls
        switch event.Key

            case {'uparrow', 'w'}

                state = moveSelection(state, -1, 0);

            case {'downarrow', 's'}

                state = moveSelection(state, 1, 0);

            case {'leftarrow', 'a'}

                state = moveSelection(state, 0, -1);

            case {'rightarrow', 'd'}

                state = moveSelection(state, 0, 1);

            case {'backspace', 'delete'}

                inputDigit(0);
                return;

            otherwise

                % Process digits from the keyboard or number pad
                character = event.Character;

                if isscalar(character) && ...
                        character >= '0' && character <= '9'

                    digit = str2double(character);

                    inputDigit(digit);

                end

                return;

        end

        % Refresh the board after navigation
        renderBoard(view, state, theme);

        updateFeedback();

    end


    % Restore window callbacks when leaving gameplay
    function restoreCallbacks(~, ~)

        if isgraphics(window) && ...
                strcmp(window.BeingDeleted, 'off')

            window.WindowKeyPressFcn = previousKeyCallback;
            window.CloseRequestFcn = previousCloseCallback;

        end

    end


    % Confirm whether the player wishes to abandon the campaign
    function confirmed = confirmLeave(dialogueTitle, action)

        % Completed campaigns require no confirmation
        if isCampaignCompleted(state)

            confirmed = true;
            return;

        end

        % Prepare the confirmation message
        message = sprintf([ ...
            'You are currently on Level %d of %d.\n\n' ...
            'Leaving will discard your campaign progress.\n' ...
            'You will start from Level 1 next time.\n\n' ...
            'Are you sure you want to continue?'], ...
            state.level, config.totalLevels);

        % Display the confirmation dialogue
        choice = questdlg( ...
            message, ...
            dialogueTitle, ...
            action, 'Cancel', 'Cancel');

        % Continue only after explicit confirmation
        confirmed = strcmp(choice, action);

    end


    % Handle requests to close the application
    function handleWindowClose(~, ~)

        if ~isgraphics(window)

            return;

        end

        % Confirm before discarding campaign progress
        if ~confirmLeave('Exit Sudoku', 'Exit')

            return;

        end

        % Close the application
        if isgraphics(window)

            delete(window);

        end

    end


    % Update general board feedback
    function updateFeedback()

        [incorrectCells, message] = checkBoard(state);

        feedbackLabel.String = message;

        if state.isRevealing || state.isRevealed

            feedbackLabel.ForegroundColor = theme.primary;

        elseif state.isGameOver

            feedbackLabel.ForegroundColor = theme.error;

        elseif state.isCompleted

            feedbackLabel.ForegroundColor = theme.success;

        elseif any(incorrectCells(:))

            feedbackLabel.ForegroundColor = theme.error;

        else

            feedbackLabel.ForegroundColor = theme.secondaryText;

        end

    end

    % Handle cell selection
    function selectCell(row, col)

        if state.isGameOver || state.isCompleted || ...
                state.isRevealing || state.isRevealed

            return;

        end

        state.selectedRow = row;
        state.selectedCol = col;

        renderBoard(view, state, theme);

        updateFeedback();

    end


    % Handle player input
    function inputDigit(digit)

        % Prevent interaction while the board is locked
        if isGenerating || state.isGameOver || ...
                state.isCompleted || state.isRevealing || ...
                state.isRevealed

            return;

        end

        row = state.selectedRow;
        col = state.selectedCol;

        [state, message] = enterDigit( ...
            state, row, col, digit);

        feedbackLabel.String = message;

        % Determine the feedback colour
        if state.isGameOver

            feedbackLabel.ForegroundColor = theme.error;

        elseif state.isCompleted

            feedbackLabel.ForegroundColor = theme.success;

        elseif state.fixedCells(row, col)

            feedbackLabel.ForegroundColor = theme.warning;

        elseif digit == 0

            feedbackLabel.ForegroundColor = theme.secondaryText;

        elseif digit ~= state.solution(row, col)

            feedbackLabel.ForegroundColor = theme.error;

        else

            feedbackLabel.ForegroundColor = theme.success;

        end

        % Refresh the graphical interface
        refreshScreen();

        % Handle the outcome of the current level
        if state.isGameOver

            handleGameOver();

        elseif state.isCompleted

            handleLevelCompletion();

        end

    end


    % Handle successful level completion
    function handleLevelCompletion()

        % Verify successful completion
        if ~state.isCompleted || state.isGameOver

            return;

        end

        % Refresh the completed board
        refreshScreen();
        updateFeedback();

        drawnow;

        if ~isgraphics(panel)

            return;

        end

        % Display the final campaign completion screen
        if isCampaignCompleted(state)

            % Remove the gameplay interface and its callbacks
            delete(panel);

            % Display the congratulations screen
            completionScreen(window, menuPanel);

            return;

        end

        % Prepare the ordinary level completion message
        message = sprintf([ ...
            'Level %d completed!\n\n' ...
            'Difficulty: %s\n' ...
            'Mistakes: %d / %d\n\n' ...
            'Select Next Level to continue.'], ...
            state.level, ...
            state.difficulty, ...
            state.mistakes, ...
            state.maxMistakes);

        % Display the level completion dialogue
        dialogue = msgbox( ...
            message, ...
            'Level Completed', ...
            'help', ...
            'modal');

        uiwait(dialogue);

    end


    % Handle defeat and reveal the solution
    function handleGameOver()

        % Prevent repeated revelation
        if state.isRevealing || state.isRevealed

            return;

        end

        % Lock gameplay during the revelation
        state.isRevealing = true;

        refreshScreen();

        drawnow;

        if ~isgraphics(panel)

            return;

        end

        % Prepare the game-over message
        message = sprintf([ ...
            'You have reached the limit of %d mistakes.\n\n' ...
            'Level %d - %s\n\n' ...
            'The correct solution will now be revealed.'], ...
            state.maxMistakes, state.level, state.difficulty);

        % Display the game-over dialogue
        dialogue = msgbox( ...
            message, ...
            'Game Over', ...
            'warn', ...
            'modal');

        uiwait(dialogue);

        % Stop if the application has closed
        if ~isgraphics(panel)

            return;

        end

        % Display revelation feedback
        updateFeedback();

        % Animate the correct solution
        try

            revealSolution(view, state, theme);

        catch exception

            warning('Sudoku:RevealFailed', ...
                'Animation failed: %s', exception.message);

        end

        % Stop if the application has closed
        if ~isgraphics(panel)

            return;

        end

        % Finalise the revealed board
        state.isRevealing = false;
        state.isRevealed = true;

        refreshScreen();
        updateFeedback();

    end


    % Refresh gameplay information
    function refreshScreen()

        % Update the graphical board
        renderBoard(view, state, theme);

        % Update campaign information
        levelLabel.String = sprintf( ...
            'Level %d / %d', state.level, config.totalLevels);

        difficultyLabel.String = state.difficulty;

        % Update the mistake counter
        mistakeLabel.String = sprintf( ...
            'Mistakes: %d / %d', ...
            state.mistakes, state.maxMistakes);

        % Update mistake counter colour
        if state.mistakes == 0

            mistakeLabel.ForegroundColor = theme.text;

        elseif state.mistakes == 1

            mistakeLabel.ForegroundColor = theme.warning;

        else

            mistakeLabel.ForegroundColor = theme.error;

        end

        % Determine whether the board accepts input
        isLocked = isGenerating || ...
            state.isGameOver || ...
            state.isCompleted || ...
            state.isRevealing || ...
            state.isRevealed;

        % Update the number pad
        if isLocked

            set(numberButtons, 'Enable', 'off');

        else

            set(numberButtons, 'Enable', 'on');

        end

        % Update main menu availability
        if isGenerating || state.isRevealing

            menuButton.Enable = 'off';

        else

            menuButton.Enable = 'on';

        end

        % Configure the primary action button
        eraseButton.FontWeight = 'bold';
        eraseButton.BackgroundColor = theme.primary;
        eraseButton.ForegroundColor = theme.primaryText;

        if isGenerating

            eraseButton.String = 'Generating...';
            eraseButton.Enable = 'off';

        elseif state.isRevealing

            eraseButton.String = 'Revealing...';
            eraseButton.Enable = 'off';

        elseif state.isRevealed

            eraseButton.String = 'Try Again';
            eraseButton.Enable = 'on';
            eraseButton.Callback = @retryCurrentLevel;

        elseif isCampaignCompleted(state)

            eraseButton.String = 'Completed';
            eraseButton.Enable = 'off';

        elseif state.isCompleted

            eraseButton.String = 'Next Level';
            eraseButton.Enable = 'on';
            eraseButton.Callback = @playNextLevel;

        else

            eraseButton.String = 'Erase';
            eraseButton.FontWeight = 'normal';

            eraseButton.BackgroundColor = theme.surface;
            eraseButton.ForegroundColor = theme.text;

            eraseButton.Callback = @(~, ~) inputDigit(0);

            if isLocked

                eraseButton.Enable = 'off';

            else

                eraseButton.Enable = 'on';

            end

        end

    end


    % Retry the current level with a different puzzle
    function retryCurrentLevel(~, ~)

        if isGenerating || ...
                ~state.isGameOver || ...
                ~state.isRevealed || ...
                state.isRevealing

            return;

        end

        loadLevel(@retryLevel);

    end


    % Advance to the next campaign level
    function playNextLevel(~, ~)

        if isGenerating || ...
                ~state.isCompleted || ...
                state.isGameOver || ...
                state.isRevealing || ...
                state.isRevealed || ...
                isCampaignCompleted(state)

            return;

        end

        loadLevel(@advanceLevel);

    end


    % Load a new gameplay state
    function loadLevel(transitionFunction)

        % Prevent simultaneous level transitions
        if isGenerating

            return;

        end

        isGenerating = true;

        window.Pointer = 'watch';

        feedbackLabel.String = 'Generating a new puzzle...';
        feedbackLabel.ForegroundColor = theme.primary;

        refreshScreen();

        drawnow;

        if ~isgraphics(panel)

            return;

        end

        try

            % Generate the replacement game state
            newState = transitionFunction(state);

            % Apply the new state after successful generation
            state = newState;

        catch exception

            if isgraphics(panel)

                isGenerating = false;

                window.Pointer = 'arrow';

                refreshScreen();
                updateFeedback();

                errordlg(exception.message, ...
                    'Unable to Generate Puzzle');

            end

            return;

        end

        if ~isgraphics(panel)

            return;

        end

        % Restore the gameplay interface
        isGenerating = false;

        window.Pointer = 'arrow';

        refreshScreen();
        updateFeedback();

    end


    % Return to the main menu
    function returnToMenu(~, ~)

        % Prevent navigation during revelation or generation
        if state.isRevealing || isGenerating

            return;

        end

        % Confirm before abandoning campaign progress
        if ~confirmLeave('Return to Main Menu', 'Leave')

            return;

        end

        % Restore the main menu
        if ~isempty(menuPanel) && isgraphics(menuPanel)

            delete(panel);

            menuPanel.Visible = 'on';

        else

            % Close a standalone preview without prompting again
            delete(window);

        end

    end


    % Update the responsive interface layout
    function updateLayout(~, ~)

        position = getpixelposition(panel);

        width = position(3);
        height = position(4);

        margin = 24;
        gap = 12;

        % Position the header
        titleLabel.Position = [ ...
            margin, height - 65, ...
            max(1, width - 180), 50];

        menuButton.Position = [ ...
            width - margin - 120, ...
            height - 60, 120, 38];

        levelLabel.Position = [ ...
            margin, height - 105, 130, 30];

        difficultyLabel.Position = [ ...
            margin + 135, height - 105, 100, 30];

        mistakeLabel.Position = [ ...
            width - margin - 180, ...
            height - 105, 180, 30];

        % Position the feedback bar
        feedbackLabel.Position = [ ...
            margin, 12, ...
            max(1, width - 2 * margin), 34];

        % Choose the appropriate layout
        if width >= 850

            % Landscape layout
            controlsWidth = 216;

            availableWidth = ...
                width - 2 * margin - controlsWidth - 32;

            availableHeight = height - 175;

            boardSize = max(1, ...
                floor(min(availableWidth, availableHeight)));

            totalWidth = boardSize + 32 + controlsWidth;

            boardX = floor((width - totalWidth) / 2);

            boardY = 52 + ...
                floor((availableHeight - boardSize) / 2);

            boardPanel.Position = [ ...
                boardX, boardY, boardSize, boardSize];

            % Position the number pad
            controlsX = boardX + boardSize + 32;

            buttonSize = (controlsWidth - 2 * gap) / 3;

            controlsHeight = ...
                3 * buttonSize + 3 * gap + 45;

            controlsTop = boardY + ...
                boardSize / 2 + controlsHeight / 2;

            for digit = 1:9

                buttonRow = floor((digit - 1) / 3);
                buttonCol = mod(digit - 1, 3);

                x = controlsX + ...
                    buttonCol * (buttonSize + gap);

                y = controlsTop - buttonSize - ...
                    buttonRow * (buttonSize + gap);

                numberButtons(digit).Position = [ ...
                    x, y, buttonSize, buttonSize];

                numberButtons(digit).FontSize = 20;

            end

            eraseButton.Position = [ ...
                controlsX, controlsTop - controlsHeight, ...
                controlsWidth, 45];

        else

            % Portrait layout
            availableWidth = width - 2 * margin;

            availableHeight = height - 295;

            boardSize = max(1, ...
                floor(min(availableWidth, availableHeight)));

            boardX = floor((width - boardSize) / 2);

            boardY = 175 + ...
                floor((availableHeight - boardSize) / 2);

            boardPanel.Position = [ ...
                boardX, boardY, boardSize, boardSize];

            % Position controls below the board
            controlsWidth = min(540, availableWidth);

            controlsX = floor((width - controlsWidth) / 2);

            smallGap = 6;

            buttonWidth = max(1, ...
                (controlsWidth - 8 * smallGap) / 9);

            for digit = 1:9

                x = controlsX + ...
                    (digit - 1) * (buttonWidth + smallGap);

                numberButtons(digit).Position = [ ...
                    x, 110, buttonWidth, 48];

                numberButtons(digit).FontSize = 16;

            end

            eraseButton.Position = [ ...
                controlsX, 56, max(1, controlsWidth), 42];

        end

        % Scale board digits
        resizeBoard(view);

    end

end