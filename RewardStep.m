showcursor('off');
hotkey('x', 'escape_screen(); assignin(''caller'',''continue_'',false);');

tracker = touch_;

% Sounds
snd_cor1 = AudioSound(null_);
snd_err1 = AudioSound(null_);
snd_cor1.List = 'load_waveform({''sin'', .1, 800})';
snd_err1.List = 'load_waveform({''sin'', .2, 200})';
sndscene_cor1 = create_scene(snd_cor1);
sndscene_err1 = create_scene(snd_err1);

% Editables
editable('fix_window','fix_wait','fix_hold','reward','iti','max_trials_edit');
fix_window      = 3;
fix_wait        = 5000;
fix_hold        = 200;
reward          = 160;   % ms per pulse (baseline)
iti             = 50;
max_trials_edit = 500;

BUTTON = 10;
REWARD = 90;
bhv_code(BUTTON,'Button',REWARD,'Reward');

% ---------- Scene 0: central white circle (TaskObject #1) ----------
fix_start = SingleTarget(tracker);
fix_start.Target    = 1;
fix_start.Threshold = fix_window;

fst_start = FreeThenHold(fix_start);
fst_start.WaitTime = fix_wait;
fst_start.HoldTime = 300;

scene_start = create_scene(fst_start, 1);

% ---------- Scene 1: acquire normal image (TaskObject #2) ----------
fix_acq = SingleTarget(tracker);
fix_acq.Target    = 2;
fix_acq.Threshold = fix_window;

wth_acq = WaitThenHold(fix_acq);
wth_acq.WaitTime = fix_wait;
wth_acq.HoldTime = 0;

scene_acq = create_scene(wth_acq, 2);

% ---------- Scene 2: enlarged image (TaskObject #3) with retries ----------
fix_hold2 = SingleTarget(tracker);
fix_hold2.Target    = 3;
fix_hold2.Threshold = fix_window;

fth_hold2 = FreeThenHold(fix_hold2);
fth_hold2.WaitTime = fix_wait;
fth_hold2.HoldTime = fix_hold;

scene_hold = create_scene(fth_hold2, 3);

% ---------- Run trial ----------
error_type = 0;
rt_touch   = NaN;

idle(500);

% Scene 0: start circle
run_scene(scene_start);
if ~fst_start.Success
    error_type = 1;
else
    % Scene 1: acquire normal image
    run_scene(scene_acq, BUTTON);
    rt_touch = wth_acq.RT;
    rt       = rt_touch;

    if ~wth_acq.Success
        if isnan(rt_touch) || rt_touch <= 0
            error_type = 1;
        else
            error_type = 3;
        end
    else
        % Scene 2: enlarged image with FreeThenHold (retries allowed)
        run_scene(scene_hold);

        if ~fth_hold2.Success
            error_type = 3;
        else
            error_type = 0;
        end
    end
end

% Reward / error
if error_type == 0
    run_scene(sndscene_cor1);

    % Pulsed reward: pulses depend on which object (01/02/03) was shown
    reward   = 100;   % ms per pulse (tune)
    base_pause_ms = 200;   % gap between pulses

    % Read number of pulses chosen in the userloop (1, 2, or 3)
    num_rew = TrialRecord.User.num_pulses;

    for k = 1:num_rew
        idle(150);  % small delay before each pulse
        goodmonkey(reward,'numreward',1,'eventmarker',REWARD);
        if k < num_rew
            idle(base_pause_ms);
        end
    end

else
    run_scene(sndscene_err1);
end

idle(iti);

trialerror(error_type);
bhv_variable('button_loc', TrialRecord.User.button_loc);
bhv_variable('touch_rt',   rt_touch);
bhv_variable('reward_ms',  reward);
bhv_variable('num_pulses', TrialRecord.User.num_pulses);
