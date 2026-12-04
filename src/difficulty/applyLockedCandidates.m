function [candidates, technique, removed] = ...
    applyLockedCandidates(candidates)
%APPLYLOCKEDCANDIDATES Apply one locked candidate deduction.

    units = sudokuUnits();

    % Flatten the candidate matrix
    mask = reshape(candidates, 81, 9);

    technique = '';
    removed = 0;

    % Examine every source unit
    for source = 1:27

        cells = units(:, source);

        % Determine the type of deduction
        if source <= 18

            targets = 19:27;
            name = 'claiming';

        else

            targets = 1:18;
            name = 'pointing';

        end

        % Examine every digit
        for digit = 1:9

            possible = cells(mask(cells, digit));

            % Only pairs and triples need to be examined
            if numel(possible) < 2 || numel(possible) > 3
                continue;
            end

            for target = targets

                other = units(:, target);

                % Check whether all possible positions
                % belong to the target unit
                if ~all(ismember(possible, other))
                    continue;
                end

                % Find cells outside the source unit
                outside = other(~ismember(other, cells));

                % Find candidates that can be eliminated
                affected = outside(mask(outside, digit));

                if isempty(affected)
                    continue;
                end

                % Eliminate the candidates
                mask(affected, digit) = false;

                candidates = reshape(mask, 9, 9, 9);

                technique = name;
                removed = numel(affected);

                return;

            end

        end

    end

end