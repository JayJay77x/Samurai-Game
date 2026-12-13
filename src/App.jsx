import { useCallback, useEffect, useRef, useState } from 'react';
import {
  ArrowDown,
  ArrowLeft,
  ArrowRight,
  ArrowUp,
  ArrowUpRight,
  ChevronRight,
  CircleHelp,
  Clock3,
  Compass,
  Footprints,
  Gamepad2,
  Keyboard,
  Leaf,
  MessageCircle,
  RotateCcw,
  Sparkles,
  Swords,
  X,
} from 'lucide-react';
import { createWorld } from './game/World.js';
import { createGamepadPoller } from './game/gamepad.js';

const QUESTS = [
  { title: 'Find Renji in the dojo', detail: 'The wooden swords are already moving.', place: 'THE DOJO' },
  { title: 'Practice three clean cuts', detail: 'Watch Renji’s feet. Not the wooden blade.', place: 'THE DOJO' },
  { title: 'Find Hana by the garden pond', detail: 'She has a way of finding the things others miss.', place: 'THE GARDEN' },
  { title: 'Tell Chiyo what Hana noticed', detail: 'Your mother sees more than she lets on.', place: 'THE RESIDENCE' },
  { title: 'Meet Renji at the estate gate', detail: 'He’s trying not to look excited.', place: 'THE ESTATE GATE' },
  { title: 'Reach the old bridge', detail: 'The village road begins beyond the gate.', place: 'THE RIVER ROAD' },
  { title: 'The morning is yours', detail: 'Explore the estate, village, and riverbank.', place: 'HOSHINA VALLEY' },
];

const TARGETS = ['renji', 'renji', 'hana', 'chiyo', 'renji', 'bridge', null];

const EMPTY_KEYS = {
  forward: false,
  backward: false,
  left: false,
  right: false,
  run: false,
  lookLeft: false,
  lookRight: false,
  lookUp: false,
  lookDown: false,
};

function Crest({ size = 42 }) {
  return (
    <svg width={size} height={size} viewBox="0 0 48 48" fill="none" aria-hidden="true">
      <circle cx="24" cy="24" r="21.5" stroke="currentColor" strokeWidth="1.1" opacity=".68" />
      <circle cx="24" cy="24" r="17.3" stroke="currentColor" strokeWidth=".55" opacity=".28" />
      <path d="M24 10.7v26.6M13.6 16.1l20.8 15.8M34.4 16.1 13.6 31.9" stroke="currentColor" strokeWidth=".9" opacity=".78" />
      <path d="M24 15.2c-3.8 0-6.2 2.5-6.2 5.5 0 2.7 2.1 4.2 6.2 4.2s6.2-1.5 6.2-4.2c0-3-2.4-5.5-6.2-5.5Z" fill="currentColor" opacity=".86" />
      <path d="M24 26.3c-4.6 0-7.1 2.1-7.1 4.6 0 2.2 3 3.7 7.1 3.7s7.1-1.5 7.1-3.7c0-2.5-2.5-4.6-7.1-4.6Z" fill="currentColor" opacity=".38" />
      <circle cx="24" cy="23.8" r="2.1" fill="#1d2722" />
    </svg>
  );
}

function Intro({ onStart, inputMode }) {
  const beginRef = useRef(null);
  const isGamepad = inputMode === 'gamepad';

  useEffect(() => {
    beginRef.current?.focus();
  }, []);

  return (
    <section className="intro-screen" aria-label="Game introduction">
      <div className="intro-copy">
        <div className="intro-overline"><span /> A CINEMATIC ADVENTURE <span className="overline-dot">·</span> CHAPTER I</div>
        <div className="intro-title-lockup">
          <div className="intro-japanese" aria-hidden="true">嵐の前</div>
          <h1>Before the<br /><em>Storm</em></h1>
        </div>
        <div className="intro-rule"><span /></div>
        <p className="intro-deck">Hoshina Valley, Sengoku Japan.</p>
        <p className="intro-body">Haruto is ten. The morning is quiet, the courtyard is warm, and the world is still small enough to feel safe.</p>
        <button ref={beginRef} className="begin-button is-selected" onClick={onStart}>
          <span className="begin-icon"><ArrowRight size={17} strokeWidth={1.6} /></span>
          <span>Begin the morning</span>
          <span className="begin-meta">{isGamepad ? 'PRESS A' : 'ENTER / SPACE'}</span>
        </button>
        <div className="intro-note"><span className="note-line" /> A FAMILY STORY, BEFORE THE YEARS CHANGE</div>
      </div>
      <div className="intro-bottom-note">
        <span>01</span><i /> <span>HOSHINA ESTATE</span><i /> <span>EARLY SPRING · 1562</span>
      </div>
      <div className="intro-controls">
        {isGamepad ? (
          <>
            <span className="pad-cap">LS</span>
            <span>WALK</span>
            <span className="control-separator" />
            <span className="pad-cap">RS</span>
            <span>LOOK</span>
            <span className="control-separator" />
            <span className="pad-cap pad-btn">A</span>
            <span>BEGIN</span>
          </>
        ) : (
          <>
            <span className="key-cap">W</span><span className="key-cap">A</span><span className="key-cap">S</span><span className="key-cap">D</span>
            <span>WALK</span>
            <span className="control-separator" />
            <span className="key-cap">I</span><span className="key-cap">J</span><span className="key-cap">K</span><span className="key-cap">L</span>
            <span>LOOK</span>
            <span className="control-separator" />
            <span className="key-cap">ENTER</span>
            <span>BEGIN</span>
          </>
        )}
      </div>
    </section>
  );
}

