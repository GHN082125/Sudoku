function tests = testReveal
%TESTREVEAL Unit tests for solution revelation.

    tests = functiontests(localfunctions);

end


function setupOnce(testCase)

    testCase.TestData.theme = getTheme();

    [puzzle, solution] = loadPuzzle(1);

    state.initialBoard = puzzle;
    state.board = puzzle;
    state.solution = solution;
    state.fixedCells = puzzle ~= 0;

    testCase.TestData.state = state;

end


function testOriginalClueStyle(testCase)

    state = testCase.TestData.state;
    theme = testCase.TestData.theme;

    [row, col] = find(state.fixedCells, 1);

    [colour, background, weight] = ...
        getRevealStyle(state, row, col, theme);

    verifyEqual(testCase, colour, theme.fixedDigit);
    verifyEqual(testCase, background, theme.surface);
    verifyEqual(testCase, weight, 'bold');

end


function testCorrectEntryStyle(testCase)

    state = testCase.TestData.state;
    theme = testCase.TestData.theme;

    [row, col] = find(~state.fixedCells, 1);

    state.board(row, col) = state.solution(row, col);

    [colour, background, weight] = ...
        getRevealStyle(state, row, col, theme);

    verifyEqual(testCase, colour, theme.playerDigit);
    verifyEqual(testCase, background, theme.surface);
    verifyEqual(testCase, weight, 'normal');

end


function testIncorrectEntryStyle(testCase)

    state = testCase.TestData.state;
    theme = testCase.TestData.theme;

    [row, col] = find(~state.fixedCells, 1);

    state.board(row, col) = ...
        mod(state.solution(row, col), 9) + 1;

    [colour, background, weight] = ...
        getRevealStyle(state, row, col, theme);

    verifyEqual(testCase, colour, theme.correctedDigit);
    verifyEqual(testCase, background, theme.correctedCell);
    verifyEqual(testCase, weight, 'normal');

end


function testEmptyCellStyle(testCase)

    state = testCase.TestData.state;
    theme = testCase.TestData.theme;

    [row, col] = find(~state.fixedCells, 1);

    [colour, background, weight] = ...
        getRevealStyle(state, row, col, theme);

    verifyEqual(testCase, colour, theme.revealedDigit);
    verifyEqual(testCase, background, theme.surface);
    verifyEqual(testCase, weight, 'normal');

end


function testRevealedDigitTypography(testCase)

    state = testCase.TestData.state;
    theme = testCase.TestData.theme;

    [row, col] = find(~state.fixedCells, 1);

    % Automatically revealed digits use italic typography
    [~, ~, weight, angle] = ...
        getRevealStyle(state, row, col, theme);

    verifyEqual(testCase, weight, 'normal');

    verifyEqual(testCase, angle, 'italic');

end


function testOriginalClueTypography(testCase)

    state = testCase.TestData.state;
    theme = testCase.TestData.theme;

    [row, col] = find(state.fixedCells, 1);

    % Original clues remain bold and upright
    [~, ~, weight, angle] = ...
        getRevealStyle(state, row, col, theme);

    verifyEqual(testCase, weight, 'bold');

    verifyEqual(testCase, angle, 'normal');

end


function testPlayerEntryTypography(testCase)

    state = testCase.TestData.state;
    theme = testCase.TestData.theme;

    [row, col] = find(~state.fixedCells, 1);

    state.board(row, col) = state.solution(row, col);

    % Correct player entries remain upright
    [~, ~, weight, angle] = ...
        getRevealStyle(state, row, col, theme);

    verifyEqual(testCase, weight, 'normal');

    verifyEqual(testCase, angle, 'normal');

end


function testCorrectedDigitTypography(testCase)

    state = testCase.TestData.state;
    theme = testCase.TestData.theme;

    [row, col] = find(~state.fixedCells, 1);

    state.board(row, col) = ...
        mod(state.solution(row, col), 9) + 1;

    % Corrected mistakes retain distinct background shading
    [~, background, weight, angle] = ...
        getRevealStyle(state, row, col, theme);

    verifyEqual(testCase, background, theme.correctedCell);

    verifyEqual(testCase, weight, 'normal');

    verifyEqual(testCase, angle, 'normal');

end