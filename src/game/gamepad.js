export const GAMEPAD_BUTTON = {
  A: 0,
  B: 1,
  X: 2,
  Y: 3,
  LB: 4,
  RB: 5,
  LT: 6,
  RT: 7,
  VIEW: 8,
  MENU: 9,
  L3: 10,
  R3: 11,
  DPAD_UP: 12,
  DPAD_DOWN: 13,
  DPAD_LEFT: 14,
  DPAD_RIGHT: 15,
};

const STICK_DEADZONE = 0.18;
const NAV_AXIS_THRESHOLD = 0.55;
const NAV_REPEAT_INITIAL = 0.32;
const NAV_REPEAT_INTERVAL = 0.16;

function applyRadialDeadzone(x, y, deadzone = STICK_DEADZONE) {
  const mag = Math.hypot(x, y);
  if (mag <= deadzone) return { x: 0, y: 0 };
  const scaled = Math.min(1, (mag - deadzone) / (1 - deadzone));
  return {
    x: (x / mag) * scaled,
    y: (y / mag) * scaled,
  };
}

function isButtonPressed(button) {
  if (!button) return false;
  if (typeof button === 'number') return button > 0.5;
  return Boolean(button.pressed || button.value > 0.5);
}

const EMPTY_PRESSED = {
  confirm: false,
  cancel: false,
  interact: false,
  strike: false,
  pause: false,
  controls: false,
  recenterCamera: false,
};

const EMPTY_NAV = {
  up: false,
  down: false,
  left: false,
  right: false,
};

export function createGamepadPoller() {
  let prevButtons = [];
  let prevNavStep = 0;
  let navTimer = 0;

  return {
    poll(dt = 0.016) {
      const pads = typeof navigator !== 'undefined' && typeof navigator.getGamepads === 'function'
        ? navigator.getGamepads()
        : null;
      let pad = null;
      if (pads) {
        for (let i = 0; i < pads.length; i += 1) {
          if (pads[i] && pads[i].connected) {
            pad = pads[i];
            break;
          }
        }
      }

      if (!pad) {
        prevButtons = [];
        prevNavStep = 0;
        navTimer = 0;
        return {
          connected: false,
          active: false,
          id: null,
          moveX: 0,
          moveY: 0,
          lookX: 0,
          lookY: 0,
          run: false,
          pressed: EMPTY_PRESSED,
          nav: EMPTY_NAV,
        };
      }

      const buttons = pad.buttons || [];
      const axes = pad.axes || [];
      const curButtons = new Array(Math.max(16, buttons.length));
      let anyButtonHeld = false;

      for (let i = 0; i < curButtons.length; i += 1) {
        const down = isButtonPressed(buttons[i]);
        curButtons[i] = down;
        if (down) anyButtonHeld = true;
      }

      const justPressed = (index) => Boolean(curButtons[index] && !prevButtons[index]);

      const leftStick = applyRadialDeadzone(axes[0] || 0, axes[1] || 0);
      const rightStick = applyRadialDeadzone(axes[2] || 0, axes[3] || 0);

      const dpadX = (curButtons[GAMEPAD_BUTTON.DPAD_RIGHT] ? 1 : 0) - (curButtons[GAMEPAD_BUTTON.DPAD_LEFT] ? 1 : 0);
      const dpadY = (curButtons[GAMEPAD_BUTTON.DPAD_UP] ? 1 : 0) - (curButtons[GAMEPAD_BUTTON.DPAD_DOWN] ? 1 : 0);

      // Left stick takes priority when deflected; otherwise fall back to D-pad.
      const moveX = Math.hypot(leftStick.x, leftStick.y) > 0 ? leftStick.x : dpadX;
      const moveY = Math.hypot(leftStick.x, leftStick.y) > 0 ? -leftStick.y : dpadY;

      const lookX = rightStick.x;
      const lookY = rightStick.y;

      const run = Boolean(
        curButtons[GAMEPAD_BUTTON.LB]
        || curButtons[GAMEPAD_BUTTON.LT]
        || curButtons[GAMEPAD_BUTTON.RT]
        || curButtons[GAMEPAD_BUTTON.L3],
      );

      const stickX = axes[0] || 0;
      const stickY = axes[1] || 0;
      let rawNavStep = 0;
      if (dpadY !== 0) rawNavStep = dpadY > 0 ? -1 : 1;
      else if (dpadX !== 0) rawNavStep = dpadX < 0 ? -1 : 1;
      else if (Math.abs(stickY) >= Math.abs(stickX) && Math.abs(stickY) > NAV_AXIS_THRESHOLD) {
        rawNavStep = stickY < 0 ? -1 : 1;
      } else if (Math.abs(stickX) > NAV_AXIS_THRESHOLD) {
        rawNavStep = stickX < 0 ? -1 : 1;
      }

      let emittedStep = 0;
      if (rawNavStep !== 0) {
        if (rawNavStep !== prevNavStep) {
          emittedStep = rawNavStep;
          navTimer = NAV_REPEAT_INITIAL;
        } else {
          navTimer -= dt;
          if (navTimer <= 0) {
            emittedStep = rawNavStep;
            navTimer = NAV_REPEAT_INTERVAL;
          }
        }
      } else {
        navTimer = 0;
      }
      prevNavStep = rawNavStep;

      const nav = {
        up: emittedStep === -1,
        down: emittedStep === 1,
        left: false,
        right: false,
      };

      const pressed = {
        confirm: justPressed(GAMEPAD_BUTTON.A),
        cancel: justPressed(GAMEPAD_BUTTON.B),
        interact: justPressed(GAMEPAD_BUTTON.A) || justPressed(GAMEPAD_BUTTON.X),
        strike: justPressed(GAMEPAD_BUTTON.X) || justPressed(GAMEPAD_BUTTON.A) || justPressed(GAMEPAD_BUTTON.RB),
        pause: justPressed(GAMEPAD_BUTTON.MENU),
        controls: justPressed(GAMEPAD_BUTTON.VIEW),
        recenterCamera: justPressed(GAMEPAD_BUTTON.R3),
      };

      const active = anyButtonHeld
        || Math.hypot(leftStick.x, leftStick.y) > 0
        || Math.hypot(rightStick.x, rightStick.y) > 0;

      prevButtons = curButtons;

      return {
        connected: true,
        active,
        id: pad.id || 'Controller',
        moveX,
        moveY,
        lookX,
        lookY,
        run,
        pressed,
        nav,
      };
    },
  };
}
