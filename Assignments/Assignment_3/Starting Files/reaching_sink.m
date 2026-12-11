function reaching_sink(block)
% Level-2 MATLAB S-function; desktop Normal simulation, no code generation.
block.NumDialogPrms = 1; % Display period, initially the VR Sink's 0.1 s.
validateattributes(block.DialogPrm(1).Data, {'double'}, ...
    {'scalar','real','finite','positive'});
block.DialogPrmsTunable = {'Nontunable'};
block.NumInputPorts = 3;
block.NumOutputPorts = 0;
block.SetPreCompInpPortInfoToDynamic;
for k=1:3
    block.InputPort(k).Dimensions = 3;
    block.InputPort(k).DatatypeID = 0;
    block.InputPort(k).Complexity = 'Real';
    block.InputPort(k).DirectFeedthrough = true;
end
block.SampleTimes = [block.DialogPrm(1).Data 0];
block.SimStateCompliance = 'DisallowSimState';
block.RegBlockMethod('Start', @startView);
block.RegBlockMethod('Outputs', @updateView);
block.RegBlockMethod('Terminate', @stopView);
end

function startView(block)
old = get_param(block.BlockHandle,'UserData');
if isstruct(old), reaching_view('close',old); end
tag = ['reaching_' bdroot(getfullname(block.BlockHandle))];
h = reaching_view('create',tag);
set_param(block.BlockHandle,'UserData',h,'UserDataPersistent','off');
end

function updateView(block)
h = get_param(block.BlockHandle,'UserData');
if isstruct(h) && isfield(h,'fig')
    reaching_view('update',h,block.InputPort(1).Data, ...
        block.InputPort(2).Data,block.InputPort(3).Data);
end
end

function stopView(block)
h = get_param(block.BlockHandle,'UserData');
reaching_view('finish',h);
% Keep the final image for inspection; next Start deletes/replaces it.
end
