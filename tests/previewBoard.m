function previewBoard()
%PREVIEWBOARD Preview Sudoku board rendering and cell selection.

    % Load theme and initialise a puzzle
    theme = getTheme();

    state = createGameState(1);

    % Create the preview window
    window = figure( ...
        'Name', 'Sudoku - Board Preview', ...
        'NumberTitle', 'off', ...
        'MenuBar', 'none', ...
        'ToolBar', 'none', ...
        'Color', theme.background, ...
        'Position', [200 100 650 650], ...
        'Resize', 'on');

    % Centre the window on the screen
    movegui(window, 'center');

    % Create the graphical board
    view = createBoardView(window, theme);

    % Register mouse callbacks
    for row = 1:9

        for col = 1:9

            view.cells(row, col).ButtonDownFcn = ...
                @(~, ~) selectCell(row, col);

        end

    end

    % Register the resize callback
    window.SizeChangedFcn = @(~, ~) resizeBoard(view);

    % Render the initial board
    renderBoard(view, state, theme);

    resizeBoard(view);

    % Handle cell selection
    function selectCell(row, col)

        state.selectedRow = row;
        state.selectedCol = col;

        renderBoard(view, state, theme);

    end

end