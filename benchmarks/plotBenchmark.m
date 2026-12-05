function plotBenchmark(results, summary)
%PLOTBENCHMARK Visualise Sudoku generation performance.

    % Define the chart colour palette
    navy = [25 38 63] / 255;
    blue = [26 89 166] / 255;
    lightBlue = [112 169 224] / 255;
    green = [21 128 61] / 255;
    orange = [217 119 6] / 255;
    background = [250 252 255] / 255;

    % Extract difficulty labels
    labels = cellstr(summary.Difficulty);

    categoryCount = height(summary);

    % Create the benchmark dashboard
    figure( ...
        'Name', 'Sudoku Performance Benchmark', ...
        'NumberTitle', 'off', ...
        'Color', background, ...
        'Position', [100 100 1100 760]);

    layout = tiledlayout(2, 2, ...
        'TileSpacing', 'compact', ...
        'Padding', 'compact');

    title(layout, 'Sudoku Generation Performance', ...
        'FontSize', 19, ...
        'FontWeight', 'bold', ...
        'Color', navy);

    % Chart 1: Mean, median and 95th percentile
    ax1 = nexttile;

    bars = bar(ax1, [ ...
        summary.MeanTime, ...
        summary.MedianTime, ...
        summary.P95Time], 'grouped');

    bars(1).FaceColor = blue;
    bars(2).FaceColor = lightBlue;
    bars(3).FaceColor = orange;

    set(bars, 'EdgeColor', 'none');

    title(ax1, 'Generation Time by Difficulty');

    ylabel(ax1, 'Time (seconds)');

    xticks(ax1, 1:categoryCount);
    xticklabels(ax1, labels);

    legend(ax1, {'Mean', 'Median', '95th percentile'}, ...
        'Location', 'best');

    grid(ax1, 'on');

    % Chart 2: Generation source distribution
    ax2 = nexttile;

    bars = bar(ax2, [ ...
        summary.GeneratedPercent, ...
        summary.RandomizedPercent, ...
        summary.CampaignPercent], 'stacked');

    bars(1).FaceColor = blue;
    bars(2).FaceColor = green;
    bars(3).FaceColor = orange;

    set(bars, 'EdgeColor', 'none');

    title(ax2, 'Puzzle Generation Sources');

    ylabel(ax2, 'Percentage (%)');

    ylim(ax2, [0 100]);

    xticks(ax2, 1:categoryCount);
    xticklabels(ax2, labels);

    legend(ax2, {'Generated', 'Randomized', 'Campaign'}, ...
        'Location', 'best');

    grid(ax2, 'on');

    % Chart 3: Individual generation measurements
    ax3 = nexttile;

    scatter(ax3, ...
        results.Level, ...
        results.TimeSeconds, ...
        38, ...
        blue, ...
        'filled');

    title(ax3, 'Individual Generation Times');

    xlabel(ax3, 'Campaign level');
    ylabel(ax3, 'Time (seconds)');

    xlim(ax3, [0.5, max(results.Level) + 0.5]);

    grid(ax3, 'on');

    % Chart 4: Average number of clues
    ax4 = nexttile;

    bar(ax4, summary.MeanClues, ...
        'FaceColor', blue, ...
        'EdgeColor', 'none');

    title(ax4, 'Average Number of Clues');

    ylabel(ax4, 'Clues');

    xticks(ax4, 1:categoryCount);
    xticklabels(ax4, labels);

    grid(ax4, 'on');

    % Apply consistent chart formatting
    axesList = [ax1, ax2, ax3, ax4];

    for i = 1:numel(axesList)

        axesList(i).FontName = 'Segoe UI';
        axesList(i).FontSize = 11;
        axesList(i).XColor = navy;
        axesList(i).YColor = navy;
        axesList(i).GridAlpha = 0.12;
        axesList(i).Box = 'off';

    end

end