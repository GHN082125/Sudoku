function tests = testProgression
%TESTPROGRESSION Unit tests for Sudoku campaign progression.

    tests = functiontests(localfunctions);

end


function testIncompleteLevelCannotAdvance(testCase)

    state = createGameState(1);

    verifyError(testCase, ...
        @() advanceLevel(state), ...
        'Sudoku:IncompleteLevel');

end


function testIncorrectBoardCannotAdvance(testCase)

    state = createGameState(1);

    state.isCompleted = true;

    verifyError(testCase, ...
        @() advanceLevel(state), ...
        'Sudoku:IncompleteLevel');

end


function testFailedLevelCannotAdvance(testCase)

    state = createGameState(1);

    state.isGameOver = true;
    state.mistakes = 3;

    verifyError(testCase, ...
        @() advanceLevel(state), ...
        'Sudoku:InvalidAdvancement');

end


function testRevealedLevelCannotAdvance(testCase)

    state = createGameState(1);

    state.board = state.solution;
    state.isCompleted = true;
    state.isRevealed = true;

    verifyError(testCase, ...
        @() advanceLevel(state), ...
        'Sudoku:InvalidAdvancement');

end


function testNormalAdvancement(testCase)

    state = completedLevel(1);

    newState = advanceLevel(state);

    verifyEqual(testCase, newState.level, 2);
    verifyEqual(testCase, newState.difficulty, 'Easy');

end


function testGameplayReset(testCase)

    state = completedLevel(1);

    state.mistakes = 2;

    newState = advanceLevel(state);

    verifyEqual(testCase, newState.mistakes, 0);
    verifyEqual(testCase, newState.maxMistakes, 3);

    verifyEqual(testCase, ...
        newState.board, newState.initialBoard);

    verifyFalse(testCase, newState.isCompleted);
    verifyFalse(testCase, newState.isGameOver);
    verifyFalse(testCase, newState.isRevealing);
    verifyFalse(testCase, newState.isRevealed);

end


function testEasyToMedium(testCase)

    state = completedLevel(5);

    newState = advanceLevel(state);

    verifyEqual(testCase, newState.level, 6);
    verifyEqual(testCase, newState.difficulty, 'Medium');

end


function testMediumToHard(testCase)

    state = completedLevel(10);

    newState = advanceLevel(state);

    verifyEqual(testCase, newState.level, 11);
    verifyEqual(testCase, newState.difficulty, 'Hard');

end


function testHardToExtreme(testCase)

    state = completedLevel(15);

    newState = advanceLevel(state);

    verifyEqual(testCase, newState.level, 16);
    verifyEqual(testCase, newState.difficulty, 'Extreme');

end


function testUnfinishedCampaign(testCase)

    state = completedLevel(19);

    verifyFalse(testCase, isCampaignCompleted(state));

end


function testIncompleteFinalLevel(testCase)

    state = createGameState(20);

    verifyFalse(testCase, isCampaignCompleted(state));

end


function testCampaignCompletion(testCase)

    state = completedLevel(20);

    verifyTrue(testCase, isCampaignCompleted(state));

end


function testFailedFinalLevel(testCase)

    state = completedLevel(20);

    state.isGameOver = true;
    state.isRevealed = true;

    verifyFalse(testCase, isCampaignCompleted(state));

end


function testCannotExceedFinalLevel(testCase)

    state = completedLevel(20);

    verifyError(testCase, ...
        @() advanceLevel(state), ...
        'Sudoku:CampaignCompleted');

end


function state = completedLevel(level)
%COMPLETEDLEVEL Create a completed level for progression testing.

    [puzzle, solution, difficulty] = loadPuzzle(level);

    state.level = level;
    state.difficulty = difficulty;

    state.initialBoard = puzzle;
    state.board = solution;
    state.solution = solution;

    state.mistakes = 0;
    state.maxMistakes = 3;

    state.isCompleted = true;
    state.isGameOver = false;
    state.isRevealing = false;
    state.isRevealed = false;

end