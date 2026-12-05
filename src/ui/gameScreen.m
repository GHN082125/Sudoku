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

    % Create graphical gameplay components
    controls = createGameControls(panel, theme);

    % Register the Main Menu callback
    controls.menu.Callback = @returnToMenu;

    % Register cell selection callbacks
    for cellRow = 1:9

        for cellCol = 1:9

            controls.view.cells(cellRow, cellCol).ButtonDownFcn = ...
                @(~, ~) selectCell(cellRow, cellCol);

        end

    end

    % Register number pad callbacks
    for buttonDigit = 1:9

        controls.numbers(buttonDigit).Callback = ...
            @(~, ~) inputDigit(buttonDigit);

    end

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
        renderBoard(controls.view, state, theme);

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

        controls.feedback.String = message;

        if state.isRevealing || state.isRevealed

            controls.feedback.ForegroundColor = theme.primary;

        elseif state.isGameOver

            controls.feedback.ForegroundColor = theme.error;

        elseif state.isCompleted

            controls.feedback.ForegroundColor = theme.success;

        elseif any(incorrectCells(:))

            controls.feedback.ForegroundColor = theme.error;

        else

            controls.feedback.ForegroundColor = theme.secondaryText;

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

        renderBoard(controls.view, state, theme);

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

        controls.feedback.String = message;

        % Determine the feedback colour
        if state.isGameOver

            controls.feedback.ForegroundColor = theme.error;

        elseif state.isCompleted

            controls.feedback.ForegroundColor = theme.success;

        elseif state.fixedCells(row, col)

            controls.feedback.ForegroundColor = theme.warning;

        elseif digit == 0

            controls.feedback.ForegroundColor = theme.secondaryText;

        elseif digit ~= state.solution(row, col)

            controls.feedback.ForegroundColor = theme.error;

        else

            controls.feedback.ForegroundColor = theme.success;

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

            revealSolution(controls.view, state, theme);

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
        renderBoard(controls.view, state, theme);

        % Update campaign information
        controls.level.String = sprintf( ...
            'Level %d / %d', state.level, config.totalLevels);

        controls.difficulty.String = state.difficulty;

        % Update the mistake counter
        controls.mistakes.String = sprintf( ...
            'Mistakes: %d / %d', ...
            state.mistakes, state.maxMistakes);

        % Update mistake counter colour
        if state.mistakes == 0

            controls.mistakes.ForegroundColor = theme.text;

        elseif state.mistakes == 1

            controls.mistakes.ForegroundColor = theme.warning;

        else

            controls.mistakes.ForegroundColor = theme.error;

        end

        % Determine whether the board accepts input
        isLocked = isGenerating || ...
            state.isGameOver || ...
            state.isCompleted || ...
            state.isRevealing || ...
            state.isRevealed;

        % Update the number pad
        if isLocked

            set(controls.numbers, 'Enable', 'off');

        else

            set(controls.numbers, 'Enable', 'on');

        end

        % Update main menu availability
        if isGenerating || state.isRevealing

            controls.menu.Enable = 'off';

        else

            controls.menu.Enable = 'on';

        end

        % Configure the primary action button
        controls.action.FontWeight = 'bold';
        controls.action.BackgroundColor = theme.primary;
        controls.action.ForegroundColor = theme.primaryText;

        if isGenerating

            controls.action.String = 'Generating...';
            controls.action.Enable = 'off';

        elseif state.isRevealing

            controls.action.String = 'Revealing...';
            controls.action.Enable = 'off';

        elseif state.isRevealed

            controls.action.String = 'Try Again';
            controls.action.Enable = 'on';
            controls.action.Callback = @retryCurrentLevel;

        elseif isCampaignCompleted(state)

            controls.action.String = 'Completed';
            controls.action.Enable = 'off';

        elseif state.isCompleted

            controls.action.String = 'Next Level';
            controls.action.Enable = 'on';
            controls.action.Callback = @playNextLevel;

        else

            controls.action.String = 'Erase';
            controls.action.FontWeight = 'normal';

            controls.action.BackgroundColor = theme.surface;
            controls.action.ForegroundColor = theme.text;

            controls.action.Callback = @(~, ~) inputDigit(0);

            if isLocked

                controls.action.Enable = 'off';

            else

                controls.action.Enable = 'on';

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

        controls.feedback.String = 'Generating a new puzzle...';
        controls.feedback.ForegroundColor = theme.primary;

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

            controls.sizeWarning.Position = [ ...
                5, ...
                max(1, floor(height / 2) - 40), ...
                max(1, width - 10), ...
                min(80, max(1, height))];

            controls.sizeWarning.Visible = 'on';

            return;

        end

        % Restore the normal gameplay interface
        controls.sizeWarning.Visible = 'off';

        setGameplayVisibility('on');

        % Position header components
        controls.title.Position = layout.title;
        controls.menu.Position = layout.menu;

        controls.level.Position = layout.level;
        controls.difficulty.Position = layout.difficulty;
        controls.mistakes.Position = layout.mistakes;

        % Position the board and feedback bar
        controls.boardPanel.Position = layout.board;

        controls.feedback.Position = layout.feedback;

        % Position the action button
        controls.action.Position = layout.action;

        % Scale interface typography
        scale = layout.scale;

        controls.title.FontSize = min(24, round(24 * scale));

        controls.level.FontSize = min(14, round(14 * scale));

        controls.difficulty.FontSize = min(13, round(13 * scale));

        controls.mistakes.FontSize = min(13, round(13 * scale));

        controls.feedback.FontSize = min(13, round(13 * scale));

        controls.menu.FontSize = min(12, round(12 * scale));

        controls.action.FontSize = min(13, round(13 * scale));

        % Position and resize the number buttons
        for index = 1:9

            controls.numbers(index).Position = ...
                layout.numbers(index, :);

            controls.numbers(index).FontSize = ...
                layout.numberFontSize;

        end

        % Scale Sudoku digits
        resizeBoard(controls.view);

    end


    % Show or hide all gameplay components
    function setGameplayVisibility(visibility)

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

end