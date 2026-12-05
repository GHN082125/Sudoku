function updateGameControls(controls, state, theme, config, isGenerating)
%UPDATEGAMECONTROLS Refresh gameplay labels and button states.

    % Update campaign information
    controls.level.String = sprintf( ...
        'Level %d / %d', state.level, config.totalLevels);

    controls.difficulty.String = state.difficulty;

    % Update the mistake counter
    controls.mistakes.String = sprintf( ...
        'Mistakes: %d / %d', ...
        state.mistakes, state.maxMistakes);

    % Determine the mistake counter colour
    if state.mistakes == 0

        controls.mistakes.ForegroundColor = theme.text;

    elseif state.mistakes >= state.maxMistakes - 1

        controls.mistakes.ForegroundColor = theme.error;

    else

        controls.mistakes.ForegroundColor = theme.warning;

    end

    % Determine whether player input is available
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

    % Apply the default primary action style
    controls.action.FontWeight = 'bold';

    controls.action.BackgroundColor = theme.primary;
    controls.action.ForegroundColor = theme.primaryText;

    % Configure the action button
    if isGenerating

        controls.action.String = 'Generating...';
        controls.action.Enable = 'off';

    elseif state.isRevealing

        controls.action.String = 'Revealing...';
        controls.action.Enable = 'off';

    elseif state.isRevealed

        controls.action.String = 'Try Again';
        controls.action.Enable = 'on';

    elseif isCampaignCompleted(state)

        controls.action.String = 'Completed';
        controls.action.Enable = 'off';

    elseif state.isCompleted

        controls.action.String = 'Next Level';
        controls.action.Enable = 'on';

    else

        controls.action.String = 'Erase';
        controls.action.FontWeight = 'normal';

        controls.action.BackgroundColor = theme.surface;
        controls.action.ForegroundColor = theme.text;

        if isLocked

            controls.action.Enable = 'off';

        else

            controls.action.Enable = 'on';

        end

    end

end