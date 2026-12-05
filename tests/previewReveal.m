function previewReveal()
%PREVIEWREVEAL Preview the game-over solution animation.

    % Initialise the game
    theme = getTheme();

    state = createGameState(1);

    % Find editable cells
    [rows, cols] = find(state.board == 0, 6);

    % Simulate three correct entries
    for i = 1:3

        row = rows(i);
        col = cols(i);

        digit = state.solution(row, col);

        [state, ~] = enterDigit(state, row, col, digit);

    end

    % Simulate three incorrect entries
    for i = 4:6

        row = rows(i);
        col = cols(i);

        digit = mod(state.solution(row, col), 9) + 1;

        [state, ~] = enterDigit(state, row, col, digit);

    end

    % Verify that game over was triggered
    assert(state.isGameOver);

    % Create the preview window
    window = figure( ...
        'Name', 'Sudoku - Solution Preview', ...
        'NumberTitle', 'off', ...
        'MenuBar', 'none', ...
        'ToolBar', 'none', ...
        'Color', theme.background, ...
        'Position', [100 100 650 650], ...
        'Resize', 'on');

    movegui(window, 'center');

    % Create the graphical board
    view = createBoardView(window, theme);

    window.SizeChangedFcn = @(~, ~) resizeBoard(view);

    renderBoard(view, state, theme);

    resizeBoard(view);

    drawnow;

    % Display the game-over dialogue
    dialogue = msgbox( ...
        'You have made three mistakes. The solution will now be revealed.', ...
        'Game Over', ...
        'warn', ...
        'modal');

    uiwait(dialogue);

    if ~isgraphics(window)

        return;

    end

    % Begin solution revelation
    state.isRevealing = true;

    revealSolution(view, state, theme);

    if ~isgraphics(window)

        return;

    end

    % Finalise the revealed board
    state.isRevealing = false;
    state.isRevealed = true;

    renderBoard(view, state, theme);

end