function Header({ gameClock, onHelp, onRestart, started, inputMode, gamepadConnected }) {
  const isGamepad = inputMode === 'gamepad';
  return (
    <header className={`topbar ${started ? 'topbar-playing' : ''}`}>
      <div className="brand">
        <div className="brand-mark"><Crest size={36} /></div>
        <div className="brand-wordmark"><span>SAMURAI</span><small>A STORY OF BONDS</small></div>
      </div>
      <div className="chapter-label"><span className="chapter-dash" /> CHAPTER I <b>·</b> BEFORE THE STORM</div>
      <div className="topbar-right">
        <div
          className={`input-mode-pill ${isGamepad ? 'is-gamepad' : 'is-keyboard'}`}
          aria-live="polite"
          data-input-mode={inputMode}
          data-gamepad-connected={gamepadConnected ? 'true' : 'false'}
        >
          {isGamepad ? <Gamepad2 size={12} strokeWidth={1.7} /> : <Keyboard size={12} strokeWidth={1.7} />}
          <span>{isGamepad ? 'CONTROLLER' : 'KEYBOARD'}</span>
        </div>
        <div className="world-time"><Clock3 size={13} strokeWidth={1.5} /><span>{gameClock}</span><i /> <span className="time-season">EARLY SPRING</span></div>
        {started && (
          <>
            <button className="icon-button" aria-label="Show controls" title="Controls (H)" onClick={onHelp}><CircleHelp size={16} strokeWidth={1.6} /></button>
            <button className="icon-button" aria-label="Restart story" title="Restart story" onClick={onRestart}><RotateCcw size={15} strokeWidth={1.6} /></button>
          </>
        )}
      </div>
    </header>
  );
}

function QuestCard({ stage, strikeCount }) {
  const quest = QUESTS[stage];
  return (
    <aside className="quest-card" aria-live="polite">
      <div className="quest-card-top"><span className="quest-kicker">CURRENT THREAD</span><span className="quest-step">{stage === 6 ? '✓' : `0${Math.min(stage + 1, 6)}`} <i>/ 06</i></span></div>
      <div className="quest-divider"><span /></div>
      <div className="quest-place"><Compass size={12} strokeWidth={1.6} /> {quest.place}</div>
      <h2>{quest.title}</h2>
      <p>{quest.detail}</p>
      {stage === 1 && <div className="quest-progress"><span style={{ width: `${(strikeCount / 3) * 100}%` }} /></div>}
    </aside>
  );
}

function DialoguePanel({ dialogue, selectedIndex, onSelectIndex, onClose, inputMode }) {
  const choiceRefs = useRef([]);
  const isGamepad = inputMode === 'gamepad';

  useEffect(() => {
    if (!dialogue) return;
    choiceRefs.current[selectedIndex]?.focus();
  }, [dialogue, selectedIndex]);

  if (!dialogue) return null;

  const hasChoices = Boolean(dialogue.choices && dialogue.choices.length > 0);

  return (
    <div className="dialogue-dock" role="dialog" aria-modal="true" aria-label={`Conversation with ${dialogue.speaker}`}>
      <div className="dialogue-accent" />
      <div className="dialogue-head">
        <div className="speaker-seal"><Crest size={27} /></div>
        <div className="speaker-meta"><span>{dialogue.role}</span><strong>{dialogue.speaker}</strong></div>
        <button className="dialogue-close" onClick={onClose} aria-label="Close conversation"><X size={17} /></button>
      </div>
      <p className="dialogue-text">{dialogue.text}</p>
      <div className="dialogue-choices" role="listbox" aria-label="Dialogue choices">
        {hasChoices ? dialogue.choices.map((choice, index) => {
          const isSelected = index === selectedIndex;
          return (
            <button
              ref={(el) => { choiceRefs.current[index] = el; }}
              className={`dialogue-choice ${isSelected ? 'is-selected' : ''}`}
              key={`${choice.label}-${index}`}
              role="option"
              aria-selected={isSelected}
              onFocus={() => onSelectIndex(index)}
              onMouseEnter={() => onSelectIndex(index)}
              onClick={choice.onSelect}
            >
              <span className="choice-label">
                <span className="choice-badge">{isGamepad ? (isSelected ? 'A' : '·') : index + 1}</span>
                <span>{choice.label}</span>
              </span>
              <ArrowUpRight size={15} strokeWidth={1.5} />
            </button>
          );
        }) : (
          <button
            ref={(el) => { choiceRefs.current[0] = el; }}
            className={`dialogue-choice dialogue-continue ${selectedIndex === 0 ? 'is-selected' : ''}`}
            role="option"
            aria-selected={selectedIndex === 0}
            onClick={onClose}
          >
            <span className="choice-label">
              <span className="choice-badge">{isGamepad ? 'A' : '↵'}</span>
              <span>Continue</span>
            </span>
            <ChevronRight size={15} />
          </button>
        )}
      </div>
      <div className="menu-nav-hint">
        {isGamepad ? (
          <>
            <span className="pad-cap">D-PAD / LS</span><span>CHOOSE</span>
            <i />
            <span className="pad-cap pad-btn">A</span><span>CONFIRM</span>
            <i />
            <span className="pad-cap pad-btn">B</span><span>CLOSE</span>
          </>
        ) : (
          <>
            <span className="hint-key">↑</span><span className="hint-key">↓</span><span>CHOOSE</span>
            <i />
            <span className="hint-key hint-wide">ENTER</span><span>CONFIRM</span>
            <i />
            <span className="hint-key">ESC</span><span>CLOSE</span>
          </>
        )}
      </div>
    </div>
  );
}

