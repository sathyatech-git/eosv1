<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1"/>
    <title>Login | EOS</title>
    <link rel="icon" href="${assetPath(src: 'eos-logo.png')}" type="image/png"/>
    <link rel="preconnect" href="https://fonts.googleapis.com"/>
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin/>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&family=Plus+Jakarta+Sans:wght@600;700;800&display=swap" rel="stylesheet" media="print" onload="this.media='all'"/>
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
            --ease-fluid: cubic-bezier(0.16, 1, 0.3, 1);
        }
        * { box-sizing: border-box; }
        html { scroll-behavior: smooth; }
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
            max-width: 960px;
            background: #ffffff;
            border: 1px solid var(--slate-200);
            border-radius: 22px;
            box-shadow: 0 24px 55px -16px rgba(11, 46, 107, 0.22);
            display: grid;
            grid-template-columns: 0.9fr 1.1fr;
            overflow: hidden;
            animation: cardReveal 0.52s var(--ease-fluid) backwards;
        }
        @keyframes cardReveal {
            from { opacity: 0; transform: translateY(16px); }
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
            flex-direction: column;
            align-items: center;
            text-align: center;
            gap: 5px;
            background: #ffffff;
            color: var(--navy-900);
            padding: 12px 16px;
            border-radius: 14px;
            margin-bottom: 24px;
            box-shadow: 0 8px 20px -8px rgba(0, 0, 0, 0.35);
        }
        .brand-logo { height: 62px; width: auto; object-fit: contain; flex-shrink: 0; }
        .aside-brand span { display: block; font-size: 11px; color: var(--slate-600); font-weight: 600; }

        .aside-tagline {
            display: inline-block;
            font-size: 11.5px;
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
            padding: 32px 38px;
            display: flex;
            flex-direction: column;
            justify-content: flex-start;
            background: #ffffff;
        }
        .top-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 20px;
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

        /* Section Switcher: Agent Login / Customer Login */
        .section-switcher {
            position: relative;
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 10px;
            padding: 5px;
            background: var(--sky-bg);
            border: 1px solid var(--slate-200);
            border-radius: 14px;
            margin-bottom: 20px;
        }
        .section-slider {
            position: absolute;
            top: 5px;
            left: 5px;
            width: calc((100% - 20px) / 2);
            height: calc(100% - 10px);
            background: #ffffff;
            border: 1.5px solid #cfe0f7;
            border-radius: 10px;
            box-shadow: 0 6px 16px -6px rgba(11, 46, 107, 0.18);
            transition: transform 0.22s cubic-bezier(0.22, 1, 0.36, 1);
            pointer-events: none;
            z-index: 0;
        }
        .section-switcher.is-customer .section-slider {
            transform: translateX(calc(100% + 10px));
        }
        .section-tab {
            position: relative;
            z-index: 1;
            border: 1.5px solid transparent;
            background: transparent;
            border-radius: 10px;
            padding: 10px 12px;
            display: flex;
            align-items: center;
            gap: 10px;
            text-align: left;
            cursor: pointer;
            transition: color 0.18s ease, background-color 0.18s ease;
            color: var(--slate-600);
        }
        .section-tab:not(.active):hover {
            background: rgba(255, 255, 255, 0.55);
            color: var(--navy-900);
        }
        .section-tab.active {
            color: var(--navy-900);
        }
        .section-tab-icon {
            width: 34px;
            height: 34px;
            border-radius: 9px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 16px;
            background: #e2ecf9;
            color: var(--blue-600);
            flex-shrink: 0;
            transition: all 0.2s;
        }
        .section-tab.active .section-tab-icon {
            background: linear-gradient(135deg, #165bc9, #0b2e6b);
            color: #ffffff;
        }
        .section-tab-text strong {
            display: block;
            font-size: 13.5px;
            font-weight: 700;
            line-height: 1.2;
        }
        .section-tab-text span {
            display: block;
            font-size: 11px;
            color: var(--slate-500);
            margin-top: 2px;
        }

        .section-stage {
            width: 100%;
        }
        .auth-section {
            display: none;
            width: 100%;
        }
        .auth-section.active {
            display: block;
        }

        .brand-header { margin-bottom: 18px; }
        .brand-header h1 { margin: 0 0 5px 0; font-size: 23px; font-weight: 800; color: var(--navy-900); }
        .brand-header p { margin: 0; font-size: 13.5px; color: var(--slate-500); }

        .toast-stack {
            position: fixed;
            top: 22px;
            right: 22px;
            display: flex;
            flex-direction: column;
            gap: 10px;
            z-index: 120;
            max-width: 420px;
        }
        .portal-toast {
            padding: 12px 16px;
            border-radius: 12px;
            font-size: 13.5px;
            font-weight: 600;
            display: flex;
            align-items: center;
            gap: 10px;
            line-height: 1.4;
            box-shadow: 0 14px 30px -8px rgba(11, 46, 107, 0.25);
            animation: toastSlideIn 0.32s var(--ease-fluid);
            transition: opacity 0.28s var(--ease-fluid), transform 0.28s var(--ease-fluid);
        }
        .portal-toast.success {
            background: #ecfdf5;
            border: 1px solid #6ee7b7;
            color: #065f46;
        }
        .portal-toast.error {
            background: #fef2f2;
            border: 1px solid #fecaca;
            color: #991b1b;
        }
        .portal-toast.hide {
            opacity: 0;
            transform: translateY(-8px);
            pointer-events: none;
        }
        .toast-close {
            margin-left: auto;
            background: none;
            border: none;
            color: inherit;
            font-size: 18px;
            line-height: 1;
            cursor: pointer;
            padding: 0 2px;
        }
        @keyframes toastSlideIn {
            from { opacity: 0; transform: translateY(-10px); }
            to { opacity: 1; transform: translateY(0); }
        }

        .form-group { margin-bottom: 16px; }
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
            justify-content: flex-start;
            align-items: center;
            font-size: 13px;
            margin-bottom: 20px;
            color: var(--slate-600);
        }
        .options-row a { color: var(--blue-600); text-decoration: none; font-weight: 600; }
        .options-row a:hover { text-decoration: underline; }

        .btn-submit {
            width: 100%;
            height: 46px;
            background: linear-gradient(135deg, #165bc9, #0b2e6b);
            color: #ffffff;
            border: none;
            border-radius: 10px;
            font-size: 14.5px;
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
        .btn-submit:disabled,
        .btn-submit.is-submitting {
            opacity: 0.78;
            cursor: not-allowed;
            pointer-events: none;
            transform: none;
            box-shadow: none;
        }
        @keyframes btnSpin {
            to { transform: rotate(360deg); }
        }
        .btn-spin {
            display: inline-block;
            animation: btnSpin 0.7s linear infinite;
        }

        .bottom-link {
            text-align: center;
            margin-top: 18px;
            padding-top: 16px;
            border-top: 1px solid var(--slate-100);
            font-size: 13.5px;
            color: var(--slate-600);
        }
        .bottom-link a { color: var(--blue-600); text-decoration: none; font-weight: 700; }
        .bottom-link a:hover { text-decoration: underline; }

        @media (max-width: 820px) {
            .auth-shell { grid-template-columns: 1fr; max-width: 480px; }
            .auth-aside { display: none; }
            .login-main { padding: 28px 22px; }
            .section-switcher { grid-template-columns: 1fr; }
            .section-slider { display: none; }
            .section-tab.active {
                background: #ffffff;
                border-color: #cfe0f7;
                box-shadow: 0 6px 16px -6px rgba(11, 46, 107, 0.18);
            }
        }
    </style>
</head>
<body>

<div class="auth-shell">
    <aside class="auth-aside">
        <div>
            <div class="aside-brand">
                <img src="${assetPath(src: 'eos-logo.png')}" alt="EOS - eSeva and Online Services - Access, Apply, Track, Get Service" class="brand-logo"/>
            </div>

            <h3>Dual Portal Access for Agents &amp; Customers</h3>
            <p class="aside-copy">
                Sign in to your dedicated EOS workspace to manage E-Sevai center operations, apply for services, or track applications.
            </p>

            <div class="aside-feature">
                <i class="bi bi-shop"></i>
                <div>
                    <strong>Agent Login</strong>
                    <span>Manage center job orders, citizen requests, and approvals.</span>
                </div>
            </div>
            <div class="aside-feature">
                <i class="bi bi-person-check"></i>
                <div>
                    <strong>Customer Login</strong>
                    <span>Access online services, submit requests, and track your status.</span>
                </div>
            </div>
        </div>

        <div class="aside-footer">
            <span>Helpline: 1800-123-4567</span>
            <span>&copy; ${new java.text.SimpleDateFormat('yyyy').format(new Date())} EOS</span>
        </div>
    </aside>

    <main class="login-main">
        <div class="top-row">
            <a href="${createLink(uri: '/')}" class="back-link">
                <i class="bi bi-arrow-left"></i> Back to Home
            </a>
            <span class="portal-pill" id="loginPortalPill">${activeSection == 'customer' ? 'Customer Portal' : 'Agent Portal'}</span>
        </div>

        <!-- Two Login Sections Switcher (Agent first, Customer next) -->
        <div class="section-switcher ${activeSection == 'customer' ? 'is-customer' : ''}" id="loginSectionSwitcher" role="tablist" aria-label="Login Sections">
            <span class="section-slider" aria-hidden="true"></span>
            <button type="button"
                    class="section-tab ${activeSection != 'customer' ? 'active' : ''}"
                    id="tabAgentLogin"
                    role="tab"
                    aria-selected="${activeSection != 'customer' ? 'true' : 'false'}"
                    onclick="switchLoginSection('agent')">
                <span class="section-tab-icon"><i class="bi bi-shop"></i></span>
                <span class="section-tab-text">
                    <strong>Agent Login</strong>
                    <span>Center / Shop Operator</span>
                </span>
            </button>

            <button type="button"
                    class="section-tab ${activeSection == 'customer' ? 'active' : ''}"
                    id="tabCustomerLogin"
                    role="tab"
                    aria-selected="${activeSection == 'customer' ? 'true' : 'false'}"
                    onclick="switchLoginSection('customer')">
                <span class="section-tab-icon"><i class="bi bi-person-circle"></i></span>
                <span class="section-tab-text">
                    <strong>Customer Login</strong>
                    <span>Citizen / Service Seeker</span>
                </span>
            </button>
        </div>

        <div class="section-stage">
        <!-- Section 1: Agent Login -->
        <section id="agentLoginSection" class="auth-section ${activeSection != 'customer' ? 'active' : ''}" role="tabpanel" aria-labelledby="tabAgentLogin" aria-hidden="${activeSection != 'customer' ? 'false' : 'true'}">
            <div class="brand-header">
                <h1>Agent Login</h1>
                <p>Enter your agent or center credentials to open your workspace</p>
            </div>

            <form action="${createLink(controller: 'auth', action: 'authenticate')}" method="POST" id="agentLoginForm" novalidate>
                <input type="hidden" name="loginType" value="AGENT"/>
                <g:if test="${params.timeout == 'inactivity'}">
                    <input type="hidden" name="fromInactivity" value="true"/>
                    <input type="hidden" name="timeoutUid" value="${params.uid ?: ''}"/>
                </g:if>

                <div class="form-group">
                    <label for="agentIdentifierField">Agent Email or Username <span style="color: #dc2626;">*</span></label>
                    <div class="input-wrap" id="wrapAgentIdentifier">
                        <i class="bi bi-shop prefix"></i>
                        <input type="text" id="agentIdentifierField" name="identifier" value="${activeSection != 'customer' ? (params.user ?: rememberedAgentId ?: '') : (rememberedAgentId ?: '')}" placeholder="Enter agent email or username" required autocomplete="username"/>
                    </div>
                    <div class="field-warning" id="warnAgentIdentifier" role="alert">
                        <i class="bi bi-exclamation-triangle-fill"></i>
                        <span>Please enter your agent email or username.</span>
                    </div>
                </div>

                <div class="form-group">
                    <label for="agentPasswordField">Password <span style="color: #dc2626;">*</span></label>
                    <div class="input-wrap" id="wrapAgentPassword">
                        <i class="bi bi-lock prefix"></i>
                        <input type="password" id="agentPasswordField" name="password" placeholder="Enter password" required autocomplete="current-password"/>
                        <i class="bi bi-eye toggle-pass" id="agentToggleBtn" onclick="togglePassword('agentPasswordField', 'agentToggleBtn')"></i>
                    </div>
                    <div class="field-warning" id="warnAgentPassword" role="alert">
                        <i class="bi bi-exclamation-triangle-fill"></i>
                        <span>Please enter your password.</span>
                    </div>
                </div>

                <div class="options-row">
                    <label style="display: flex; align-items: center; gap: 7px; cursor: pointer;">
                        <input type="checkbox" id="agentRememberMe" name="rememberMe" value="true" ${rememberAgentChecked ? 'checked="checked"' : ''}/> Remember me
                    </label>
                </div>

                <button type="submit" class="btn-submit">
                    Sign In as Agent <i class="bi bi-arrow-right"></i>
                </button>

                <div class="bottom-link">
                    New Agent? <g:link controller="user" action="register" params="[type: 'agent']">Register as Agent</g:link>
                </div>
            </form>
        </section>

        <!-- Section 2: Customer Login -->
        <section id="customerLoginSection" class="auth-section ${activeSection == 'customer' ? 'active' : ''}" role="tabpanel" aria-labelledby="tabCustomerLogin" aria-hidden="${activeSection == 'customer' ? 'false' : 'true'}">
            <div class="brand-header">
                <h1>Customer Login</h1>
                <p>Enter your customer credentials to access your EOS dashboard</p>
            </div>

            <form action="${createLink(controller: 'auth', action: 'authenticate')}" method="POST" id="customerLoginForm" novalidate>
                <input type="hidden" name="loginType" value="CUSTOMER"/>

                <div class="form-group">
                    <label for="custIdentifierField">Customer Email or Username <span style="color: #dc2626;">*</span></label>
                    <div class="input-wrap" id="wrapCustIdentifier">
                        <i class="bi bi-person prefix"></i>
                        <input type="text" id="custIdentifierField" name="identifier" value="${activeSection == 'customer' ? (params.user ?: rememberedCustomerId ?: '') : (rememberedCustomerId ?: '')}" placeholder="Enter customer email or username" required autocomplete="username"/>
                    </div>
                    <div class="field-warning" id="warnCustIdentifier" role="alert">
                        <i class="bi bi-exclamation-triangle-fill"></i>
                        <span>Please enter your email or username.</span>
                    </div>
                </div>

                <div class="form-group">
                    <label for="custPasswordField">Password <span style="color: #dc2626;">*</span></label>
                    <div class="input-wrap" id="wrapCustPassword">
                        <i class="bi bi-lock prefix"></i>
                        <input type="password" id="custPasswordField" name="password" placeholder="Enter password" required autocomplete="current-password"/>
                        <i class="bi bi-eye toggle-pass" id="custToggleBtn" onclick="togglePassword('custPasswordField', 'custToggleBtn')"></i>
                    </div>
                    <div class="field-warning" id="warnCustPassword" role="alert">
                        <i class="bi bi-exclamation-triangle-fill"></i>
                        <span>Please enter your password.</span>
                    </div>
                </div>

                <div class="options-row">
                    <label style="display: flex; align-items: center; gap: 7px; cursor: pointer;">
                        <input type="checkbox" id="custRememberMe" name="rememberMe" value="true" ${rememberCustomerChecked ? 'checked="checked"' : ''}/> Remember me
                    </label>
                </div>

                <button type="submit" class="btn-submit">
                    Sign In as Customer <i class="bi bi-arrow-right"></i>
                </button>

                <div class="bottom-link">
                    New Customer? <g:link controller="user" action="register" params="[type: 'customer']">Register as Customer</g:link>
                </div>
            </form>
        </section>
        </div>
    </main>
</div>

<div class="toast-stack" aria-live="polite">
    <g:if test="${flash.message}">
        <div class="portal-toast success" id="successToast" role="status">
            <i class="bi bi-check-circle-fill"></i>
            <span>${flash.message}</span>
            <button type="button" class="toast-close" onclick="dismissPortalToast('successToast')" aria-label="Dismiss">&times;</button>
        </div>
    </g:if>
    <g:if test="${flash.error}">
        <div class="portal-toast error" id="errorToast" role="alert">
            <i class="bi bi-exclamation-triangle-fill"></i>
            <span>${flash.error}</span>
            <button type="button" class="toast-close" onclick="dismissPortalToast('errorToast')" aria-label="Dismiss">&times;</button>
        </div>
    </g:if>
</div>

<script>
function dismissPortalToast(id) {
    var el = document.getElementById(id);
    if (el) el.classList.add('hide');
}
if (document.getElementById('successToast')) {
    setTimeout(function() { dismissPortalToast('successToast'); }, 3500);
}
if (document.getElementById('errorToast')) {
    setTimeout(function() { dismissPortalToast('errorToast'); }, 4500);
}
function togglePassword(inputId, iconId) {
    var field = document.getElementById(inputId);
    var icon = document.getElementById(iconId);
    if (!field || !icon) return;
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

function switchLoginSection(type) {
    var isAgent = type === 'agent';
    var switcher = document.getElementById('loginSectionSwitcher');
    var custTab = document.getElementById('tabCustomerLogin');
    var agentTab = document.getElementById('tabAgentLogin');
    var custSec = document.getElementById('customerLoginSection');
    var agentSec = document.getElementById('agentLoginSection');
    var pill = document.getElementById('loginPortalPill');

    if (!custSec || !agentSec) return;
    var incomingSec = isAgent ? agentSec : custSec;
    if (incomingSec.classList.contains('active')) return;

    if (switcher) {
        switcher.classList.toggle('is-customer', !isAgent);
    }
    if (custTab && agentTab) {
        custTab.classList.toggle('active', !isAgent);
        custTab.setAttribute('aria-selected', !isAgent ? 'true' : 'false');
        agentTab.classList.toggle('active', isAgent);
        agentTab.setAttribute('aria-selected', isAgent ? 'true' : 'false');
    }
    custSec.classList.toggle('active', !isAgent);
    custSec.setAttribute('aria-hidden', isAgent ? 'true' : 'false');
    agentSec.classList.toggle('active', isAgent);
    agentSec.setAttribute('aria-hidden', isAgent ? 'false' : 'true');
    if (pill) {
        pill.textContent = isAgent ? 'Agent Portal' : 'Customer Portal';
    }
}

function wireLoginValidation(formId, fields) {
    var form = document.getElementById(formId);
    if (!form) return;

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

    form.addEventListener('submit', function(e) {
        if (form.dataset.submitting === 'true') {
            e.preventDefault();
            return;
        }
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
            return;
        }
        form.dataset.submitting = 'true';
        var submitBtn = form.querySelector('button[type="submit"], input[type="submit"]');
        if (submitBtn) {
            if (!submitBtn.dataset.origHtml) submitBtn.dataset.origHtml = submitBtn.innerHTML;
            submitBtn.disabled = true;
            submitBtn.classList.add('is-submitting');
            submitBtn.innerHTML = '<i class="bi bi-arrow-repeat btn-spin"></i> Signing In...';
        }
    });
}

wireLoginValidation('customerLoginForm', [
    { input: document.getElementById('custIdentifierField'), wrap: document.getElementById('wrapCustIdentifier'), warn: document.getElementById('warnCustIdentifier') },
    { input: document.getElementById('custPasswordField'), wrap: document.getElementById('wrapCustPassword'), warn: document.getElementById('warnCustPassword') }
]);

wireLoginValidation('agentLoginForm', [
    { input: document.getElementById('agentIdentifierField'), wrap: document.getElementById('wrapAgentIdentifier'), warn: document.getElementById('warnAgentIdentifier') },
    { input: document.getElementById('agentPasswordField'), wrap: document.getElementById('wrapAgentPassword'), warn: document.getElementById('warnAgentPassword') }
]);

(function setupRememberMeLogin() {
    var configs = [
        { formId: 'agentLoginForm', inputId: 'agentIdentifierField', checkId: 'agentRememberMe', key: 'eos_remember_login_agent' },
        { formId: 'customerLoginForm', inputId: 'custIdentifierField', checkId: 'custRememberMe', key: 'eos_remember_login_customer' }
    ];
    configs.forEach(function(cfg) {
        var form = document.getElementById(cfg.formId);
        var inp = document.getElementById(cfg.inputId);
        var chk = document.getElementById(cfg.checkId);
        if (!form || !inp || !chk) return;

        try {
            var saved = localStorage.getItem(cfg.key);
            if (saved && !inp.value.trim()) {
                inp.value = saved;
                chk.checked = true;
            }
        } catch (ignored) {}

        form.addEventListener('submit', function(e) {
            if (e.defaultPrevented) return;
            try {
                if (chk.checked && inp.value.trim()) {
                    localStorage.setItem(cfg.key, inp.value.trim());
                } else {
                    localStorage.removeItem(cfg.key);
                }
            } catch (ignored) {}
        });
    });
})();

window.addEventListener('pageshow', function(e) {
    if (e.persisted) {
        window.location.reload();
        return;
    }
    ['agentLoginForm', 'customerLoginForm'].forEach(function(id) {
        var f = document.getElementById(id);
        if (!f) return;
        f.dataset.submitting = '';
        var btn = f.querySelector('button[type="submit"], input[type="submit"]');
        if (btn) {
            btn.disabled = false;
            btn.classList.remove('is-submitting');
            if (btn.dataset.origHtml) btn.innerHTML = btn.dataset.origHtml;
        }
    });
});
</script>

</body>
</html>
