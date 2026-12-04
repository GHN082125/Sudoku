function [row, col, digit] = findNakedSingle(candidates)
%FINDNAKEDSINGLE Find a cell containing exactly one candidate.
%
%   Returns row = 0, col = 0 and digit = 0 if no naked
%   single exists.

    % Initialize the result
    row = 0;
    col = 0;
    digit = 0;

    % Count the candidates in each cell
    candidateCounts = sum(candidates, 3);

    % Find the first cell containing exactly one candidate
    index = find(candidateCounts == 1, 1);

    % Return if no naked single exists
    if isempty(index)
        return;
    end

    % Convert the linear index to row and column indices
    [row, col] = ind2sub([9, 9], index);

    % Determine the only possible digit
    digit = find(candidates(row, col, :), 1);

end