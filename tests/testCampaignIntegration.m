function tests = testCampaignIntegration
%TESTCAMPAIGNINTEGRATION Verify complete campaign gameplay sequences.

    tests = functiontests(localfunctions);

end


function setup(testCase)

    % Preserve the random number generator state
    previousState = rng;

    addTeardown(testCase, @rng, previousState);

    rng(82125, 'twister');

end


function testCompleteCampaign(testCase)

    config = getGameConfig();

    state = createGameState(1);

    for level = 1:config.totalLevels

        % Verify level initialisation
        verifyEqual(testCase, state.level, level);

        verifyEqual(testCase, state.difficulty, ...
            getLevelDifficulty(level));

        verifyEqual(testCase, state.mistakes, 0);

        verifyFalse(testCase, state.isCompleted);
        verifyFalse(testCase, state.isGameOver);
        verifyFalse(testCase, state.isRevealed);

        verifyFalse(testCase, isCampaignCompleted(state));

        % Verify puzzle integrity
        verifyTrue(testCase, isValidBoard(state.board));

        verifyTrue(testCase, isValidBoard(state.solution));

        verifyEqual(testCase, countSolutions(state.board), 1);

        verifyEqual(testCase, ...
            evaluateDifficulty(state.board), ...
            state.difficulty);

        % Complete the puzzle through normal player input
        state = completePuzzle(testCase, state);

        verifyTrue(testCase, state.isCompleted);

        verifyFalse(testCase, state.isGameOver);

        verifyEqual(testCase, state.board, state.solution);

        if level < config.totalLevels

            verifyFalse(testCase, isCampaignCompleted(state));

            state = advanceLevel(state);

        else

            verifyTrue(testCase, isCampaignCompleted(state));

        end

    end

    % Prevent advancement beyond the final level
    verifyError(testCase, ...
        @() advanceLevel(state), ...
        'Sudoku:CampaignCompleted');

end


function testDefeatAndRecovery(testCase)

    state = createGameState(1);

    originalPuzzle = state.initialBoard;

    % Reach the mistake limit
    state = losePuzzle(testCase, state);

    verifyTrue(testCase, state.isGameOver);

    verifyFalse(testCase, state.isCompleted);

    verifyFalse(testCase, isCampaignCompleted(state));

    % Prevent advancement following defeat
    verifyError(testCase, ...
        @() advanceLevel(state), ...
        'Sudoku:InvalidAdvancement');

    % Simulate completion of the graphical reveal
    state.isRevealed = true;

    state = retryLevel(state);

    verifyEqual(testCase, state.level, 1);
    verifyEqual(testCase, state.mistakes, 0);

    verifyFalse(testCase, state.isGameOver);
    verifyFalse(testCase, state.isRevealed);

    verifyFalse(testCase, ...
        isequal(state.initialBoard, originalPuzzle));

    % Complete the replacement puzzle
    state = completePuzzle(testCase, state);

    state = advanceLevel(state);

    verifyEqual(testCase, state.level, 2);
    verifyEqual(testCase, state.mistakes, 0);

end


function testFinalLevelDefeat(testCase)

    config = getGameConfig();

    state = createGameState(config.totalLevels);

    state = losePuzzle(testCase, state);

    verifyTrue(testCase, state.isGameOver);

    verifyFalse(testCase, isCampaignCompleted(state));

    % Simulate completion of the graphical reveal
    state.isRevealed = true;

    verifyFalse(testCase, isCampaignCompleted(state));

    state = retryLevel(state);

    verifyEqual(testCase, state.level, config.totalLevels);

    state = completePuzzle(testCase, state);

    verifyTrue(testCase, isCampaignCompleted(state));

end


function testCampaignRestart(testCase)

    config = getGameConfig();

    % Complete the final campaign level
    state = createGameState(config.totalLevels);

    state = completePuzzle(testCase, state);

    verifyTrue(testCase, isCampaignCompleted(state));

    % Start an independent campaign
    newState = createGameState(1);

    verifyEqual(testCase, newState.level, 1);

    verifyEqual(testCase, newState.difficulty, ...
        config.difficulties{1});

    verifyEqual(testCase, newState.mistakes, 0);

    verifyFalse(testCase, newState.isCompleted);
    verifyFalse(testCase, newState.isGameOver);
    verifyFalse(testCase, newState.isRevealing);
    verifyFalse(testCase, newState.isRevealed);

    verifyFalse(testCase, isCampaignCompleted(newState));

end


function state = completePuzzle(testCase, state)

    % Complete the puzzle through normal digit entry
    emptyCells = find(state.board == 0);

    originalClues = state.initialBoard(state.fixedCells);

    for i = 1:numel(emptyCells)

        [row, col] = ind2sub([9, 9], emptyCells(i));

        digit = state.solution(row, col);

        state = enterDigit(state, row, col, digit);

        verifyEqual(testCase, state.board(row, col), digit);

        verifyEqual(testCase, ...
            state.board(state.fixedCells), originalClues);

        verifyEqual(testCase, ...
            state.isCompleted, i == numel(emptyCells));

        verifyFalse(testCase, state.isGameOver);

    end

end


function state = losePuzzle(testCase, state)

    % Reach the mistake limit through incorrect entries
    emptyCells = find(state.board == 0);

    assertGreaterThanOrEqual(testCase, ...
        numel(emptyCells), state.maxMistakes);

    for i = 1:state.maxMistakes

        [row, col] = ind2sub([9, 9], emptyCells(i));

        digit = mod(state.solution(row, col), 9) + 1;

        state = enterDigit(state, row, col, digit);

        verifyEqual(testCase, state.mistakes, i);

        verifyEqual(testCase, ...
            state.isGameOver, i == state.maxMistakes);

    end

end