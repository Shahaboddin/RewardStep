function [C,timingfile,userdefined_trialholder] = RewardStep_userloop(~, TrialRecord)

% 1) Default outputs
C = [];
timingfile = 'RewardStep.m';
userdefined_trialholder = '';

% 2) Max trials (from timing file if available)
max_trials = 500;
if isfield(TrialRecord,'Editable') && isfield(TrialRecord.Editable,'max_trials_edit')
    max_trials = TrialRecord.Editable.max_trials_edit;
end

% 3) Stop after N trials
if TrialRecord.CurrentTrialNumber >= max_trials
    TrialRecord.NextBlock = -1;
    return;
end

% 4) Define positions (EDIT THESE TO MOVE TARGETS)
cx = 0;   cy = -13;   % center
rx = 7;   ry = -14;   % right
lx = -7;  ly = -14;   % left

all_button_locs = [ ...
    cx  cy; ...
    rx  ry; ...
    lx  ly];

button_locs = all_button_locs;
n_pos = size(button_locs,1);

% 5) Choose position: random, no immediate repeats
if TrialRecord.CurrentTrialNumber == 0
    last_idx_global = [];
else
    if isfield(TrialRecord.User,'last_idx_global')
        last_idx_global = TrialRecord.User.last_idx_global;
    else
        last_idx_global = [];
    end
end

if isempty(last_idx_global)
    idx_global = randi(n_pos);
else
    candidates = setdiff(1:n_pos, last_idx_global);
    if isempty(candidates), candidates = 1:n_pos; end
    idx_global = candidates(randi(numel(candidates)));
end

this_loc = button_locs(idx_global,:);   % [x y] in deg

% 6) Objects with different reward levels
% Map: 01 -> 1 pulse, 02 -> 2 pulses, 03 -> 3 pulses
image_names = { ...
    'obj01.png', ...  % low reward
    'obj02.png', ...  % medium
    'obj03.png'  ...  % high
    };
reward_pulses = [1 2 3];

% 7) Pick a random object for this trial
n_img   = numel(image_names);
img_idx = randi(n_img);
this_img = image_names{img_idx};
this_num_pulses = reward_pulses(img_idx);

% 8) Save for analysis (position and reward level)
TrialRecord.User.button_loc      = this_loc;
TrialRecord.User.last_idx_global = idx_global;
TrialRecord.User.all_button_locs = all_button_locs;
TrialRecord.User.image_index     = img_idx;
TrialRecord.User.num_pulses      = this_num_pulses;

% 9) Build TaskObjects:
normal_size    = 150;
highlight_size = round(1.4 * normal_size);

C = { ...
    'crc(2,[1 1 1],1,0,-17)', ...  % #1 white circle at center
    sprintf('pic(%s,%.1f,%.1f,%d,%d)', this_img, this_loc(1), this_loc(2), normal_size,    normal_size), ...    % #2 normal
    sprintf('pic(%s,%.1f,%.1f,%d,%d)', this_img, this_loc(1), this_loc(2), highlight_size, highlight_size) ... % #3 enlarged
    };
% TaskObject #1 = white circle (start target)
% TaskObject #2 = normal image
% TaskObject #3 = enlarged image

end
