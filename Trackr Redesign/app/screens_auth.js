/* Trackr — auth recovery & registration flow */
(function () {
  const ic = window.ic, UI = window.UI;
  const markSVG = window.markSVG, wordmark = window.wordmark;

  const steps = (n) => `<div class="auth-steps">${[0,1,2].map(i=>`<i class="${i<=n?'on':''}"></i>`).join('')}</div>`;

  /* ---------- FORGOT PASSWORD (request) ---------- */
  S_forgot();
  function S_forgot() {
    window.SCREENS.forgot = () => ({ bare:true, html:`
      <div class="screen-scroll noscroll auth">
        <div class="screen-pad">
          <button class="hb-back auth-back" data-nav="signin">${ic('arrowL',22)}</button>
          ${steps(0)}
          <div class="auth-icon">${ic('lock',26)}</div>
          <h1 class="t-display auth-title">Forgot password?</h1>
          <p class="t-body muted" style="margin:8px 0 26px">No worries. Enter the email on your account and we’ll send a 6-digit code to reset it.</p>
          <label class="lbl">Email</label>
          <div class="field-ic">${ic('mail',18)}<input class="field" value="emmanuel@email.com"></div>
          <button class="btn btn-amber btn-lg btn-block" data-nav="verify" style="margin-top:22px">Send reset code</button>
          <div class="auth-resend">Remembered it? <b data-nav="signin">Back to sign in</b></div>
        </div>
      </div>`});
  }

  /* ---------- VERIFY CODE (OTP) ---------- */
  window.SCREENS.verify = () => ({ bare:true, html:`
    <div class="screen-scroll noscroll auth">
      <div class="screen-pad">
        <button class="hb-back auth-back" data-nav="forgot">${ic('arrowL',22)}</button>
        ${steps(1)}
        <div class="auth-icon">${ic('mail',26)}</div>
        <h1 class="t-display auth-title">Check your email</h1>
        <p class="t-body muted" style="margin:8px 0 26px">We sent a 6-digit code to <b style="color:var(--text)">emmanuel@email.com</b>. Enter it below.</p>
        <div class="otp" data-otp data-otp-next="reset">
          ${[0,1,2,3,4,5].map(()=>`<input inputmode="numeric" maxlength="1">`).join('')}
        </div>
        <button class="btn btn-amber btn-lg btn-block" data-nav="reset" style="margin-top:24px">Verify code</button>
        <div class="auth-resend">Didn’t get it? <b>Resend in 0:28</b></div>
      </div>
    </div>`});

  /* ---------- RESET PASSWORD ---------- */
  window.SCREENS.reset = () => ({ bare:true, html:`
    <div class="screen-scroll noscroll auth">
      <div class="screen-pad">
        <button class="hb-back auth-back" data-nav="verify">${ic('arrowL',22)}</button>
        ${steps(2)}
        <div class="auth-icon">${ic('key',26)}</div>
        <h1 class="t-display auth-title">Set a new password</h1>
        <p class="t-body muted" style="margin:8px 0 24px">Make it strong — this also protects your engine immobilizer.</p>
        <label class="lbl">New password</label>
        <div class="field-ic">${ic('lock',18)}<input class="field" type="password" value="trackr2026"><button class="field-eye">${ic('eye',18)}</button></div>
        <label class="lbl" style="margin-top:14px">Confirm password</label>
        <div class="field-ic">${ic('lock',18)}<input class="field" type="password" value="trackr2026"></div>
        <div class="pwd-rules">
          <div class="pwd-rule ok"><span class="rc">${ic('check',12)}</span>At least 8 characters</div>
          <div class="pwd-rule ok"><span class="rc">${ic('check',12)}</span>One number</div>
          <div class="pwd-rule"><span class="rc">${ic('check',12)}</span>One symbol (recommended)</div>
        </div>
        <button class="btn btn-amber btn-lg btn-block" data-nav="reset_done" style="margin-top:22px">Reset password</button>
      </div>
    </div>`});

  /* ---------- RESET DONE ---------- */
  window.SCREENS.reset_done = () => ({ bare:true, html:`
    <div class="screen-pad confirm" data-theme-lock="dark">
      <div class="cf-center">
        <div class="cf-badge ok"><span class="cf-ring ok"></span>${ic('check',46)}</div>
        <h1 class="t-display cf-title">Password reset</h1>
        <p class="t-body muted cf-sub">You’re all set. Sign in with your new password to get back to protecting your fleet.</p>
      </div>
      <div class="cf-foot">
        <button class="btn btn-amber btn-lg btn-block" data-nav="fleet">Continue to app</button>
        <button class="btn btn-ghost btn-block" data-nav="signin" style="margin-top:10px">Back to sign in</button>
      </div>
    </div>`});

  /* ---------- REGISTER ---------- */
  window.SCREENS.register = () => ({ bare:true, html:`
    <div class="screen-scroll noscroll auth">
      <div class="screen-pad">
        <button class="hb-back auth-back" data-nav="signin">${ic('arrowL',22)}</button>
        <div class="auth-brand">${markSVG(46)} ${wordmark(18)}</div>
        <h1 class="t-display auth-title">Create your account</h1>
        <p class="t-body muted" style="margin:8px 0 24px">Free to join the guardian network. Add a tracker any time to unlock live control.</p>
        <label class="lbl">Full name</label>
        <div class="field-ic">${ic('user',18)}<input class="field" placeholder="Your name" value="Emmanuel A."></div>
        <label class="lbl" style="margin-top:14px">Email</label>
        <div class="field-ic">${ic('mail',18)}<input class="field" placeholder="you@email.com" value="emmanuel@email.com"></div>
        <label class="lbl" style="margin-top:14px">Phone</label>
        <div class="field-ic">${ic('phone',18)}<input class="field" placeholder="+234…" value="+234 803 555 0192"></div>
        <label class="lbl" style="margin-top:14px">Password</label>
        <div class="field-ic">${ic('lock',18)}<input class="field" type="password" value="trackr2026"><button class="field-eye">${ic('eye',18)}</button></div>
        <button class="btn btn-amber btn-lg btn-block" data-nav="verify_email" style="margin-top:22px">Create account</button>
        <div class="auth-foot t-body muted">Already have an account? <span class="amber" data-nav="signin">Sign in</span></div>
      </div>
    </div>`});

  /* ---------- VERIFY EMAIL ---------- */
  window.SCREENS.verify_email = () => ({ bare:true, html:`
    <div class="screen-scroll noscroll auth">
      <div class="screen-pad">
        <button class="hb-back auth-back" data-nav="register">${ic('arrowL',22)}</button>
        <div class="auth-icon">${ic('mail',26)}</div>
        <h1 class="t-display auth-title">Verify your email</h1>
        <p class="t-body muted" style="margin:8px 0 26px">Enter the 6-digit code we sent to <b style="color:var(--text)">emmanuel@email.com</b> to finish setting up.</p>
        <div class="otp" data-otp data-otp-next="fleet">
          ${[0,1,2,3,4,5].map(()=>`<input inputmode="numeric" maxlength="1">`).join('')}
        </div>
        <button class="btn btn-amber btn-lg btn-block" data-nav="fleet" style="margin-top:24px">Verify & continue</button>
        <div class="auth-resend">Didn’t get it? <b>Resend code</b></div>
      </div>
    </div>`});

  var S = window.SCREENS;
})();
