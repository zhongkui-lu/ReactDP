function fig = test_80ps_v2(filename, xRange, smoothWindowPs)
% Plot Figure 4b from the four-trajectory mean.
% Examples:
%   test_80ps_v2()
%   test_80ps_v2('merged_propargyl-2000k-10ns-average.csv')
%   test_80ps_v2([], [0.015 0.06], 0)  % draw raw values
%
% The default uses a 0.8 ps RLOESS smoothing window for display.
% xRange is in ns. The optional smoothing window is in ps.

scriptDir = fileparts(mfilename('fullpath'));
if nargin < 1 || isempty(filename)
    % Both files contain the same four-trajectory ring populations.
    candidates = {
        fullfile(scriptDir, 'propargyl_radical_fig4_a-b.csv')
        fullfile(scriptDir, 'merged_propargyl-2000k-10ns-average.csv')
        fullfile(pwd, 'propargyl_radical_fig4_a-b.csv')
        fullfile(pwd, 'merged_propargyl-2000k-10ns-average.csv')
    };
    idx = find(cellfun(@isfile, candidates), 1, 'first');
    if isempty(idx)
        error(['Four-trajectory CSV not found. Place propargyl_radical_fig4_a-b.csv ' ...
               'or merged_propargyl-2000k-10ns-average.csv beside the script, ' ...
               'or supply its full path.']);
    end
    filename = candidates{idx};
elseif ~isfile(filename)
    candidate = fullfile(scriptDir, filename);
    if isfile(candidate)
        filename = candidate;
    else
        error('CSV not found: %s', filename);
    end
end
if nargin < 2 || isempty(xRange)
    xRange = [0.015 0.06];
end
if nargin < 3 || isempty(smoothWindowPs)
    smoothWindowPs = 0.8;
end
validateattributes(xRange, {'numeric'}, {'real','finite','vector','numel',2});
if xRange(2) <= xRange(1)
    error('xRange must contain an increasing pair of times.');
end
validateattributes(smoothWindowPs, {'numeric'}, {'real','finite','scalar','nonnegative'});

% Read the literal header. MATLAB table imports may reinterpret purely
% numeric headings ('5', '6') as variable names or as numeric data.
fid = fopen(filename, 'r');
if fid < 0
    error('Cannot open CSV: %s', filename);
end
header = fgetl(fid);
fclose(fid);
if ~ischar(header)
    error('CSV has no header: %s', filename);
end
header = strrep(header, char(65279), '');
header = strrep(header, '"', '');
names = strtrim(strsplit(header, ','));
M = readmatrix(filename, 'Delimiter', ',', 'NumHeaderLines', 1);
if size(M,2) ~= numel(names)
    error('CSV header and numeric data have different column counts.');
end
if isequal(names, {'time_ns','3','4','5','6','7'})
    timeNs = M(:,1);
    ringCounts = M(:,4:5);
elseif isequal(names, {'timestep','frame','3','4','5','6','7'})
    % Integration timestep: 0.1 fs.
    timeNs = M(:,1) * 1e-7;
    ringCounts = M(:,5:6);
else
    error('Unexpected four-trajectory CSV header: %s', header);
end
if numel(timeNs) < 2 || any(~isfinite(timeNs)) || ...
        any(~isfinite(ringCounts(:))) || any(ringCounts(:) < 0)
    error('The input contains invalid time or ring-count data.');
end
dtPs = median(diff(timeNs)) * 1000;
% The deposited four-trajectory mean uses a shared 50 fs grid.
if any(abs(diff(timeNs)*1000 - 0.05) > 1e-6)
    error('Expected the four-trajectory mean on a 50 fs time grid.');
end
mask = timeNs >= xRange(1)-1e-12 & timeNs <= xRange(2)+1e-12;
if nnz(mask) < 2
    error('The requested time range contains fewer than two recorded points.');
end
x = timeNs(mask);
y = ringCounts(mask, :);

% Preserve the original panel colors, line styles and physical dimensions.
colors = [221 170 51; 204 26 26] / 255;
lineStyles = {'-.', ':'};
dataLineWidth = 2.0;

fig = figure('Visible','on', 'Units','centimeters', ...
    'Position',[2 2 5.35 4.20], 'Color','w');
ax = axes(fig);
hold(ax, 'on');

if smoothWindowPs > 0
    % Smoothing is for visualization only, with a fixed physical window.
    % Apply on the full time axis around the displayed interval so that
    % the selected x-range does not introduce artificial smoothing edges.
    nWindow = max(3, round(smoothWindowPs / dtPs));
    nWindow = min(nWindow, numel(timeNs));
    margin = nWindow;
    iFirst = find(mask, 1, 'first');
    iLast = find(mask, 1, 'last');
    iFrom = max(1, iFirst-margin);
    iTo = min(numel(timeNs), iLast+margin);
    plotCounts = smoothdata(ringCounts(iFrom:iTo,:), 1, 'rloess', nWindow);
    plotCounts = plotCounts(iFirst-iFrom+1:iLast-iFrom+1,:);
    % Retain the original PCHIP rendering, with at least the original
    % number of samples and no extrapolation beyond recorded times.
    xPlot = linspace(x(1), x(end), max(600,numel(x)))';
    plotCounts = interp1(x, plotCounts, xPlot, 'pchip');
else
    xPlot = x;
    plotCounts = y;
end

for k = 1:2
    plot(ax, xPlot, plotCounts(:,k), ...
        'LineStyle', lineStyles{k}, 'Color', colors(k,:), ...
        'LineWidth', dataLineWidth);
end

xlim(ax, xRange);
xticks(ax, ceil((xRange(1)-1e-12)/0.02)*0.02:0.02:xRange(2)+1e-12);
xtickformat(ax, '%.2f');
% Include every displayed raw observation, even in smoothing mode.
yTop = max(4, 2*ceil(max([y(:); plotCounts(:)])/2));
ylim(ax, [0 yTop]);
yticks(ax, 0:2:yTop);
ytickformat(ax, '%.1f');

% As in the original panel, the assembled figure supplies the labels
% and legend. The upper/right borders have no ticks.
set(ax, 'FontName','Arial', 'FontSize',11, 'LineWidth',0.75, ...
    'XColor','k', 'YColor','k', ...
    'TickDir','out', 'XMinorTick','off', 'YMinorTick','off');
box(ax, 'off');
grid(ax, 'off');
XL = xlim(ax);
YL = ylim(ax);
plot(ax, XL, [YL(2) YL(2)], 'k-', 'LineWidth',0.75, ...
    'HitTest','off', 'HandleVisibility','off');
plot(ax, [XL(2) XL(2)], YL, 'k-', 'LineWidth',0.75, ...
    'HitTest','off', 'HandleVisibility','off');
hold(ax, 'off');

fprintf('Source: %s\n', filename);
fprintf('Time interval: %.3f ps; displayed points: %d\n', dtPs, nnz(mask));
fprintf('Plot range: %.3f-%.3f ns; smoothing window: %.3f ps\n', ...
    xRange(1), xRange(2), smoothWindowPs);
fprintf('Maximum raw 5-/6-membered ring counts: %.2f / %.2f\n', ...
    max(y(:,1)), max(y(:,2)));
% Example vector export after inspecting the panel:
% exportgraphics(fig, 'Fig4b_revised.pdf', 'ContentType','vector');
end
