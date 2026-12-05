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

    % Create a warning for insufficient window space
    sizeWarning = uicontrol( ...
        'Parent', panel, ...
        'Style', 'text', ...
        'Units', 'pixels', ...
        'String', 'Please enlarge the window to continue playing.', ...
        'FontName', theme.fontName, ...
        'FontSize', 12, ...
        'FontWeight', 'bold', ...
        'HorizontalAlignment', 'center', ...
        'ForegroundColor', theme.secondaryText, ...
        'BackgroundColor', theme.background, ...
        'Visible', 'off');

    % Track whether gameplay fits inside the window
    isWindowTooSmall = false;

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

        % Prevent gameplay input when the board is unavailable
        if isWindowTooSmall || ...
                state.isCompleted || ...
                state.isGameOver || ...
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

        % Prevent interaction while the board is unavailable
        if isWindowTooSmall || isGenerating || ...
                state.isGameOver || state.isCompleted || ...
                state.isRevealing || state.isRevealed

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


        % Update the responsive gameplay layout
    function updateLayout(~, ~)

        % Obtain the current panel dimensions
        position = getpixelposition(panel);

        width = position(3);
        height = position(4);

        % Calculate the optimal layout
        layout = calculateGameLayout(width, height);

        isWindowTooSmall = layout.isTooSmall;

        % Handle insufficient window space
        if isWindowTooSmall

            setGameplayVisibility('off');

            sizeWarning.Position = [ ...
                5, ...
                max(1, floor(height / 2) - 40), ...
                max(1, width - 10), ...
                min(80, max(1, height))];

            sizeWarning.Visible = 'on';

            return;

        end

        % Restore the normal gameplay interface
        sizeWarning.Visible = 'off';

        setGameplayVisibility('on');

        % Position header components
        titleLabel.Position = layout.title;
        menuButton.Position = layout.menu;

        levelLabel.Position = layout.level;
        difficultyLabel.Position = layout.difficulty;
        mistakeLabel.Position = layout.mistakes;

        % Position the board and feedback bar
        boardPanel.Position = layout.board;

        feedbackLabel.Position = layout.feedback;

        % Position the action button
        eraseButton.Position = layout.action;

        % Scale interface typography
        scale = layout.scale;

        titleLabel.FontSize = min(24, round(24 * scale));

        levelLabel.FontSize = min(14, round(14 * scale));

        difficultyLabel.FontSize = min(13, round(13 * scale));

        mistakeLabel.FontSize = min(13, round(13 * scale));

        feedbackLabel.FontSize = min(13, round(13 * scale));

        menuButton.FontSize = min(12, round(12 * scale));

        eraseButton.FontSize = min(13, round(13 * scale));

        % Position and resize the number buttons
        for index = 1:9

            numberButtons(index).Position = ...
                layout.numbers(index, :);

            numberButtons(index).FontSize = ...
                layout.numberFontSize;

        end

        % Scale Sudoku digits
        resizeBoard(view);

    end


    % Show or hide all gameplay components
    function setGameplayVisibility(visibility)

        titleLabel.Visible = visibility;
        menuButton.Visible = visibility;

        levelLabel.Visible = visibility;
        difficultyLabel.Visible = visibility;
        mistakeLabel.Visible = visibility;

        boardPanel.Visible = visibility;

        eraseButton.Visible = visibility;
        feedbackLabel.Visible = visibility;

        set(numberButtons, 'Visible', visibility);

    end

end