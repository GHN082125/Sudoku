function previewGame(level)
%PREVIEWGAME Preview the interactive Sudoku gameplay screen.

    % Default to the first level
    if nargin < 1

        level = 1;

    end

    % Load the application theme
    theme = getTheme();

    % Create a standalone preview window
    window = figure( ...
        'Name', 'Sudoku', ...
        'NumberTitle', 'off', ...
        'MenuBar', 'none', ...
        'ToolBar', 'none', ...
        'Color', theme.background, ...
        'Position', [100 100 1000 780], ...
        'Resize', 'on');

    % Centre the window
    movegui(window, 'center');

    % Create the gameplay screen
    gameScreen(window, [], level);

end