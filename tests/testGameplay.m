function tests = testGameplay
%TESTGAMEPLAY Unit tests for Sudoku gameplay logic.

    tests = functiontests(localfunctions);

end


function setupOnce(testCase)
% Generate a reusable initial game state.

    testCase.TestData.initialState = createGameState(1);

end


function testInitialState(testCase)

    state = testCase.TestData.initialState;

    verifyEqual(testCase, state.level, 1);
    verifyEqual(testCase, state.difficulty, 'Easy');

    verifyEqual(testCase, state.board, state.initialBoard);

    verifyEqual(testCase, ...
        state.fixedCells, state.initialBoard ~= 0);

    verifySize(testCase, state.notes, [9 9 9]);

    verifyFalse(testCase, any(state.notes(:)));

    verifyEqual(testCase, state.mistakes, 0);
    verifyEqual(testCase, state.maxMistakes, 3);

    verifyFalse(testCase, state.notesMode);
    verifyFalse(testCase, state.isCompleted);
    verifyFalse(testCase, state.isGameOver);
    verifyFalse(testCase, state.isRevealing);
    verifyFalse(testCase, state.isRevealed);

end


function testInitialSelection(testCase)

    state = testCase.TestData.initialState;

    row = state.selectedRow;
    col = state.selectedCol;

    verifyEqual(testCase, state.board(row, col), 0);

    verifyFalse(testCase, state.fixedCells(row, col));

end


function testCorrectInput(testCase)

    state = testCase.TestData.initialState;

    [row, col] = find(state.board == 0, 1);

    digit = state.solution(row, col);

    [state, ~] = enterDigit(state, row, col, digit);

    verifyEqual(testCase, state.board(row, col), digit);
    verifyEqual(testCase, state.mistakes, 0);

end


function testIncorrectInput(testCase)

    state = testCase.TestData.initialState;

    [row, col] = find(state.board == 0, 1);

    digit = mod(state.solution(row, col), 9) + 1;

    [state, ~] = enterDigit(state, row, col, digit);

    verifyEqual(testCase, state.board(row, col), digit);
    verifyEqual(testCase, state.mistakes, 1);

end


function testRepeatedMistake(testCase)

    state = testCase.TestData.initialState;

    [row, col] = find(state.board == 0, 1);

    digit = mod(state.solution(row, col), 9) + 1;

    [state, ~] = enterDigit(state, row, col, digit);
    [state, ~] = enterDigit(state, row, col, digit);

    verifyEqual(testCase, state.mistakes, 1);

end


function testCorrectingMistake(testCase)

    state = testCase.TestData.initialState;

    [row, col] = find(state.board == 0, 1);

    correctDigit = state.solution(row, col);
    wrongDigit = mod(correctDigit, 9) + 1;

    [state, ~] = enterDigit(state, row, col, wrongDigit);
    [state, ~] = enterDigit(state, row, col, correctDigit);

    verifyEqual(testCase, state.board(row, col), correctDigit);
    verifyEqual(testCase, state.mistakes, 1);

    [incorrectCells, ~] = checkBoard(state);

    verifyFalse(testCase, any(incorrectCells(:)));

end


function testFixedCellProtection(testCase)

    state = testCase.TestData.initialState;

    [row, col] = find(state.fixedCells, 1);

    originalDigit = state.board(row, col);

    differentDigit = mod(originalDigit, 9) + 1;

    [state, ~] = enterDigit(state, row, col, differentDigit);

    verifyEqual(testCase, state.board(row, col), originalDigit);

    [state, ~] = enterDigit(state, row, col, 0);

    verifyEqual(testCase, state.board(row, col), originalDigit);
    verifyEqual(testCase, state.mistakes, 0);

end


function testClearCell(testCase)

    state = testCase.TestData.initialState;

    [row, col] = find(state.board == 0, 1);

    digit = state.solution(row, col);

    [state, ~] = enterDigit(state, row, col, digit);
    [state, ~] = enterDigit(state, row, col, 0);

    verifyEqual(testCase, state.board(row, col), 0);

end