function PauseMenu({ selectedIndex, onSelectIndex, onResume, onControls, onRestart, inputMode }) {
  const itemRefs = useRef([]);
  const isGamepad = inputMode === 'gamepad';

  useEffect(() => {
    itemRefs.current[selectedIndex]?.focus();
  }, [selectedIndex]);

  const items = [
    { label: 'Return to the valley', action: onResume, primary: true },
    { label: 'Controls & bindings', action: onControls, primary: false },
    { label: 'Begin the morning again', action: onRestart, primary: false },
  ];

  return (
    <div className="pause-screen" role="dialog" aria-modal="true" aria-label="Game paused">
      <div className="pause-card">
        <div className="pause-emblem"><Crest size={54} /></div>
        <span className="panel-kicker">THE VALLEY CAN WAIT</span>
        <h2>Take your time.</h2>
        <p>The morning will be here when you return.</p>
        <div className="pause-actions" role="menu">
          {items.map((item, index) => {
            const isSelected = index === selectedIndex;
            return (
              <button
                key={item.label}
                ref={(el) => { itemRefs.current[index] = el; }}
                role="menuitem"
                aria-current={isSelected ? 'true' : undefined}
                className={`pause-menu-item ${item.primary ? 'is-primary' : ''} ${isSelected ? 'is-selected' : ''}`}
                onFocus={() => onSelectIndex(index)}
                onMouseEnter={() => onSelectIndex(index)}
                onClick={item.action}
              >
                <span className="begin-icon"><ArrowRight size={15} /></span>
                <span>{item.label}</span>
              </button>
            );
          })}
        </div>
        <div className="menu-nav-hint pause-nav-hint">
          {isGamepad ? (
            <>
              <span className="pad-cap">D-PAD</span><span>SELECT</span>
              <i />
              <span className="pad-cap pad-btn">A</span><span>CONFIRM</span>
              <i />
              <span className="pad-cap pad-btn">B</span><span>RESUME</span>
            </>
          ) : (
            <>
              <span className="hint-key">↑</span><span className="hint-key">↓</span><span>SELECT</span>
              <i />
              <span className="hint-key hint-wide">ENTER</span><span>CONFIRM</span>
              <i />
              <span className="hint-key">ESC</span><span>RESUME</span>
            </>
          )}
        </div>
      </div>
    </div>
  );
}

function ControlsPanel({ onClose, inputMode, panelRef }) {
  const closeRef = useRef(null);
  const isGamepad = inputMode === 'gamepad';

  useEffect(() => {
    closeRef.current?.focus();
  }, []);

  const rows = [
    { action: 'Walk', detail: 'Move around the estate and valley', kb: 'WASD / Arrows', pad: 'LS / D-Pad' },
    { action: 'Look around', detail: 'Rotate and tilt the camera', kb: 'IJKL / Drag', pad: 'RS' },
    { action: 'Run', detail: 'Hold while moving', kb: 'SHIFT', pad: 'LB / RT' },
    { action: 'Interact / Confirm', detail: 'Speak, examine, or confirm menu', kb: 'E / ENTER', pad: 'A' },
    { action: 'Practice cut', detail: 'During Renji’s wooden sword lesson', kb: 'SPACE', pad: 'X / A' },
    { action: 'Recenter camera', detail: 'Align view behind Haruto', kb: 'C', pad: 'R3' },
    { action: 'Pause / Back', detail: 'Open pause menu or close dialog', kb: 'ESC / P', pad: 'MENU / B' },
    { action: 'Controls', detail: 'Toggle this reference', kb: 'H', pad: 'VIEW' },
  ];

  return (
    <div ref={panelRef} className="controls-panel" role="dialog" aria-modal="true" aria-label="Game controls">
      <button ref={closeRef} className="controls-close" onClick={onClose} aria-label="Close controls"><X size={16} /></button>
      <span className="panel-kicker">FIELD NOTES · KEYBOARD & CONTROLLER</span>
      <h3>Move at your own pace.</h3>
      <div className="control-columns-head">
        <span>ACTION</span>
        <span className={!isGamepad ? 'is-active-col' : ''}>KEYBOARD</span>
        <span className={isGamepad ? 'is-active-col' : ''}>CONTROLLER</span>
      </div>
      {rows.map((row) => (
        <div className="control-row control-row-dual" key={row.action}>
          <div className="control-row-label">
            <strong>{row.action}</strong>
            <small>{row.detail}</small>
          </div>
          <span className={`key-cap binding-pill ${!isGamepad ? 'is-active-binding' : ''}`}>{row.kb}</span>
          <span className={`pad-cap binding-pill ${isGamepad ? 'is-active-binding' : ''}`}>{row.pad}</span>
        </div>
      ))}
      <div className="menu-nav-hint controls-nav-hint">
        {isGamepad ? (
          <>
            <span className="pad-cap pad-btn">B</span><span>OR</span><span className="pad-cap">VIEW</span><span>TO CLOSE</span>
          </>
        ) : (
          <>
            <span className="hint-key">ESC</span><span>OR</span><span className="hint-key">H</span><span>TO CLOSE</span>
          </>
        )}
      </div>
    </div>
  );
}

