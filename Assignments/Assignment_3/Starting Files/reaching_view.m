function varargout = reaching_view(action, varargin)
% REACHING_VIEW Lightweight XY projection of the original VRML scene.
% Graphics state belongs to a single S-function instance, never to globals.
switch action
    case 'create'
        tag = varargin{1};
        delete(findall(groot, 'Type', 'figure', 'Tag', tag));
        h.fig = figure('Name', 'Reaching - MATLAB 2D', 'NumberTitle', 'off', ...
            'Tag', tag, 'Color', 'k', 'MenuBar', 'none', 'ToolBar', 'none', ...
            'Units', 'pixels', 'Position', [100 100 680 680], 'Resize', 'off');
        % VRML Viewpoint: z=500, fieldOfView=0.06, looking along -Z.
        lim = 500*tan(0.06/2);
        h.ax = axes('Parent', h.fig, 'Position', [.05 .05 .9 .9], ...
            'Color', 'k', 'XLim', [-lim lim], 'YLim', [-lim lim], ...
            'DataAspectRatio', [1 1 1], 'Visible', 'off', 'YDir', 'normal');
        a = linspace(0, 2*pi, 65);
        h.unit = [cos(a); sin(a)];
        h.target = patch(h.ax, h.unit(1,:), h.unit(2,:)-10, [.4 1 .2], ...
            'EdgeColor', 'none');
        h.cursor = patch(h.ax, .5*h.unit(1,:), .5*h.unit(2,:), 'w', ...
            'EdgeColor', 'none');
        drawnow;
        varargout{1} = h;
    case 'update'
        h = varargin{1};
        % A closed window stays closed until the next simulation start.
        if ~isgraphics(h.fig) || ~isgraphics(h.target) || ~isgraphics(h.cursor)
            return
        end
        t = double(varargin{2}(:));
        rgb = double(varargin{3}(:));
        c = double(varargin{4}(:));
        if any(~isfinite([t; rgb; c])) || t(3)>=500 || c(3)>=500
            return
        end
        st = 500/(500-t(3)); sc = 500/(500-c(3));
        % World radii from VRML: target=100*.01, cursor=100*.005.
        set(h.target, 'XData', st*(t(1)+h.unit(1,:)), ...
            'YData', st*(t(2)+h.unit(2,:)), ...
            'FaceColor', min(1,max(0,rgb.')));
        set(h.cursor, 'XData', sc*(c(1)+.5*h.unit(1,:)), ...
            'YData', sc*(c(2)+.5*h.unit(2,:)));
        % Processes close/stop events, with rendering throttled by MATLAB.
        drawnow limitrate;
    case 'finish'
        h = varargin{1};
        if isstruct(h) && isfield(h,'fig') && isgraphics(h.fig)
            set(h.fig, 'Name', 'Reaching - stopped (close or run again)');
        end
    case 'close'
        h = varargin{1};
        if isstruct(h) && isfield(h,'fig') && isgraphics(h.fig)
            delete(h.fig);
        end
    otherwise
        error('reaching:Action', 'Unknown viewer action: %s', action);
end
end