function testPencilMarkToggle(testCase)

    state = testCase.TestData.initialState;

    [row, col] = find(state.board == 0, 1);

    state.notesMode = true;

    [state, ~] = enterDigit(state, row, col, 5);

    verifyTrue(testCase, state.notes(row, col, 5));
    verifyEqual(testCase, state.board(row, col), 0);

    [state, ~] = enterDigit(state, row, col, 5);

    verifyFalse(testCase, state.notes(row, col, 5));

end


function testMultiplePencilMarks(testCase)

    state = testCase.TestData.initialState;

    [row, col] = find(state.board == 0, 1);

    state.notesMode = true;

    [state, ~] = enterDigit(state, row, col, 2);
    [state, ~] = enterDigit(state, row, col, 5);
    [state, ~] = enterDigit(state, row, col, 8);

    verifyEqual(testCase, nnz(state.notes(row, col, :)), 3);

    verifyTrue(testCase, state.notes(row, col, 2));
    verifyTrue(testCase, state.notes(row, col, 5));
    verifyTrue(testCase, state.notes(row, col, 8));

end


function testClearPencilMarks(testCase)

    state = testCase.TestData.initialState;

    [row, col] = find(state.board == 0, 1);

    state.notesMode = true;

    [state, ~] = enterDigit(state, row, col, 3);
    [state, ~] = enterDigit(state, row, col, 7);
    [state, ~] = enterDigit(state, row, col, 0);

    verifyEqual(testCase, nnz(state.notes(row, col, :)), 0);

end


function testPencilMarksOnFilledCell(testCase)

    state = testCase.TestData.initialState;

    [row, col] = find(state.board == 0, 1);

    digit = state.solution(row, col);

    [state, ~] = enterDigit(state, row, col, digit);

    state.notesMode = true;

    [state, ~] = enterDigit(state, row, col, 5);

    verifyFalse(testCase, state.notes(row, col, 5));
    verifyEqual(testCase, state.board(row, col), digit);

end


function testPeerNoteRemoval(testCase)

    state = testCase.TestData.initialState;

    % Populate notes to test the removal boundaries
    state.notes = true(9, 9, 9);

    state = removePeerNotes(state, 5, 5, 7);

    % Check the same row, column and subgrid
    verifyFalse(testCase, state.notes(5, 1, 7));
    verifyFalse(testCase, state.notes(1, 5, 7));
    verifyFalse(testCase, state.notes(4, 4, 7));

    % Check an unrelated cell
    verifyTrue(testCase, state.notes(1, 1, 7));

    % Check that other digits remain unchanged
    verifyTrue(testCase, state.notes(5, 1, 3));

    % Exactly 21 cells, including the selected cell, are affected
    verifyEqual(testCase, nnz(~state.notes(:, :, 7)), 21);

end


function testIncorrectDigitPreservesPeerNotes(testCase)

    state = testCase.TestData.initialState;

    [row, col] = find(state.board == 0, 1);

    wrongDigit = mod(state.solution(row, col), 9) + 1;

    peerCol = mod(col, 9) + 1;

    state.notes(row, peerCol, wrongDigit) = true;

    [state, ~] = enterDigit(state, row, col, wrongDigit);

    verifyTrue(testCase, state.notes(row, peerCol, wrongDigit));

end


function testBoardChecking(testCase)

    state = testCase.TestData.initialState;

    [row, col] = find(state.board == 0, 1);

    wrongDigit = mod(state.solution(row, col), 9) + 1;

    [state, ~] = enterDigit(state, row, col, wrongDigit);

    [incorrectCells, ~] = checkBoard(state);

    verifyTrue(testCase, incorrectCells(row, col));
    verifyEqual(testCase, nnz(incorrectCells), 1);

end


function testLevelCompletion(testCase)

    state = testCase.TestData.initialState;

    % Prepare a board with one remaining empty cell
    [row, col] = find(~state.fixedCells, 1);

    state.board = state.solution;
    state.board(row, col) = 0;

    digit = state.solution(row, col);

    [state, ~] = enterDigit(state, row, col, digit);

    verifyTrue(testCase, state.isCompleted);
    verifyFalse(testCase, state.isRevealed);

    verifyEqual(testCase, state.board, state.solution);

end


