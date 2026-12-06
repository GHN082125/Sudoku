function tests = testInterface
%TESTINTERFACE Smoke tests for graphical interface components.
%
%   Verifies interface construction, board rendering, responsive
%   layout, gameplay controls and instruction navigation.

    tests = functiontests(localfunctions);

end


function setup(testCase)
% Create an isolated, hidden application window.

    theme = getTheme();

    window = figure( ...
        'Visible', 'off', ...
        'MenuBar', 'none', ...
        'ToolBar', 'none', ...
        'NumberTitle', 'off', ...
        'Units', 'pixels', ...
        'Position', [100 100 600 650], ...
        'Color', theme.background);

    addTeardown(testCase, @delete, window);

    panel = uipanel( ...
        'Parent', window, ...
        'Units', 'pixels', ...
        'Position', [0 0 600 650], ...
        'BorderType', 'none', ...
        'BackgroundColor', theme.background);

    testCase.TestData.window = window;
    testCase.TestData.panel = panel;
    testCase.TestData.theme = theme;

end


function testBoardConstruction(testCase)
% Verify the graphical structure of the Sudoku board.

    panel = testCase.TestData.panel;
    theme = testCase.TestData.theme;

    view = createBoardView(panel, theme);

    verifyTrue(testCase, isgraphics(view.axes));

    verifySize(testCase, view.cells, [9 9]);
    verifySize(testCase, view.digits, [9 9]);

    verifyTrue(testCase, all(isgraphics(view.cells(:))));
    verifyTrue(testCase, all(isgraphics(view.digits(:))));

end


function testGameControls(testCase)
% Verify the construction of gameplay controls.

    panel = testCase.TestData.panel;
    theme = testCase.TestData.theme;

    controls = createGameControls(panel, theme);

    verifyTrue(testCase, isgraphics(controls.title));
    verifyTrue(testCase, isgraphics(controls.menu));
    verifyTrue(testCase, isgraphics(controls.action));
    verifyTrue(testCase, isgraphics(controls.feedback));

    verifyEqual(testCase, numel(controls.numbers), 9);

    for digit = 1:9

        verifyEqual(testCase, ...
            controls.numbers(digit).String, num2str(digit));

    end

end


function testBoardRendering(testCase)
% Verify original clues and empty cells.

    panel = testCase.TestData.panel;
    theme = testCase.TestData.theme;

    view = createBoardView(panel, theme);

    state = createGameState(1);

    renderBoard(view, state, theme);

    [row, col] = find(state.fixedCells, 1);

    verifyEqual(testCase, ...
        view.digits(row, col).String, ...
        num2str(state.board(row, col)));

    verifyEqual(testCase, ...
        view.digits(row, col).Color, theme.fixedDigit);

    verifyEqual(testCase, ...
        view.digits(row, col).FontWeight, 'bold');

    [row, col] = find(~state.fixedCells, 1);

    verifyTrue(testCase, isempty(view.digits(row, col).String));

end


function testPlayerEntryRendering(testCase)
% Verify correct and incorrect entry colours.

    panel = testCase.TestData.panel;
    theme = testCase.TestData.theme;

    view = createBoardView(panel, theme);

    state = createGameState(1);

    [row, col] = find(~state.fixedCells, 1);

    correctDigit = state.solution(row, col);

    incorrectDigit = mod(correctDigit, 9) + 1;

    state = enterDigit(state, row, col, incorrectDigit);

    renderBoard(view, state, theme);

    verifyEqual(testCase, ...
        view.digits(row, col).Color, theme.incorrectDigit);

    state = enterDigit(state, row, col, correctDigit);

    renderBoard(view, state, theme);

    verifyEqual(testCase, ...
        view.digits(row, col).Color, theme.playerDigit);

end


function testResponsiveLayout(testCase)
% Verify gameplay visibility across different window dimensions.

    panel = testCase.TestData.panel;
    theme = testCase.TestData.theme;

    controls = createGameControls(panel, theme);

    % Standard portrait layout
    panel.Position = [0 0 600 650];

    tooSmall = applyGameLayout(panel, controls);

    verifyFalse(testCase, tooSmall);

    verifyEqual(testCase, ...
        char(controls.boardPanel.Visible), 'on');

    % Landscape layout
    panel.Position = [0 0 1000 780];

    tooSmall = applyGameLayout(panel, controls);

    verifyFalse(testCase, tooSmall);

    verifyEqual(testCase, ...
        char(controls.sizeWarning.Visible), 'off');

    % Insufficient window dimensions
    panel.Position = [0 0 200 200];

    tooSmall = applyGameLayout(panel, controls);

    verifyTrue(testCase, tooSmall);

    verifyEqual(testCase, ...
        char(controls.sizeWarning.Visible), 'on');

    verifyEqual(testCase, ...
        char(controls.boardPanel.Visible), 'off');

    % Restore a usable window size
    panel.Position = [0 0 600 650];

    tooSmall = applyGameLayout(panel, controls);

    verifyFalse(testCase, tooSmall);

    verifyEqual(testCase, ...
        char(controls.boardPanel.Visible), 'on');

