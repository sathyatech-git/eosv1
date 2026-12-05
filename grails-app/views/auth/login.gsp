<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1"/>
    <title>Login | Esevai</title>
    <link rel="preconnect" href="https://fonts.googleapis.com"/>
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin/>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&family=Plus+Jakarta+Sans:wght@600;700;800&display=swap" rel="stylesheet"/>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css"/>
    <style>
        :root {
            --font-sans: 'Inter', 'Segoe UI', system-ui, -apple-system, Roboto, sans-serif;
            --font-display: 'Plus Jakarta Sans', 'Inter', 'Segoe UI', system-ui, sans-serif;
            --navy-950: #071e49;
            --navy-900: #0b2e6b;
            --blue-600: #1254c4;
            --blue-700: #0d43a3;
            --orange-500: #f97316;
            --sky-bg: #eef4fc;
            --sky-soft: #dcebff;
            --slate-100: #f1f5f9;
            --slate-200: #dbe6f5;
            --slate-400: #94a3b8;
            --slate-500: #64748b;
            --slate-600: #475569;
            --ease-fluid: cubic-bezier(0.22, 1, 0.36, 1);
        }
        * { box-sizing: border-box; }
        body {
            margin: 0;
            padding: 24px 18px;
            font-family: var(--font-sans);
            -webkit-font-smoothing: antialiased;
            background: radial-gradient(circle at 12% 18%, rgba(18, 84, 196, 0.16) 0%, transparent 45%),
                        radial-gradient(circle at 88% 82%, rgba(249, 115, 22, 0.1) 0%, transparent 46%),
                        linear-gradient(135deg, #eef4fc 0%, #dcebff 100%);
            min-height: 100vh;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            color: var(--navy-900);
        }

        input, button, select, textarea { font-family: var(--font-sans); }
        h1, h2, h3 { font-family: var(--font-display); letter-spacing: -0.02em; }

        .auth-shell {
            width: 100%;
            max-width: 940px;
            background: #ffffff;
            border: 1px solid var(--slate-200);
            border-radius: 22px;
            box-shadow: 0 24px 55px -16px rgba(11, 46, 107, 0.22);
            display: grid;
            grid-template-columns: 0.92fr 1.08fr;
            overflow: hidden;
            animation: cardReveal 0.4s var(--ease-fluid);
        }
        @keyframes cardReveal {
            from { opacity: 0; transform: translateY(12px); }
            to { opacity: 1; transform: translateY(0); }
        }

        .auth-aside {
            background: linear-gradient(180deg, #0b2e6b 0%, #071e49 100%);
            color: #ffffff;
            padding: 36px 30px;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
        }
        .aside-brand {
            display: flex;
            align-items: center;
            gap: 12px;
            background: #ffffff;
            color: var(--navy-900);
            padding: 12px 14px;
            border-radius: 14px;
            margin-bottom: 24px;
            box-shadow: 0 8px 20px -8px rgba(0, 0, 0, 0.35);
        }
        .brand-logo { width: 40px; height: 40px; flex-shrink: 0; }
        .aside-brand h2 { margin: 0; font-size: 20px; font-weight: 800; color: var(--navy-900); line-height: 1; }
        .aside-brand span { display: block; font-size: 11px; color: var(--slate-600); font-weight: 600; margin-top: 3px; }

        .aside-tagline {
            display: inline-block;
            font-size: 12px;
            font-weight: 600;
            font-style: italic;
            color: #93c5fd;
            margin-bottom: 10px;
        }
        .auth-aside h3 { margin: 0 0 10px 0; font-size: 22px; font-weight: 800; line-height: 1.25; }
        .auth-aside p.aside-copy { margin: 0 0 22px 0; font-size: 13.5px; color: #dbeafe; line-height: 1.6; }

        .aside-feature {
            display: flex;
            align-items: flex-start;
            gap: 12px;
            padding: 12px 14px;
            border-radius: 12px;
            background: rgba(255, 255, 255, 0.08);
            border: 1px solid rgba(255, 255, 255, 0.14);
            margin-bottom: 10px;
        }
        .aside-feature i {
            font-size: 17px;
            color: #ffffff;
            background: #1358c8;
            width: 34px;
            height: 34px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            flex-shrink: 0;
        }
        .aside-feature strong { display: block; font-size: 13px; font-weight: 700; color: #ffffff; margin-bottom: 2px; }
        .aside-feature span { font-size: 12px; color: #dbeafe; line-height: 1.45; display: block; }

        .aside-footer {
            margin-top: 22px;
            padding-top: 14px;
            border-top: 1px solid rgba(255, 255, 255, 0.15);
            font-size: 12px;
            color: #bfdbfe;
            display: flex;
            justify-content: space-between;
            gap: 8px;
        }

        .login-main {
            padding: 36px 40px;
            display: flex;
            flex-direction: column;
            justify-content: center;
            background: #ffffff;
        }
        .top-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 24px;
        }
        .back-link {
            display: inline-flex;
            align-items: center;
            gap: 7px;
            font-size: 13px;
            font-weight: 600;
            color: var(--navy-900);
            text-decoration: none;
            padding: 6px 13px;
            border-radius: 999px;
            background: var(--sky-bg);
            border: 1px solid var(--slate-200);
            transition: all 0.2s;
        }
        .back-link:hover { border-color: var(--blue-600); color: var(--blue-600); }
        .portal-pill {
            font-size: 11.5px;
            font-weight: 700;
            color: var(--blue-600);
            background: var(--sky-bg);
            border: 1px solid #cfe0f7;
            padding: 5px 11px;
            border-radius: 999px;
        }
        .brand-header { margin-bottom: 22px; }
        .brand-header h1 { margin: 0 0 6px 0; font-size: 25px; font-weight: 800; color: var(--navy-900); }
        .brand-header p { margin: 0; font-size: 14px; color: var(--slate-500); }

        .alert-box {
            padding: 12px 14px;
            border-radius: 12px;
            font-size: 13px;
            font-weight: 500;
            margin-bottom: 18px;
            display: flex;
            align-items: flex-start;
            gap: 9px;
            line-height: 1.45;
        }
        .alert-error { background: #fef2f2; color: #b91c1c; border: 1px solid #fecaca; }
        .alert-success { background: #f0fdf4; color: #15803d; border: 1px solid #bbf7d0; }

        .form-group { margin-bottom: 18px; }
        .form-group label { display: block; font-size: 13px; font-weight: 600; margin-bottom: 7px; color: var(--navy-900); }
        .input-wrap { position: relative; }
        .input-wrap i.prefix {
            position: absolute;
            left: 15px;
            top: 50%;
            transform: translateY(-50%);
            color: var(--slate-400);
            font-size: 16px;
            pointer-events: none;
        }
        .input-wrap i.toggle-pass {
            position: absolute;
            right: 15px;
            top: 50%;
            transform: translateY(-50%);
            color: var(--slate-400);
            font-size: 16px;
            cursor: pointer;
        }
        .input-wrap i.toggle-pass:hover { color: var(--blue-600); }
        .input-wrap input {
            width: 100%;
            height: 46px;
            padding: 10px 42px 10px 43px;
            border: 1.5px solid var(--slate-200);
            border-radius: 10px;
            font-family: var(--font-sans);
            font-size: 14px;
            color: var(--navy-900);
            background: #f8fbff;
            outline: none;
            transition: all 0.2s;
        }
        .input-wrap input::placeholder {
            font-family: var(--font-sans);
            font-size: 13.5px;
            font-weight: 400;
            color: var(--slate-400);
            opacity: 1;
        }
        .input-wrap input:focus {
            background: #ffffff;
            border-color: var(--blue-600);
            box-shadow: 0 0 0 4px rgba(18, 84, 196, 0.12);
        }
        .input-wrap:focus-within i.prefix { color: var(--blue-600); }
        .input-wrap input.is-invalid {
            border-color: #dc2626;
            background: #fffafa;
            box-shadow: 0 0 0 3px rgba(220, 38, 38, 0.1);
        }
        .input-wrap.has-error i.prefix { color: #dc2626; }
        .field-warning {
            display: none;
            align-items: center;
            gap: 5px;
            margin-top: 5px;
            color: #dc2626;
            font-size: 11.5px;
            font-weight: 600;
            line-height: 1.3;
            animation: warnSlide 0.2s var(--ease-fluid);
        }
        .field-warning.show { display: flex; }
        .field-warning i { font-size: 13px; flex-shrink: 0; }
        @keyframes warnSlide {
            from { opacity: 0; transform: translateY(-4px); }
            to { opacity: 1; transform: translateY(0); }
        }

        .options-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            font-size: 13px;
            margin-bottom: 22px;
            color: var(--slate-600);
        }
        .options-row a { color: var(--blue-600); text-decoration: none; font-weight: 600; }
        .options-row a:hover { text-decoration: underline; }

        .btn-submit {
            width: 100%;
            height: 48px;
            background: linear-gradient(135deg, #165bc9, #0b2e6b);
            color: #ffffff;
            border: none;
            border-radius: 10px;
            font-size: 15px;
            font-weight: 700;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
            box-shadow: 0 10px 22px -8px rgba(11, 46, 107, 0.55);
            transition: all 0.2s;
        }
        .btn-submit:hover { filter: brightness(1.06); transform: translateY(-1px); }

        .bottom-link {
            text-align: center;
            margin-top: 22px;
            padding-top: 18px;
            border-top: 1px solid var(--slate-100);
            font-size: 13.5px;
            color: var(--slate-600);
        }
        .bottom-link a { color: var(--blue-600); text-decoration: none; font-weight: 700; }
        .bottom-link a:hover { text-decoration: underline; }

        @media (max-width: 820px) {
            .auth-shell { grid-template-columns: 1fr; max-width: 460px; }
            .auth-aside { display: none; }
            .login-main { padding: 30px 26px; }
        }
    </style>
</head>
<body>

<div class="auth-shell">
    <aside class="auth-aside">
        <div>
            <div class="aside-brand">
                <svg class="brand-logo" viewBox="0 0 64 64" fill="none" aria-hidden="true">
                    <path d="M12 34C12 20 22 10 34 10C43 10 50 15 53 23" stroke="#f97316" stroke-width="5.5" stroke-linecap="round"/>
                    <path d="M52 30C52 44 42 54 30 54C21 54 14 49 11 41" stroke="#1254c4" stroke-width="5.5" stroke-linecap="round"/>
                    <circle cx="25" cy="24" r="4.5" fill="#f97316"/>
                    <circle cx="39" cy="24" r="4.5" fill="#0b2e6b"/>
                    <path d="M18 39C19 33 23 30 26 30C29 30 31 32 32 34C33 32 35 30 38 30C41 30 45 33 46 39" stroke="#0b2e6b" stroke-width="4" stroke-linecap="round"/>
                </svg>
                <div>
                    <h2>Esevai</h2>
                    <span>Online Services Management System</span>
                </div>
            </div>

            <span class="aside-tagline">Access &bull; Apply &bull; Track &bull; Get Service</span>
            <h3>Sign in to your Center &amp; Operator Dashboard</h3>
            <p class="aside-copy">
                Manage citizen service requests, track application progress, and oversee E-Sevai Maiyam operations in one unified workspace.
            </p>

            <div class="aside-feature">
                <i class="bi bi-speedometer2"></i>
                <div>
                    <strong>Instant Dashboard Access</strong>
                    <span>Direct sign-in for Admin, Shop Owner, and Staff accounts.</span>
                </div>
            </div>
            <div class="aside-feature">
                <i class="bi bi-shield-lock"></i>
                <div>
                    <strong>Fast. Secure. Convenient.</strong>
                    <span>PBKDF2-encrypted authentication with session timeout protection.</span>
                </div>
            </div>
        </div>

        <div class="aside-footer">
            <span>Helpline: 1800-123-4567</span>
            <span>&copy; ${new java.text.SimpleDateFormat('yyyy').format(new Date())} Esevai</span>
        </div>
    </aside>

    <main class="login-main">
        <div class="top-row">
            <a href="${createLink(uri: '/')}" class="back-link">
                <i class="bi bi-arrow-left"></i> Back to Home
            </a>
            <span class="portal-pill">Portal Sign In</span>
        </div>

        <div class="brand-header">
            <h1>Welcome Back</h1>
            <p>Enter your credentials to open your Esevai dashboard</p>
        </div>

        <g:if test="${flash.error}">
            <div class="alert-box alert-error">
                <i class="bi bi-exclamation-triangle-fill"></i>
                <span>${flash.error}</span>
            </div>
        </g:if>
        <g:if test="${flash.message}">
            <div class="alert-box alert-success">
                <i class="bi bi-check-circle-fill"></i>
                <span>${flash.message}</span>
            </div>
        </g:if>

        <form action="${createLink(controller: 'auth', action: 'authenticate')}" method="POST" id="loginForm" novalidate>
            <g:if test="${params.timeout == 'inactivity'}">
                <input type="hidden" name="fromInactivity" value="true"/>
                <input type="hidden" name="timeoutUid" value="${params.uid ?: ''}"/>
            </g:if>

            <div class="form-group">
                <label>Username or Email <span style="color: #dc2626;">*</span></label>
                <div class="input-wrap" id="wrapIdentifier">
                    <i class="bi bi-person prefix"></i>
                    <input type="text" id="loginIdentifierField" name="identifier" value="${params.user ?: ''}" placeholder="Enter username or email" required autofocus autocomplete="username"/>
                </div>
                <div class="field-warning" id="warnIdentifier" role="alert">
                    <i class="bi bi-exclamation-triangle-fill"></i>
                    <span>Please enter your username or email.</span>
                </div>
            </div>

            <div class="form-group">
                <label>Password <span style="color: #dc2626;">*</span></label>
                <div class="input-wrap" id="wrapPassword">
                    <i class="bi bi-lock prefix"></i>
                    <input type="password" id="loginPasswordField" name="password" placeholder="Enter password" required autocomplete="current-password"/>
                    <i class="bi bi-eye toggle-pass" id="loginToggleBtn" onclick="togglePassword('loginPasswordField', 'loginToggleBtn')"></i>
                </div>
                <div class="field-warning" id="warnPassword" role="alert">
                    <i class="bi bi-exclamation-triangle-fill"></i>
                    <span>Please enter your password.</span>
                </div>
            </div>

            <div class="options-row">
                <label style="display: flex; align-items: center; gap: 7px; cursor: pointer;">
                    <input type="checkbox" name="rememberMe" value="true"/> Remember me
                </label>
                <a href="${createLink(uri: '/')}">Portal Home</a>
            </div>

            <button type="submit" class="btn-submit">
                Sign In to Dashboard <i class="bi bi-arrow-right"></i>
            </button>

            <div class="bottom-link">
                New E-Sevai Shop? <g:link controller="user" action="register">Register Shop</g:link>
            </div>
        </form>
    </main>
</div>

<script>
function togglePassword(inputId, iconId) {
    var field = document.getElementById(inputId);
    var icon = document.getElementById(iconId);
    if (field.type === 'password') {
        field.type = 'text';
        icon.classList.remove('bi-eye');
        icon.classList.add('bi-eye-slash');
    } else {
        field.type = 'password';
        icon.classList.remove('bi-eye-slash');
        icon.classList.add('bi-eye');
    }
}

(function() {
    var form = document.getElementById('loginForm');
    var fields = [
        { input: document.getElementById('loginIdentifierField'), wrap: document.getElementById('wrapIdentifier'), warn: document.getElementById('warnIdentifier') },
        { input: document.getElementById('loginPasswordField'), wrap: document.getElementById('wrapPassword'), warn: document.getElementById('warnPassword') }
    ];

    function validateField(item) {
        var valid = item.input && item.input.value.trim().length > 0;
        item.input.classList.toggle('is-invalid', !valid);
        item.wrap.classList.toggle('has-error', !valid);
        item.warn.classList.toggle('show', !valid);
        return valid;
    }

    fields.forEach(function(item) {
        if (!item.input) return;
        item.input.addEventListener('blur', function() {
            if (form.dataset.submitted === 'true' || item.input.classList.contains('is-invalid')) {
                validateField(item);
            }
        });
        item.input.addEventListener('input', function() {
            if (item.input.classList.contains('is-invalid')) {
                validateField(item);
            }
        });
    });

    if (form) {
        form.addEventListener('submit', function(e) {
            form.dataset.submitted = 'true';
            var firstBad = null;
            fields.forEach(function(item) {
                if (!validateField(item) && !firstBad) {
                    firstBad = item.input;
                }
            });
            if (firstBad) {
                e.preventDefault();
                firstBad.focus();
            }
        });
    }
})();
</script>

</body>
</html>