function testIncorrectFullBoard(testCase)

    state = testCase.TestData.initialState;

    [row, col] = find(~state.fixedCells, 1);

    state.board = state.solution;
    state.board(row, col) = 0;

    wrongDigit = mod(state.solution(row, col), 9) + 1;

    [state, ~] = enterDigit(state, row, col, wrongDigit);

    verifyEqual(testCase, nnz(state.board), 81);
    verifyFalse(testCase, state.isCompleted);

end


function testCompletedBoardProtection(testCase)

    state = testCase.TestData.initialState;

    state.board = state.solution;
    state.isCompleted = true;

    [row, col] = find(~state.fixedCells, 1);

    originalState = state;

    [state, ~] = enterDigit(state, row, col, 0);

    verifyEqual(testCase, state, originalState);

end

function testTwoMistakesAllowed(testCase)

    state = testCase.TestData.initialState;

    [row, col] = find(state.board == 0, 1);

    wrongDigits = setdiff(1:9, state.solution(row, col));

    for i = 1:2

        [state, ~] = enterDigit( ...
            state, row, col, wrongDigits(i));

    end

    verifyEqual(testCase, state.mistakes, 2);
    verifyFalse(testCase, state.isGameOver);

end


function testThreeMistakesCauseGameOver(testCase)

    state = testCase.TestData.initialState;

    state = simulateGameOver(state);

    verifyEqual(testCase, state.mistakes, 3);

    verifyTrue(testCase, state.isGameOver);
    verifyFalse(testCase, state.isCompleted);
    verifyFalse(testCase, state.isRevealed);
    verifyFalse(testCase, state.isRevealing);

end


function testGameOverPreservesBoard(testCase)

    state = testCase.TestData.initialState;

    state = simulateGameOver(state);

    [incorrectCells, ~] = checkBoard(state);

    verifyTrue(testCase, any(incorrectCells(:)));

    verifyFalse(testCase, ...
        isequal(state.board, state.solution));

end


function testGameOverBlocksInput(testCase)

    state = testCase.TestData.initialState;

    state = simulateGameOver(state);

    originalState = state;

    [row, col] = find(~state.fixedCells, 1);

    [state, ~] = enterDigit(state, row, col, 5);

    verifyEqual(testCase, state, originalState);

    [state, ~] = enterDigit(state, row, col, 0);

    verifyEqual(testCase, state, originalState);

end


function testMistakeCounterLimit(testCase)

    state = testCase.TestData.initialState;

    state = simulateGameOver(state);

    [row, col] = find(~state.fixedCells, 1);

    for digit = 1:9

        [state, ~] = enterDigit(state, row, col, digit);

    end

    verifyEqual(testCase, state.mistakes, 3);

end


function testPencilMarksDoNotCountAsMistakes(testCase)

    state = testCase.TestData.initialState;

    state.notesMode = true;

    [row, col] = find(state.board == 0, 1);

    for digit = 1:9

        [state, ~] = enterDigit(state, row, col, digit);

    end

    verifyEqual(testCase, state.mistakes, 0);
    verifyFalse(testCase, state.isGameOver);

end


function testRevealProtection(testCase)

    state = testCase.TestData.initialState;

    state.isRevealing = true;

    originalState = state;

    [row, col] = find(~state.fixedCells, 1);

    [state, ~] = enterDigit(state, row, col, 5);

    verifyEqual(testCase, state, originalState);

end


function testRevealedBoardProtection(testCase)

    state = testCase.TestData.initialState;

    state = simulateGameOver(state);

    state.isRevealed = true;

    originalState = state;

    [row, col] = find(~state.fixedCells, 1);

    [state, ~] = enterDigit(state, row, col, 0);

    verifyEqual(testCase, state, originalState);

    verifyFalse(testCase, state.isCompleted);

end


