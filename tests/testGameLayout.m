function tests = testGameLayout
%TESTGAMELAYOUT Verify responsive gameplay layout calculations.

    tests = functiontests(localfunctions);

end


function testStandardWindow(testCase)

    layout = calculateGameLayout(600, 650);

    verifyFalse(testCase, layout.isTooSmall);

    verifyEqual(testCase, ...
        layout.board(3), layout.board(4));

end


function testLandscapeWindow(testCase)

    layout = calculateGameLayout(1000, 700);

    verifyFalse(testCase, layout.isTooSmall);

    verifyEqual(testCase, layout.mode, 'landscape');

end


function testPortraitWindow(testCase)

    layout = calculateGameLayout(400, 700);

    verifyFalse(testCase, layout.isTooSmall);

    verifyEqual(testCase, layout.mode, 'portrait');

end


function testShortLandscapeWindow(testCase)

    layout = calculateGameLayout(800, 450);

    verifyFalse(testCase, layout.isTooSmall);

    verifyEqual(testCase, layout.mode, 'landscape');

end


function testInsufficientWidth(testCase)

    layout = calculateGameLayout(300, 700);

    verifyTrue(testCase, layout.isTooSmall);

end


function testInsufficientHeight(testCase)

    layout = calculateGameLayout(800, 250);

    verifyTrue(testCase, layout.isTooSmall);

end


function testMinimumPortraitWindow(testCase)

    layout = calculateGameLayout(360, 500);

    verifyFalse(testCase, layout.isTooSmall);

    verifyEqual(testCase, layout.board(3), 252);

end


function testNumberButtonCount(testCase)

    layout = calculateGameLayout(600, 650);

    verifySize(testCase, layout.numbers, [9 4]);

end


function testSquareBoardAcrossWindowSizes(testCase)

    for width = 350:50:1500

        for height = 300:50:1000

            layout = calculateGameLayout(width, height);

            if layout.isTooSmall

                continue;

            end

            verifyEqual(testCase, ...
                layout.board(3), layout.board(4));

            verifyGreaterThanOrEqual(testCase, ...
                layout.board(3), 252);

        end

    end

end


function testComponentsWithinBounds(testCase)

    for width = 350:50:1500

        for height = 300:50:1000

            layout = calculateGameLayout(width, height);

            if layout.isTooSmall

                continue;

            end

            components = getComponents(layout);

            % Verify positive component dimensions
            verifyTrue(testCase, ...
                all(components(:, 3) > 0));

            verifyTrue(testCase, ...
                all(components(:, 4) > 0));

            % Verify horizontal boundaries
            verifyTrue(testCase, ...
                all(components(:, 1) >= 0));

            verifyTrue(testCase, ...
                all(components(:, 1) + ...
                components(:, 3) <= width + 1e-9));

            % Verify vertical boundaries
            verifyTrue(testCase, ...
                all(components(:, 2) >= 0));

            verifyTrue(testCase, ...
                all(components(:, 2) + ...
                components(:, 4) <= height + 1e-9));

        end

    end

end


function testNoComponentOverlap(testCase)

    for width = 350:50:1500

        for height = 300:50:1000

            layout = calculateGameLayout(width, height);

            if layout.isTooSmall

                continue;

            end

            components = getComponents(layout);

            for i = 1:size(components, 1)

                for j = i + 1:size(components, 1)

                    if rectanglesOverlap( ...
                            components(i, :), components(j, :))

                        message = sprintf( ...
                            ['Components %d and %d overlap ' ...
                             'at window size %d x %d.'], ...
                            i, j, width, height);

                        verifyFail(testCase, message);

                        return;

                    end

                end

            end

        end

    end

end


function components = getComponents(layout)
%GETCOMPONENTS Collect all component rectangles.

    components = [
        layout.title
        layout.menu
        layout.level
        layout.difficulty
        layout.mistakes
        layout.board
        layout.feedback
        layout.action
        layout.numbers
    ];

end


function overlap = rectanglesOverlap(a, b)
%RECTANGLESOVERLAP Determine whether two rectangles overlap.

    tolerance = 1e-9;

    horizontalOverlap = ...
        min(a(1) + a(3), b(1) + b(3)) ...
        - max(a(1), b(1));

    verticalOverlap = ...
        min(a(2) + a(4), b(2) + b(4)) ...
        - max(a(2), b(2));

    overlap = horizontalOverlap > tolerance && ...
        verticalOverlap > tolerance;

end