end


function testActionButtonTransitions(testCase)
% Verify the action button throughout gameplay.

    panel = testCase.TestData.panel;
    theme = testCase.TestData.theme;

    config = getGameConfig();

    controls = createGameControls(panel, theme);

    state = createGameState(1);

    % Ordinary gameplay
    updateGameControls(controls, state, theme, config, false);

    verifyEqual(testCase, controls.action.String, 'Erase');
    verifyEqual(testCase, controls.action.Enable, 'on');

    % Puzzle generation
    updateGameControls(controls, state, theme, config, true);

    verifyEqual(testCase, ...
        controls.action.String, 'Generating...');

    verifyEqual(testCase, controls.action.Enable, 'off');

    % Solution revelation
    state.isGameOver = true;
    state.isRevealing = true;

    updateGameControls(controls, state, theme, config, false);

    verifyEqual(testCase, ...
        controls.action.String, 'Revealing...');

    verifyEqual(testCase, controls.action.Enable, 'off');

    % Retry after defeat
    state.isRevealing = false;
    state.isRevealed = true;

    updateGameControls(controls, state, theme, config, false);

    verifyEqual(testCase, controls.action.String, 'Try Again');
    verifyEqual(testCase, controls.action.Enable, 'on');

    % Successful level completion
    state.isGameOver = false;
    state.isRevealed = false;
    state.isCompleted = true;
    state.board = state.solution;

    updateGameControls(controls, state, theme, config, false);

    verifyEqual(testCase, controls.action.String, 'Next Level');

end


function testRevealRendering(testCase)
% Verify solution rendering and typography restoration.

    panel = testCase.TestData.panel;
    theme = testCase.TestData.theme;

    view = createBoardView(panel, theme);

    state = createGameState(1);

    [row, col] = find(~state.fixedCells, 1);

    state.isGameOver = true;
    state.isRevealed = true;

    renderBoard(view, state, theme);

    verifyEqual(testCase, ...
        view.digits(row, col).String, ...
        num2str(state.solution(row, col)));

    verifyEqual(testCase, ...
        view.digits(row, col).Color, theme.revealedDigit);

    verifyEqual(testCase, ...
        view.digits(row, col).FontAngle, 'italic');

    % Verify restoration of ordinary gameplay typography
    state.isGameOver = false;
    state.isRevealed = false;

    renderBoard(view, state, theme);

    verifyEqual(testCase, ...
        view.digits(row, col).FontAngle, 'normal');

end


function testScreenNavigation(testCase)
% Verify navigation between panels.

    window = testCase.TestData.window;
    firstPanel = testCase.TestData.panel;

    secondPanel = uipanel( ...
        'Parent', window, ...
        'Visible', 'off');

    showScreen(firstPanel, secondPanel);

    verifyEqual(testCase, char(firstPanel.Visible), 'off');
    verifyEqual(testCase, char(secondPanel.Visible), 'on');

    showScreen(secondPanel, firstPanel);

    verifyEqual(testCase, char(firstPanel.Visible), 'on');
    verifyEqual(testCase, char(secondPanel.Visible), 'off');

end


function testInstructionsConstruction(testCase)
% Verify instructions and scroll wheel callback construction.

    window = testCase.TestData.window;
    menuPanel = testCase.TestData.panel;
    theme = testCase.TestData.theme;

    instructionsPanel = howToPlay( ...
        window, ...
        menuPanel, ...
        theme.background, ...
        theme.primary, ...
        theme.text, ...
        theme.surface);

    verifyTrue(testCase, isgraphics(instructionsPanel));

    verifyEqual(testCase, char(instructionsPanel.Visible), 'off');

    verifyFalse(testCase, isempty(window.WindowScrollWheelFcn));

    showScreen(menuPanel, instructionsPanel);

    verifyEqual(testCase, char(instructionsPanel.Visible), 'on');

end


function testCompletionScreenConstruction(testCase)
% Verify campaign completion screen construction.

    window = testCase.TestData.window;
    menuPanel = testCase.TestData.panel;

    panel = completionScreen(window, menuPanel);

    verifyTrue(testCase, isgraphics(panel));

    buttons = findall(panel, ...
        'Type', 'uicontrol', ...
        'Style', 'pushbutton');

    verifyEqual(testCase, numel(buttons), 1);

    verifyEqual(testCase, buttons.String, 'Main Menu');

end