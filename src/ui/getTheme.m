function theme = getTheme()
%GETTHEME Return the shared visual theme for the Sudoku application.

    % Typography
    theme.fontName = 'Segoe UI';

    % Application colours
    theme.background = [242 247 252] / 255;
    theme.surface = [255 255 255] / 255;

    % Text colours
    theme.text = [25 38 63] / 255;
    theme.secondaryText = [100 116 139] / 255;

    % Primary controls
    theme.primary = [26 89 166] / 255;
    theme.primaryText = [255 255 255] / 255;

    % Sudoku digits
    theme.fixedDigit = [25 38 63] / 255;
    theme.playerDigit = [23 105 194] / 255;
    theme.incorrectDigit = [198 40 40] / 255;
    theme.noteDigit = [100 116 139] / 255;

    % Cell highlighting
    theme.selectedCell = [184 217 255] / 255;
    theme.relatedCell = [234 242 252] / 255;
    theme.matchingCell = [209 229 255] / 255;

    % Grid boundaries
    theme.gridLight = [178 193 210] / 255;
    theme.gridDark = [25 38 63] / 255;

    % Feedback colours
    theme.success = [21 128 61] / 255;
    theme.warning = [180 83 9] / 255;
    theme.error = [198 40 40] / 255;

    % Solution revelation
    theme.revealedDigit = [21 128 61] / 255;
    theme.correctedDigit = [198 40 40] / 255;
    theme.correctedCell = [254 226 226] / 255;

end