function App() {
  const hostRef = useRef(null);
  const worldRef = useRef(null);
  const controlsPanelRef = useRef(null);
  const keysRef = useRef({ ...EMPTY_KEYS });
  const gamepadPollerRef = useRef(null);
  const startedRef = useRef(false);
  const dialogueRef = useRef(null);
  const dialogueIndexRef = useRef(0);
  const trainingRef = useRef(false);
  const pausedRef = useRef(false);
  const pauseIndexRef = useRef(0);
  const controlsOpenRef = useRef(false);
  const stageRef = useRef(0);
  const strikeRef = useRef(0);
  const nearbyRef = useRef(null);
  const inputModeRef = useRef('keyboard');
  const gamepadConnectedRef = useRef(false);
  const handlersRef = useRef({});
  const startedAtRef = useRef(0);

  const [started, setStarted] = useState(false);
  const [paused, setPaused] = useState(false);
  const [pauseIndex, setPauseIndex] = useState(0);
  const [dialogue, setDialogue] = useState(null);
  const [dialogueIndex, setDialogueIndex] = useState(0);
  const [nearby, setNearby] = useState(null);
  const [questStage, setQuestStage] = useState(0);
  const [training, setTraining] = useState(false);
  const [strikeCount, setStrikeCount] = useState(0);
  const [controlsOpen, setControlsOpen] = useState(false);
  const [toast, setToast] = useState(null);
  const [gameClock, setGameClock] = useState('06:40');
  const [toastKey, setToastKey] = useState(0);
  const [inputMode, setInputMode] = useState('keyboard');
  const [gamepadConnected, setGamepadConnected] = useState(false);

  const setActiveInputMode = useCallback((mode) => {
    if (inputModeRef.current !== mode) {
      inputModeRef.current = mode;
      setInputMode(mode);
    }
  }, []);

  const clearKeys = useCallback(() => {
    keysRef.current = { ...EMPTY_KEYS };
  }, []);

  useEffect(() => { startedRef.current = started; }, [started]);
  useEffect(() => {
    dialogueRef.current = dialogue;
    dialogueIndexRef.current = 0;
    setDialogueIndex(0);
  }, [dialogue]);
  useEffect(() => { dialogueIndexRef.current = dialogueIndex; }, [dialogueIndex]);
  useEffect(() => { trainingRef.current = training; }, [training]);
  useEffect(() => {
    pausedRef.current = paused;
    if (paused) {
      pauseIndexRef.current = 0;
      setPauseIndex(0);
    }
  }, [paused]);
  useEffect(() => { pauseIndexRef.current = pauseIndex; }, [pauseIndex]);
  useEffect(() => { controlsOpenRef.current = controlsOpen; }, [controlsOpen]);
  useEffect(() => { stageRef.current = questStage; }, [questStage]);
  useEffect(() => { strikeRef.current = strikeCount; }, [strikeCount]);
  useEffect(() => { nearbyRef.current = nearby; }, [nearby]);

  const showToast = useCallback((message, tone = 'normal') => {
    setToast({ message, tone });
    setToastKey((key) => key + 1);
  }, []);

  const say = useCallback((speaker, role, text, choices = []) => {
    setDialogue({ speaker, role, text, choices });
  }, []);

  const closeDialogue = useCallback(() => setDialogue(null), []);

  const advanceTo = useCallback((stage) => {
    setQuestStage(stage);
    if (stage === 4) worldRef.current?.setRenjiAtGate(true);
    if (stage === 5) worldRef.current?.setRenjiAtBridge(true);
    if (stage === 6) showToast('The morning opens into a whole valley.', 'complete');
  }, [showToast]);

  const startTraining = useCallback(() => {
    setStrikeCount(0);
    setTraining(true);
    worldRef.current?.setBokken(true);
    advanceTo(1);
    say('Renji', 'YOUR BROTHER', 'Three clean cuts. Not fast — clean. Watch where my weight goes before the blade moves.', [
      { label: 'I’m ready.', onSelect: () => setDialogue(null) },
    ]);
  }, [advanceTo, say]);

  const doStrike = useCallback(() => {
    if (!trainingRef.current || dialogueRef.current) return;
    worldRef.current?.startSwordSwing();
    const next = strikeRef.current + 1;
    strikeRef.current = next;
    setStrikeCount(next);
    if (next >= 3) {
      trainingRef.current = false;
      setTraining(false);
      worldRef.current?.setBokken(false);
      advanceTo(2);
      showToast('A little better. A little more yours.', 'complete');
      say('Renji', 'YOUR BROTHER', 'Better. You watched my feet that time. Don’t tell Father I said that — he’ll expect me to start charging for lessons.', [
        { label: 'You’d spend it all on dumplings.', onSelect: () => setDialogue(null) },
      ]);
    } else {
      showToast(next === 1 ? 'A clean first cut.' : 'Two of three. Find the rhythm.', 'normal');
    }
  }, [advanceTo, say, showToast]);

  const beginGame = useCallback(() => {
    clearKeys();
    startedAtRef.current = Date.now();
    setGameClock('06:40');
    setStarted(true);
    setPaused(false);
    setControlsOpen(false);
    showToast('The courtyard wakes with you.', 'normal');
  }, [clearKeys, showToast]);

  const restart = useCallback(() => {
    clearKeys();
    setStarted(false);
    setPaused(false);
    setControlsOpen(false);
    setDialogue(null);
    setQuestStage(0);
    setTraining(false);
    setStrikeCount(0);
    setNearby(null);
    setGameClock('06:40');
    startedRef.current = false;
    worldRef.current?.reset();
    worldRef.current?.setQuestTarget(null);
    showToast('A new morning begins.', 'normal');
  }, [clearKeys, showToast]);

  const handleInteract = useCallback((id) => {
    if (!id) return;
    const stage = stageRef.current;
    if (id === 'renji') {
      if (stage === 0) {
        say('Renji', 'YOUR BROTHER · FOURTEEN', 'You’re up. I was about to teach the sparrows the second form instead.', [
          { label: 'You were waiting for me.', onSelect: () => say('Renji', 'YOUR BROTHER · FOURTEEN', 'Only because you’re the one person I know who can make a whole morning out of tying a sash.', [
            { label: 'Show me the second form.', onSelect: startTraining },
          ]) },
          { label: 'I heard you from my room.', onSelect: () => say('Renji', 'YOUR BROTHER · FOURTEEN', 'Good. Then you already know the rhythm. Now let’s see if your feet do.', [
            { label: 'Show me the second form.', onSelect: startTraining },
          ]) },
        ]);
      } else if (stage === 1) {
        say('Renji', 'YOUR BROTHER', 'Feet first, Haru. The cut follows. Three times — and no rushing to make me look impressive.', [
          { label: inputModeRef.current === 'gamepad' ? 'Practice a cut  ·  X / A' : 'Practice a cut  ·  Space', onSelect: () => setDialogue(null) },
        ]);
      } else if (stage === 4) {
        say('Renji', 'YOUR BROTHER · AT THE GATE', 'I could give you a head start. But then you’d spend the rest of the week telling everyone you won.', [
          { label: 'Try me.', onSelect: () => {
            advanceTo(5);
            setDialogue(null);
            showToast('Renji bolts for the old bridge.', 'normal');
          } },
          { label: 'I’m saving my legs for breakfast.', onSelect: () => {
            advanceTo(5);
            setDialogue(null);
            showToast('Renji bolts for the old bridge anyway.', 'normal');
          } },
        ]);
      } else if (stage >= 5) {
        say('Renji', 'YOUR BROTHER', stage >= 6 ? 'You know, I let you win that race. I’m going to keep saying that until one of us is old.' : 'Last one to the bridge buys sesame cakes. You heard me.', [
          { label: 'I heard you.', onSelect: () => setDialogue(null) },
        ]);
      } else {
        say('Renji', 'YOUR BROTHER', 'Take the corner wide when you race through the yard. Hana left a basket right where you’ll trip over it.', [
          { label: 'I’ll watch my step.', onSelect: () => setDialogue(null) },
        ]);
      }
      return;
    }

    if (id === 'hana') {
      if (stage === 2) {
        say('Hana', 'YOUR LITTLE SISTER · EIGHT', 'I checked the little shrine before breakfast. The bell cord is tied in a different knot, and the mud underneath is still wet. Everyone was talking. Nobody looked.', [
          { label: 'You noticed all of that?', onSelect: () => {
            advanceTo(3);
            say('Hana', 'YOUR LITTLE SISTER · EIGHT', 'I notice when people are pretending nothing happened. Come on — let’s tell Mother before Renji tells her we broke something.', [
              { label: 'Let’s go together.', onSelect: () => setDialogue(null) },
            ]);
          } },
          { label: 'You shouldn’t investigate alone.', onSelect: () => {
            advanceTo(3);
            say('Hana', 'YOUR LITTLE SISTER · EIGHT', 'I wasn’t alone. I came to tell you. There’s a difference.', [
              { label: 'You’re right. Let’s tell Mother.', onSelect: () => setDialogue(null) },
            ]);
          } },
        ]);
      } else if (stage > 2) {
        say('Hana', 'YOUR LITTLE SISTER', 'I’m not following anyone. I’m just taking the long way to the garden. If you come too, that’s your idea.', [
          { label: 'Of course it is.', onSelect: () => setDialogue(null) },
        ]);
      } else {
        say('Hana', 'YOUR LITTLE SISTER · EIGHT', 'There’s a beetle carrying a petal twice its size. Come look — no, closer. It’s going to turn around any second.', [
          { label: 'Show me.', onSelect: () => setDialogue(null) },
        ]);
      }
      return;
    }

    if (id === 'chiyo') {
      if (stage === 3) {
        say('Chiyo', 'YOUR MOTHER', 'You both have that look — the one you get when you have something to say and are deciding who should say it first.', [
          { label: 'Hana found something at the shrine.', onSelect: () => {
            advanceTo(4);
            say('Chiyo', 'YOUR MOTHER', 'Thank you for bringing it to me. Keep this quiet for now. Your father is expecting a visitor, and I would rather know who is asking questions before they know what we’ve seen.', [
              { label: 'I understand.', onSelect: () => setDialogue(null) },
            ]);
          } },
        ]);
      } else {
        say('Chiyo', 'YOUR MOTHER', stage >= 4 ? 'A quiet word can be a kind of shelter. Remember that, Haruto. And don’t let the rice cool while you’re thinking about it.' : 'Your tea has gone cold. You were out in the yard with your thoughts again, weren’t you?', [
          { label: 'I’ll be there in a moment.', onSelect: () => setDialogue(null) },
        ]);
      }
      return;
    }

    if (id === 'masanori') {
      say('Masanori', 'YOUR FATHER · RETAINER TO THE LORD', 'The lord’s messenger is due before the week is out. Until then, your practice belongs to the courtyard. Your childhood belongs somewhere beyond it.', [
        { label: 'I’ll remember.', onSelect: () => setDialogue(null) },
      ]);
      return;
    }

    if (id === 'genzo') {
      say('Genzō', 'YOUR GRANDFATHER · RETIRED SAMURAI', 'There are two ways to hold a sword: by the handle, and by the life on the other end. One takes longer to learn.', [
        { label: 'I’ll keep thinking about that.', onSelect: () => setDialogue(null) },
      ]);
      return;
    }

    if (id === 'shrine') {
      if (stage < 3) {
        say('The little shrine', 'ESTATE GARDEN', 'A silk cord hangs below the bell. It has been retied in a smaller knot than the keeper’s broad, familiar hands would make.', [
          { label: 'Remember the knot.', onSelect: () => setDialogue(null) },
        ]);
      } else {
        say('The little shrine', 'ESTATE GARDEN', 'The bell is still. A fine thread of dew catches on the knot Hana noticed.', [
          { label: 'Leave it as it is.', onSelect: () => setDialogue(null) },
        ]);
      }
      return;
    }

    if (id === 'bridge') {
      if (stage === 5) {
        advanceTo(6);
        say('The old bridge', 'HOSHINA VALLEY', 'The boards give a soft complaint above the clear river. Renji is already on the far bank, looking entirely too pleased with himself. Somewhere ahead, the village is beginning to wake.', [
          { label: 'The morning is only beginning.', onSelect: () => setDialogue(null) },
        ]);
      } else {
        say('The old bridge', 'HOSHINA VALLEY', 'Water slips over the stones below. A path runs toward the village, and another follows the river into the trees.', [
          { label: 'Take a moment to listen.', onSelect: () => setDialogue(null) },
        ]);
      }
    }
  }, [advanceTo, say, showToast, startTraining]);

  const confirmDialogueChoice = useCallback((explicitIndex) => {
    const current = dialogueRef.current;
    if (!current) return;
    const choices = current.choices || [];
    if (choices.length === 0) {
      setDialogue(null);
      return;
    }
    const index = explicitIndex ?? dialogueIndexRef.current;
    const picked = choices[index] ?? choices[0];
    picked?.onSelect?.();
  }, []);

  const moveDialogueSelection = useCallback((delta) => {
    const current = dialogueRef.current;
    const count = current?.choices?.length || 1;
    if (count <= 1) return;
    setDialogueIndex((prev) => {
      const next = (prev + delta + count) % count;
      dialogueIndexRef.current = next;
      return next;
    });
  }, []);

  const movePauseSelection = useCallback((delta) => {
    const count = 3;
    setPauseIndex((prev) => {
      const next = (prev + delta + count) % count;
      pauseIndexRef.current = next;
      return next;
    });
  }, []);

  const confirmPauseSelection = useCallback(() => {
    const index = pauseIndexRef.current;
    if (index === 0) setPaused(false);
    else if (index === 1) setControlsOpen(true);
    else if (index === 2) restart();
  }, [restart]);

  useEffect(() => {
    handlersRef.current = {
      handleInteract,
      doStrike,
      beginGame,
      restart,
      confirmDialogueChoice,
      moveDialogueSelection,
      movePauseSelection,
      confirmPauseSelection,
      setActiveInputMode,
    };
  }, [
    handleInteract,
    doStrike,
    beginGame,
    restart,
    confirmDialogueChoice,
    moveDialogueSelection,
    movePauseSelection,
    confirmPauseSelection,
    setActiveInputMode,
  ]);

  useEffect(() => {
    const host = hostRef.current;
    if (!host) return undefined;
    const world = createWorld(host, { onNearby: setNearby });
    worldRef.current = world;
    gamepadPollerRef.current = createGamepadPoller();

    const onGamepadConnected = () => {
      gamepadConnectedRef.current = true;
      setGamepadConnected(true);
      handlersRef.current.setActiveInputMode?.('gamepad');
    };
    const onGamepadDisconnected = () => {
      const pads = typeof navigator.getGamepads === 'function' ? navigator.getGamepads() : [];
      const anyLeft = Array.from(pads || []).some((p) => p && p.connected);
      gamepadConnectedRef.current = anyLeft;
      setGamepadConnected(anyLeft);
    };
    window.addEventListener('gamepadconnected', onGamepadConnected);
    window.addEventListener('gamepaddisconnected', onGamepadDisconnected);

    let raf = 0;
    let previous = performance.now();
    const frame = (now) => {
      const dt = Math.min((now - previous) / 1000, 0.05);
      previous = now;

      const pad = gamepadPollerRef.current.poll(dt);
      if (pad.connected !== gamepadConnectedRef.current) {
        gamepadConnectedRef.current = pad.connected;
        setGamepadConnected(pad.connected);
      }
      if (pad.active) {
        handlersRef.current.setActiveInputMode?.('gamepad');
      }

      // Process edge-triggered gamepad actions by current UI state.
      if (pad.connected) {
        if (controlsOpenRef.current) {
          const scrollPanel = controlsPanelRef.current;
          if (scrollPanel) {
            const scrollAxis = Math.abs(pad.lookY) > 0.01 ? pad.lookY : -pad.moveY;
            if (Math.abs(scrollAxis) > 0.01) {
              scrollPanel.scrollTop += scrollAxis * 340 * dt;
            }
          }
          if (pad.pressed.cancel || pad.pressed.confirm || pad.pressed.controls || pad.pressed.pause) {
            setControlsOpen(false);
          }
        } else if (!startedRef.current) {
          if (pad.pressed.controls) {
            setControlsOpen(true);
          } else if (pad.pressed.confirm || pad.pressed.pause) {
            handlersRef.current.beginGame?.();
          }
        } else if (pausedRef.current) {
          if (pad.nav.up || pad.nav.left) handlersRef.current.movePauseSelection?.(-1);
          else if (pad.nav.down || pad.nav.right) handlersRef.current.movePauseSelection?.(1);
          if (pad.pressed.confirm) handlersRef.current.confirmPauseSelection?.();
          else if (pad.pressed.cancel || pad.pressed.pause) setPaused(false);
          else if (pad.pressed.controls) setControlsOpen(true);
        } else if (dialogueRef.current) {
          if (pad.nav.up || pad.nav.left) handlersRef.current.moveDialogueSelection?.(-1);
          else if (pad.nav.down || pad.nav.right) handlersRef.current.moveDialogueSelection?.(1);
          if (pad.pressed.confirm) handlersRef.current.confirmDialogueChoice?.();
          else if (pad.pressed.cancel) setDialogue(null);
        } else {
          if (pad.pressed.pause) {
            setPaused(true);
          } else if (pad.pressed.controls) {
            setControlsOpen(true);
          } else if (trainingRef.current && pad.pressed.strike) {
            handlersRef.current.doStrike?.();
          } else if (!trainingRef.current && pad.pressed.interact) {
            const id = worldRef.current?.interact();
            if (id) handlersRef.current.handleInteract?.(id);
          }
          if (pad.pressed.recenterCamera) {
            worldRef.current?.recenterCamera();
          }
        }
      }

      const kb = keysRef.current;
      const kbLookX = (kb.lookRight ? 1 : 0) - (kb.lookLeft ? 1 : 0);
      const kbLookY = (kb.lookDown ? 1 : 0) - (kb.lookUp ? 1 : 0);
      const lookX = Math.abs(pad.lookX) > 0.01 ? pad.lookX : kbLookX;
      const lookY = Math.abs(pad.lookY) > 0.01 ? pad.lookY : kbLookY;

      const cameraEnabled = startedRef.current && !dialogueRef.current && !pausedRef.current && !controlsOpenRef.current;
      const moveEnabled = cameraEnabled && !trainingRef.current;

      world.update(dt, {
        ...kb,
        moveX: pad.moveX,
        moveY: pad.moveY,
        lookX,
        lookY,
        run: kb.run || pad.run,
        enabled: moveEnabled,
        cameraEnabled,
        bokken: trainingRef.current,
      });
      raf = requestAnimationFrame(frame);
    };
    raf = requestAnimationFrame(frame);
    return () => {
      cancelAnimationFrame(raf);
      window.removeEventListener('gamepadconnected', onGamepadConnected);
      window.removeEventListener('gamepaddisconnected', onGamepadDisconnected);
      world.dispose();
      worldRef.current = null;
    };
  }, []);

  useEffect(() => {
    if (started) worldRef.current?.setQuestTarget(TARGETS[questStage]);
    else worldRef.current?.setQuestTarget(null);
  }, [started, questStage]);

  useEffect(() => {
    if (!started) return undefined;
    const interval = window.setInterval(() => {
      const minutes = Math.floor((Date.now() - startedAtRef.current) / 18000);
      const total = 6 * 60 + 40 + minutes;
      const hour = Math.floor(total / 60) % 12 || 12;
      const minute = total % 60;
      setGameClock(`${String(hour).padStart(2, '0')}:${String(minute).padStart(2, '0')}`);
    }, 1200);
    return () => window.clearInterval(interval);
  }, [started]);

  useEffect(() => {
    if (!toast) return undefined;
    const timeout = window.setTimeout(() => setToast(null), toast.tone === 'complete' ? 4300 : 2600);
    return () => window.clearTimeout(timeout);
  }, [toast, toastKey]);

  useEffect(() => {
    const keyMap = {
      KeyW: 'forward', ArrowUp: 'forward',
      KeyS: 'backward', ArrowDown: 'backward',
      KeyA: 'left', ArrowLeft: 'left',
      KeyD: 'right', ArrowRight: 'right',
      ShiftLeft: 'run', ShiftRight: 'run',
      KeyJ: 'lookLeft',
      KeyL: 'lookRight',
      KeyI: 'lookUp',
      KeyK: 'lookDown',
    };

    const onKeyDown = (event) => {
      handlersRef.current.setActiveInputMode?.('keyboard');

      // 1. Controls overlay open
      if (controlsOpenRef.current) {
        if (['ArrowUp', 'KeyW'].includes(event.code)) {
          event.preventDefault();
          if (controlsPanelRef.current) controlsPanelRef.current.scrollTop -= 48;
        } else if (['ArrowDown', 'KeyS'].includes(event.code)) {
          event.preventDefault();
          if (controlsPanelRef.current) controlsPanelRef.current.scrollTop += 48;
        } else if (['Escape', 'KeyH', 'Enter', 'Space', 'Backspace'].includes(event.code)) {
          event.preventDefault();
          if (!event.repeat) setControlsOpen(false);
        }
        return;
      }

      // 2. Intro screen
      if (!startedRef.current) {
        if (event.code === 'Enter' || event.code === 'Space') {
          event.preventDefault();
          if (!event.repeat) handlersRef.current.beginGame?.();
        } else if (event.code === 'KeyH') {
          event.preventDefault();
          if (!event.repeat) setControlsOpen(true);
        }
        return;
      }

      // 3. Pause menu
      if (pausedRef.current) {
        if (['ArrowUp', 'KeyW', 'ArrowLeft', 'KeyA'].includes(event.code)) {
          event.preventDefault();
          handlersRef.current.movePauseSelection?.(-1);
        } else if (['ArrowDown', 'KeyS', 'ArrowRight', 'KeyD'].includes(event.code)) {
          event.preventDefault();
          handlersRef.current.movePauseSelection?.(1);
        } else if (['Enter', 'Space', 'KeyE'].includes(event.code)) {
          event.preventDefault();
          if (!event.repeat) handlersRef.current.confirmPauseSelection?.();
        } else if (['Escape', 'KeyP', 'Backspace'].includes(event.code)) {
          event.preventDefault();
          if (!event.repeat) setPaused(false);
        } else if (event.code === 'KeyH') {
          event.preventDefault();
          if (!event.repeat) setControlsOpen(true);
        }
        return;
      }

      // 4. Dialogue panel
      if (dialogueRef.current) {
        if (['ArrowUp', 'KeyW', 'ArrowLeft', 'KeyA'].includes(event.code)) {
          event.preventDefault();
          handlersRef.current.moveDialogueSelection?.(-1);
        } else if (['ArrowDown', 'KeyS', 'ArrowRight', 'KeyD'].includes(event.code)) {
          event.preventDefault();
          handlersRef.current.moveDialogueSelection?.(1);
        } else if (['Enter', 'Space', 'KeyE'].includes(event.code)) {
          event.preventDefault();
          if (!event.repeat) handlersRef.current.confirmDialogueChoice?.();
        } else if (['Escape', 'Backspace'].includes(event.code)) {
          event.preventDefault();
          if (!event.repeat) setDialogue(null);
        } else if (event.code.startsWith('Digit')) {
          const digit = Number(event.code.slice(5));
          const choices = dialogueRef.current?.choices || [];
          if (digit >= 1 && digit <= choices.length) {
            event.preventDefault();
            if (!event.repeat) handlersRef.current.confirmDialogueChoice?.(digit - 1);
          }
        }
        return;
      }

      // 5. Active gameplay
      if (keyMap[event.code]) {
        keysRef.current[keyMap[event.code]] = true;
        event.preventDefault();
      }
      if ((event.code === 'Escape' || event.code === 'KeyP') && !event.repeat) {
        event.preventDefault();
        clearKeys();
        setPaused(true);
        return;
      }
      if (event.code === 'KeyH' && !event.repeat) {
        event.preventDefault();
        clearKeys();
        setControlsOpen(true);
        return;
      }
      if (event.code === 'KeyC' && !event.repeat) {
        event.preventDefault();
        worldRef.current?.recenterCamera();
        return;
      }
      if (trainingRef.current && ['Space', 'KeyE', 'Enter'].includes(event.code) && !event.repeat) {
        event.preventDefault();
        handlersRef.current.doStrike?.();
        return;
      }
      if (!trainingRef.current && (event.code === 'KeyE' || (event.code === 'Enter' && nearbyRef.current)) && !event.repeat) {
        event.preventDefault();
        const id = worldRef.current?.interact();
        if (id) {
          clearKeys();
          handlersRef.current.handleInteract?.(id);
        }
      }
    };

    const onKeyUp = (event) => {
      if (keyMap[event.code]) keysRef.current[keyMap[event.code]] = false;
    };

    const onBlur = () => clearKeys();

    window.addEventListener('keydown', onKeyDown);
    window.addEventListener('keyup', onKeyUp);
    window.addEventListener('blur', onBlur);
    return () => {
      window.removeEventListener('keydown', onKeyDown);
      window.removeEventListener('keyup', onKeyUp);
      window.removeEventListener('blur', onBlur);
    };
  }, [clearKeys]);

  const activeQuest = QUESTS[questStage];
  const isGamepad = inputMode === 'gamepad';
  const setVirtualKey = (key, value, event) => {
    event.preventDefault();
    keysRef.current[key] = value;
    if (value) event.currentTarget.setPointerCapture?.(event.pointerId);
  };

  return (
    <main className="game-shell">
      <div className="world-host" ref={hostRef} />
      <div className="world-grade" />
      <div className="world-grain" />
      <div className="world-vignette" />

      <Header
        gameClock={gameClock}
        started={started}
        inputMode={inputMode}
        gamepadConnected={gamepadConnected}
        onHelp={() => setControlsOpen(true)}
        onRestart={restart}
      />

      {!started && <Intro onStart={beginGame} inputMode={inputMode} />}

      {started && !paused && (
        <>
          <QuestCard stage={questStage} strikeCount={strikeCount} />
          <div className="character-status"><span className="status-dot" /><span>HARUTO</span><b>AGE 10</b></div>
          <div className="location-tag"><Leaf size={13} strokeWidth={1.5} /><span>{questStage < 5 ? 'HOSHINA ESTATE' : 'RIVER ROAD'}</span></div>
          <div className="controls-hint">
            {isGamepad ? (
              <>
                <span className="pad-cap">LS</span><span>MOVE</span><i />
                <span className="pad-cap">RS</span><span>LOOK</span><i />
                <span className="pad-cap">LB / RT</span><span>RUN</span><i />
                <span className="pad-cap pad-btn">A</span><span>INTERACT</span><i />
                <span className="pad-cap">MENU</span><span>PAUSE</span>
              </>
            ) : (
              <>
                <span className="hint-key">W</span><span className="hint-key">A</span><span className="hint-key">S</span><span className="hint-key">D</span><span>MOVE</span><i />
                <span className="hint-key">I</span><span className="hint-key">J</span><span className="hint-key">K</span><span className="hint-key">L</span><span>LOOK</span><i />
                <span className="hint-key hint-wide">SHIFT</span><span>RUN</span><i />
                <span className="hint-key">E</span><span>INTERACT</span><i />
                <span className="hint-key">P</span><span>PAUSE</span>
              </>
            )}
          </div>
          {nearby && !dialogue && !training && (
            <button className="interact-prompt" onClick={() => handleInteract(nearby.id)}>
              <span className={`interact-key ${isGamepad ? 'is-gamepad' : ''}`}>{isGamepad ? 'A' : 'E'}</span>
              <span className="interact-copy"><small>{nearby.type === 'person' ? 'A MOMENT WITH' : 'TAKE A CLOSER LOOK'}</small><strong>{nearby.label.replace('Talk to ', '')}</strong></span>
              <ArrowUpRight size={16} strokeWidth={1.5} />
            </button>
          )}
          {training && (
            <div className="training-card">
              <div className="training-topline"><Swords size={15} strokeWidth={1.5} /><span>RENJI’S LESSON</span><span className="training-count">0{strikeCount}<i> / 03</i></span></div>
              <h3>Watch the feet. Then the blade.</h3>
              <div className="strike-track"><span style={{ width: `${(strikeCount / 3) * 100}%` }} /></div>
              <button className="strike-button" onClick={doStrike}>
                <span className={isGamepad ? 'pad-cap pad-btn' : 'space-key'}>{isGamepad ? 'X / A' : 'SPACE'}</span> Practice a cut <ArrowRight size={14} />
              </button>
            </div>
          )}
          {!dialogue && !paused && !controlsOpen && !training && (
            <div className="touch-controls" aria-label="Touch movement controls">
              <div className="touch-dpad">
                <button className="pad-up" aria-label="Walk forward" onPointerDown={(event) => setVirtualKey('forward', true, event)} onPointerUp={(event) => setVirtualKey('forward', false, event)} onPointerCancel={(event) => setVirtualKey('forward', false, event)}><ArrowUp size={17} /></button>
                <button className="pad-left" aria-label="Walk left" onPointerDown={(event) => setVirtualKey('left', true, event)} onPointerUp={(event) => setVirtualKey('left', false, event)} onPointerCancel={(event) => setVirtualKey('left', false, event)}><ArrowLeft size={17} /></button>
                <button className="pad-right" aria-label="Walk right" onPointerDown={(event) => setVirtualKey('right', true, event)} onPointerUp={(event) => setVirtualKey('right', false, event)} onPointerCancel={(event) => setVirtualKey('right', false, event)}><ArrowRight size={17} /></button>
                <button className="pad-down" aria-label="Walk backward" onPointerDown={(event) => setVirtualKey('backward', true, event)} onPointerUp={(event) => setVirtualKey('backward', false, event)} onPointerCancel={(event) => setVirtualKey('backward', false, event)}><ArrowDown size={17} /></button>
              </div>
              <button className="touch-run" aria-label="Run" onPointerDown={(event) => setVirtualKey('run', true, event)} onPointerUp={(event) => setVirtualKey('run', false, event)} onPointerCancel={(event) => setVirtualKey('run', false, event)}>RUN</button>
            </div>
          )}
          <div className="camera-caption">
            {isGamepad ? (
              <><span className="pad-cap">RS</span> LOOK · <span className="pad-cap">R3</span> CENTER</>
            ) : (
              <><span className="hint-key">I</span><span className="hint-key">J</span><span className="hint-key">K</span><span className="hint-key">L</span> OR DRAG TO LOOK</>
            )}
          </div>
        </>
      )}

      {paused && started && (
        <PauseMenu
          selectedIndex={pauseIndex}
          onSelectIndex={setPauseIndex}
          onResume={() => setPaused(false)}
          onControls={() => setControlsOpen(true)}
          onRestart={restart}
          inputMode={inputMode}
        />
      )}

      {dialogue && (
        <DialoguePanel
          dialogue={dialogue}
          selectedIndex={dialogueIndex}
          onSelectIndex={setDialogueIndex}
          onClose={closeDialogue}
          inputMode={inputMode}
        />
      )}
      {controlsOpen && <ControlsPanel panelRef={controlsPanelRef} onClose={() => setControlsOpen(false)} inputMode={inputMode} />}

      {toast && started && !dialogue && (
        <div key={toastKey} className={`story-toast ${toast.tone === 'complete' ? 'toast-complete' : ''}`}>
          <span className="toast-icon">{toast.tone === 'complete' ? <Sparkles size={14} /> : <Footprints size={14} />}</span>
          <span>{toast.message}</span>
        </div>
      )}

      {started && (
        <footer className="world-footer footer-playing">
          <span className="footer-mark"><Crest size={23} /></span>
          <span>HOSHINA VALLEY</span><i />
          <span>{activeQuest.place}</span>
          <span className="footer-right">A STORY THAT REMEMBERS <span>·</span> 01</span>
        </footer>
      )}

      {started && !dialogue && !paused && !controlsOpen && !training && nearby && (
        <div className="accessibility-action" aria-hidden="true"><MessageCircle size={14} /></div>
      )}

      {started && !dialogue && !paused && !controlsOpen && !training && !nearby && questStage === 6 && (
        <div className="free-roam-note"><span className="free-roam-mark"><Sparkles size={13} /></span> No hurry. The valley is yours to explore.</div>
      )}
    </main>
  );
}

export default App;