function testRetryLevel(testCase)

    state = testCase.TestData.initialState;

    state = simulateGameOver(state);

    state.isRevealed = true;

    newState = retryLevel(state);

    % Preserve level and difficulty
    verifyEqual(testCase, newState.level, state.level);

    verifyEqual(testCase, ...
        newState.difficulty, state.difficulty);

    % Require a different puzzle
    verifyFalse(testCase, ...
        isequal(newState.initialBoard, state.initialBoard));

    % Verify the new puzzle
    verifyTrue(testCase, isValidBoard(newState.board));

    verifyEqual(testCase, ...
        countSolutions(newState.board), 1);

    verifyEqual(testCase, ...
        solveSudoku(newState.board), newState.solution);

    % Verify reset gameplay information
    verifyEqual(testCase, newState.mistakes, 0);
    verifyEqual(testCase, newState.maxMistakes, 3);

    verifyFalse(testCase, newState.notesMode);
    verifyFalse(testCase, any(newState.notes(:)));

    verifyFalse(testCase, newState.isCompleted);
    verifyFalse(testCase, newState.isGameOver);
    verifyFalse(testCase, newState.isRevealing);
    verifyFalse(testCase, newState.isRevealed);

end


function testRetryBeforeGameOver(testCase)

    state = testCase.TestData.initialState;

    verifyError(testCase, ...
        @() retryLevel(state), ...
        'Sudoku:RetryUnavailable');

end


function testRetryDuringReveal(testCase)

    state = testCase.TestData.initialState;

    state = simulateGameOver(state);

    state.isRevealing = true;

    verifyError(testCase, ...
        @() retryLevel(state), ...
        'Sudoku:RevealInProgress');

end


function testVictoryAfterTwoMistakes(testCase)

    state = testCase.TestData.initialState;

    [row, col] = find(~state.fixedCells, 1);

    state.board = state.solution;
    state.board(row, col) = 0;

    wrongDigits = setdiff(1:9, state.solution(row, col));

    for i = 1:2

        [state, ~] = enterDigit( ...
            state, row, col, wrongDigits(i));

    end

    [state, ~] = enterDigit( ...
        state, row, col, state.solution(row, col));

    verifyTrue(testCase, state.isCompleted);
    verifyFalse(testCase, state.isGameOver);

    verifyEqual(testCase, state.mistakes, 2);

end


function state = simulateGameOver(state)
%SIMULATEGAMEOVER Trigger defeat using three incorrect digits.

    [row, col] = find(state.board == 0, 1);

    wrongDigits = setdiff(1:9, state.solution(row, col));

    for i = 1:state.maxMistakes

        [state, ~] = enterDigit( ...
            state, row, col, wrongDigits(i));

    end

end


function testSelectionMovement(testCase)

    state = testCase.TestData.initialState;

    state.selectedRow = 5;
    state.selectedCol = 5;

    state = moveSelection(state, -1, 0);

    verifyEqual(testCase, state.selectedRow, 4);
    verifyEqual(testCase, state.selectedCol, 5);

    state = moveSelection(state, 0, 1);

    verifyEqual(testCase, state.selectedRow, 4);
    verifyEqual(testCase, state.selectedCol, 6);

    state = moveSelection(state, 1, 0);

    verifyEqual(testCase, state.selectedRow, 5);
    verifyEqual(testCase, state.selectedCol, 6);

    state = moveSelection(state, 0, -1);

    verifyEqual(testCase, state.selectedRow, 5);
    verifyEqual(testCase, state.selectedCol, 5);

end


function testUpperSelectionBoundaries(testCase)

    state = testCase.TestData.initialState;

    state.selectedRow = 1;
    state.selectedCol = 1;

    state = moveSelection(state, -1, 0);
    state = moveSelection(state, 0, -1);

    verifyEqual(testCase, state.selectedRow, 1);
    verifyEqual(testCase, state.selectedCol, 1);

end


function testLowerSelectionBoundaries(testCase)

    state = testCase.TestData.initialState;

    state.selectedRow = 9;
    state.selectedCol = 9;

    state = moveSelection(state, 1, 0);
    state = moveSelection(state, 0, 1);

    verifyEqual(testCase, state.selectedRow, 9);
    verifyEqual(testCase, state.selectedCol, 9);

end


function testSelectionBlockedAfterGameOver(testCase)

    state = testCase.TestData.initialState;

    state.selectedRow = 5;
    state.selectedCol = 5;

    state.isGameOver = true;

    originalState = state;

    state = moveSelection(state, 1, 0);

    verifyEqual(testCase, state, originalState);

end