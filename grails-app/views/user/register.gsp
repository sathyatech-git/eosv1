<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1"/>
    <title>Register | EOS</title>
    <link rel="icon" href="${assetPath(src: 'eos-logo.png')}" type="image/png"/>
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
            padding: 16px 18px;
            font-family: var(--font-sans);
            -webkit-font-smoothing: antialiased;
            background: radial-gradient(circle at 12% 18%, rgba(18, 84, 196, 0.16) 0%, transparent 45%),
                        radial-gradient(circle at 88% 82%, rgba(249, 115, 22, 0.1) 0%, transparent 46%),
                        linear-gradient(135deg, #eef4fc 0%, #dcebff 100%);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--navy-900);
            overflow-x: hidden;
        }

        input, button, select, textarea { font-family: var(--font-sans); }
        h1, h2, h3, h4, h5, .reg-title { font-family: var(--font-display); letter-spacing: -0.02em; }

        .reg-card-wrap {
            max-width: 1040px;
            width: 100%;
            background: #ffffff;
            border: 1px solid var(--slate-200);
            border-radius: 22px;
            box-shadow: 0 24px 55px -16px rgba(11, 46, 107, 0.22);
            display: flex;
            overflow: hidden;
            animation: cardReveal 0.4s var(--ease-fluid);
        }
        @keyframes cardReveal {
            from { opacity: 0; transform: translateY(12px); }
            to { opacity: 1; transform: translateY(0); }
        }

        .reg-sidebar {
            width: 37%;
            background: linear-gradient(180deg, #0b2e6b 0%, #071e49 100%);
            color: #ffffff;
            padding: 24px 26px;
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
            padding: 12px 14px;
            border-radius: 13px;
            margin-bottom: 16px;
            box-shadow: 0 8px 20px -8px rgba(0, 0, 0, 0.35);
        }
        .brand-logo { height: 48px; width: auto; object-fit: contain; flex-shrink: 0; }
        .aside-brand span { display: block; font-size: 11px; color: var(--slate-600); font-weight: 600; }

        .aside-tagline {
            display: inline-block;
            font-size: 11px;
            font-weight: 600;
            font-style: italic;
            color: #93c5fd;
            margin-bottom: 6px;
        }
        .reg-sidebar h3 { margin: 0 0 8px 0; font-size: 20px; font-weight: 800; line-height: 1.24; }
        .reg-sidebar p { color: #dbeafe; font-size: 13px; line-height: 1.5; margin: 0 0 14px 0; }

        .reg-feature {
            display: flex;
            align-items: flex-start;
            gap: 11px;
            padding: 10px 12px;
            border-radius: 11px;
            background: rgba(255, 255, 255, 0.08);
            border: 1px solid rgba(255, 255, 255, 0.14);
            margin-bottom: 9px;
        }
        .reg-feature i {
            font-size: 15px;
            color: #ffffff;
            background: #1358c8;
            width: 30px;
            height: 30px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            flex-shrink: 0;
        }
        .reg-feature h5 { margin: 0 0 2px 0; font-size: 13px; font-weight: 700; color: #ffffff; }
        .reg-feature span { color: #dbeafe; font-size: 11.5px; line-height: 1.4; display: block; }

        .aside-footer {
            font-size: 11.5px;
            color: #bfdbfe;
            margin-top: 14px;
            padding-top: 12px;
            border-top: 1px solid rgba(255, 255, 255, 0.15);
            display: flex;
            justify-content: space-between;
            gap: 8px;
        }

        .reg-main {
            width: 63%;
            padding: 22px 30px;
            background: #ffffff;
            display: flex;
            flex-direction: column;
            justify-content: center;
        }

        .top-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 14px;
        }
        .back-link {
            display: inline-flex;
            align-items: center;
            gap: 7px;
            font-size: 12.5px;
            font-weight: 600;
            color: var(--navy-900);
            text-decoration: none;
            padding: 5px 12px;
            border-radius: 999px;
            background: var(--sky-bg);
            border: 1px solid var(--slate-200);
            transition: all 0.2s;
        }
        .back-link:hover { border-color: var(--blue-600); color: var(--blue-600); }
        .onboarding-pill {
            font-size: 11px;
            font-weight: 700;
            color: var(--blue-600);
            background: var(--sky-bg);
            border: 1px solid #cfe0f7;
            padding: 4px 10px;
            border-radius: 999px;
        }

        /* Section Switcher: Customer Registration / Agent Registration */
        .section-switcher {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 10px;
            padding: 5px;
            background: var(--sky-bg);
            border: 1px solid var(--slate-200);
            border-radius: 14px;
            margin-bottom: 14px;
        }
        .section-tab {
            border: 1.5px solid transparent;
            background: transparent;
            border-radius: 10px;
            padding: 9px 12px;
            display: flex;
            align-items: center;
            gap: 10px;
            text-align: left;
            cursor: pointer;
            transition: all 0.22s var(--ease-fluid);
            color: var(--slate-600);
        }
        .section-tab:hover {
            background: rgba(255, 255, 255, 0.7);
            color: var(--navy-900);
        }
        .section-tab.active {
            background: #ffffff;
            border-color: #cfe0f7;
            color: var(--navy-900);
            box-shadow: 0 6px 16px -6px rgba(11, 46, 107, 0.18);
        }
        .section-tab-icon {
            width: 32px;
            height: 32px;
            border-radius: 9px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 15px;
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
            font-size: 13px;
            font-weight: 700;
            line-height: 1.2;
        }
        .section-tab-text span {
            display: block;
            font-size: 11px;
            color: var(--slate-500);
            margin-top: 2px;
        }

        .reg-section {
            display: none;
            animation: sectionFade 0.22s var(--ease-fluid);
        }
        .reg-section.active {
            display: block;
        }
        @keyframes sectionFade {
            from { opacity: 0; transform: translateY(4px); }
            to { opacity: 1; transform: translateY(0); }
        }

        .reg-title { font-size: 21px; font-weight: 800; margin: 0 0 2px 0; color: var(--navy-900); }
        .reg-subtitle { font-size: 12.5px; color: var(--slate-500); margin: 0 0 12px 0; }

        .input-grid-2 { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; }
        .input-box { margin-bottom: 10px; }
        .input-box label { display: block; font-size: 12px; font-weight: 600; margin-bottom: 4px; color: var(--navy-900); }
        .input-box input,
        .input-box select {
            width: 100%;
            height: 38px;
            padding: 7px 12px;
            border: 1.5px solid var(--slate-200);
            border-radius: 10px;
            font-family: var(--font-sans);
            font-size: 13.5px;
            color: var(--navy-900);
            background: #f8fbff;
            outline: none;
            transition: all 0.2s;
        }
        .input-box select {
            cursor: pointer;
            appearance: none;
            -webkit-appearance: none;
            padding-right: 34px;
            background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='12' height='12' fill='%2364748b' viewBox='0 0 16 16'%3E%3Cpath fill-rule='evenodd' d='M1.646 4.646a.5.5 0 0 1 .708 0L8 10.293l5.646-5.647a.5.5 0 0 1 .708.708l-6 6a.5.5 0 0 1-.708 0l-6-6a.5.5 0 0 1 0-.708'/%3E%3C/svg%3E");
            background-repeat: no-repeat;
            background-position: right 12px center;
        }
        .input-box select.is-placeholder { color: var(--slate-400); }
        .input-box select option { color: var(--navy-900); }
        .input-box input::placeholder {
            font-family: var(--font-sans);
            font-size: 13.5px;
            font-weight: 400;
            color: var(--slate-400);
            opacity: 1;
        }
        .input-box input:focus,
        .input-box select:focus {
            background-color: #ffffff;
            border-color: var(--blue-600);
            box-shadow: 0 0 0 4px rgba(18, 84, 196, 0.12);
        }
        .input-box input.is-invalid,
        .input-box select.is-invalid {
            border-color: #dc2626;
            background-color: #fffafa;
            box-shadow: 0 0 0 3px rgba(220, 38, 38, 0.1);
        }
        .password-wrap { position: relative; }
        .password-wrap input { padding-right: 38px; }
        .password-wrap i.toggle-pass {
            position: absolute;
            right: 12px;
            top: 50%;
            transform: translateY(-50%);
            color: var(--slate-400);
            font-size: 16px;
            cursor: pointer;
            transition: color 0.2s;
        }
        .password-wrap i.toggle-pass:hover { color: var(--blue-600); }
        .field-warning {
            display: none;
            align-items: center;
            gap: 5px;
            margin-top: 4px;
            color: #dc2626;
            font-size: 11px;
            font-weight: 600;
            line-height: 1.3;
            animation: warnSlide 0.2s var(--ease-fluid);
        }
        .field-warning.show { display: flex; }
        .field-warning i { font-size: 12px; flex-shrink: 0; }
        @keyframes warnSlide {
            from { opacity: 0; transform: translateY(-4px); }
            to { opacity: 1; transform: translateY(0); }
        }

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
            animation: toastSlideIn 0.25s var(--ease-fluid);
            transition: opacity 0.25s, transform 0.25s;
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
        .reg-remember-row {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin: 4px 0 10px;
            font-size: 12.5px;
            color: var(--slate-600);
        }
        .reg-remember-row label {
            display: inline-flex;
            align-items: center;
            gap: 7px;
            cursor: pointer;
            font-weight: 500;
        }
        .btn-register-submit {
            width: 100%;
            height: 42px;
            background: linear-gradient(135deg, #165bc9, #0b2e6b);
            color: #ffffff;
            border: none;
            border-radius: 10px;
            font-size: 14.5px;
            font-weight: 700;
            cursor: pointer;
            margin-top: 4px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
            box-shadow: 0 10px 22px -8px rgba(11, 46, 107, 0.55);
            transition: all 0.2s;
        }
        .btn-register-submit:hover { filter: brightness(1.06); transform: translateY(-1px); }

        .card-bottom-link {
            text-align: center;
            margin-top: 12px;
            padding-top: 10px;
            border-top: 1px solid var(--slate-100);
            font-size: 13px;
            color: var(--slate-600);
        }
        .card-bottom-link a { color: var(--blue-600); text-decoration: none; font-weight: 700; }
        .card-bottom-link a:hover { text-decoration: underline; }

        @media (max-width: 840px) {
            body { height: auto; min-height: 100vh; padding: 18px 14px; }
            .reg-card-wrap { flex-direction: column; max-width: 560px; }
            .reg-sidebar, .reg-main { width: 100%; }
            .reg-main { padding: 24px 20px; }
            .input-grid-2, .section-switcher { grid-template-columns: 1fr; }
        }
    </style>
</head>
<body>

<div class="reg-card-wrap">
    <div class="reg-sidebar">
        <div>
            <div class="aside-brand">
                <img src="${assetPath(src: 'eos-logo.png')}" alt="EOS - eSeva and Online Services" class="brand-logo"/>
                <span style="color: var(--blue-600); font-style: italic; font-size: 11px; font-weight: 600;">Access &bull; Apply &bull; Track &bull; Get Service</span>
            </div>

            <h3>Create Your EOS Account</h3>
            <p>Choose Agent Registration to onboard an E-Sevai service center, or Customer Registration for instant citizen access.</p>

            <div class="reg-feature">
                <i class="bi bi-shop-window"></i>
                <div>
                    <h5>Agent Registration</h5>
                    <span>Register your E-Sevai center with Admin approval workflow.</span>
                </div>
            </div>

            <div class="reg-feature">
                <i class="bi bi-person-plus"></i>
                <div>
                    <h5>Customer Registration</h5>
                    <span>Instant account activation to apply and track online services.</span>
                </div>
            </div>

            <div class="reg-feature">
                <i class="bi bi-shield-check"></i>
                <div>
                    <h5>Fast. Secure. Convenient.</h5>
                    <span>Unified portal workspace for citizens and service centers.</span>
                </div>
            </div>
        </div>

        <div class="aside-footer">
            <span>Helpline: 1800-123-4567</span>
            <span>&copy; ${new java.text.SimpleDateFormat('yyyy').format(new Date())} EOS</span>
        </div>
    </div>

    <div class="reg-main">
        <div class="top-row">
            <a href="${createLink(uri: '/')}" class="back-link">
                <i class="bi bi-arrow-left"></i> Back to Home
            </a>
            <span class="onboarding-pill" id="regOnboardingPill">${activeSection == 'customer' ? 'Customer Onboarding' : 'Agent Onboarding'}</span>
        </div>

        <!-- Two Registration Sections Switcher (Agent first, Customer next) -->
        <div class="section-switcher" role="tablist" aria-label="Registration Sections">
            <button type="button"
                    class="section-tab ${activeSection != 'customer' ? 'active' : ''}"
                    id="tabAgentRegister"
                    role="tab"
                    aria-selected="${activeSection != 'customer' ? 'true' : 'false'}"
                    onclick="switchRegisterSection('agent')">
                <span class="section-tab-icon"><i class="bi bi-shop-window"></i></span>
                <span class="section-tab-text">
                    <strong>Agent Registration</strong>
                    <span>E-Sevai Center</span>
                </span>
            </button>

            <button type="button"
                    class="section-tab ${activeSection == 'customer' ? 'active' : ''}"
                    id="tabCustomerRegister"
                    role="tab"
                    aria-selected="${activeSection == 'customer' ? 'true' : 'false'}"
                    onclick="switchRegisterSection('customer')">
                <span class="section-tab-icon"><i class="bi bi-person-plus-fill"></i></span>
                <span class="section-tab-text">
                    <strong>Customer Registration</strong>
                    <span>Citizen Account</span>
                </span>
            </button>
        </div>

        <!-- Section 1: Agent Registration -->
        <section id="agentRegisterSection" class="reg-section ${activeSection != 'customer' ? 'active' : ''}" role="tabpanel" aria-labelledby="tabAgentRegister">
            <h2 class="reg-title">Agent Registration</h2>
            <p class="reg-subtitle">Enter your center &amp; agent details to submit for Admin approval</p>

            <form action="${createLink(controller: 'user', action: 'saveRegistration')}" method="POST" id="agentRegisterForm" novalidate>
                <input type="hidden" name="accountType" value="AGENT"/>

                <div class="input-grid-2">
                    <div class="input-box">
                        <label for="regShopName">Shop / Center Name <span style="color: #dc2626;">*</span></label>
                        <input type="text" id="regShopName" name="shopName" placeholder="e.g. Guindy E-Sevai Maiyam" required />
                        <div class="field-warning" data-warn-for="regShopName" role="alert">
                            <i class="bi bi-exclamation-triangle-fill"></i>
                            <span>Please enter your center name.</span>
                        </div>
                    </div>
                    <div class="input-box">
                        <label for="regLicenseNumber">License / Registration No.</label>
                        <input type="text" id="regLicenseNumber" name="licenseNumber" placeholder="e.g. TN-ESEVAI-9021" />
                    </div>
                </div>

                <div class="input-grid-2">
                    <div class="input-box">
                        <label for="regFullName">Agent / Owner Full Name <span style="color: #dc2626;">*</span></label>
                        <input type="text" id="regFullName" name="fullName" placeholder="e.g. K. Senthil Nathan" required />
                        <div class="field-warning" data-warn-for="regFullName" role="alert">
                            <i class="bi bi-exclamation-triangle-fill"></i>
                            <span>Please enter the agent's full name.</span>
                        </div>
                    </div>
                    <div class="input-box">
                        <label for="regMobile">Mobile Number <span style="color: #dc2626;">*</span></label>
                        <input type="tel" id="regMobile" name="mobile" placeholder="10-digit mobile" required />
                        <div class="field-warning" data-warn-for="regMobile" role="alert">
                            <i class="bi bi-exclamation-triangle-fill"></i>
                            <span>Please enter a valid 10-digit mobile number.</span>
                        </div>
                    </div>
                </div>

                <div class="input-box">
                    <label for="regEmail">Official Email Address <span style="color: #dc2626;">*</span></label>
                    <input type="email" id="regEmail" name="email" placeholder="agent@example.com" required />
                    <div class="field-warning" data-warn-for="regEmail" role="alert">
                        <i class="bi bi-exclamation-triangle-fill"></i>
                        <span>Please enter a valid email address.</span>
                    </div>
                </div>

                <div class="input-grid-2">
                    <div class="input-box">
                        <label for="regPassword">Create Password <span style="color: #dc2626;">*</span></label>
                        <div class="password-wrap">
                            <input type="password" id="regPassword" name="password" placeholder="Create strong password" required />
                            <i class="bi bi-eye toggle-pass" id="regTogglePw" onclick="togglePassword('regPassword', 'regTogglePw')" title="Show/Hide Password"></i>
                        </div>
                        <div class="field-warning" data-warn-for="regPassword" role="alert">
                            <i class="bi bi-exclamation-triangle-fill"></i>
                            <span>Password must be at least 8 characters.</span>
                        </div>
                    </div>
                    <div class="input-box">
                        <label for="regConfirmPassword">Confirm Password <span style="color: #dc2626;">*</span></label>
                        <div class="password-wrap">
                            <input type="password" id="regConfirmPassword" name="confirmPassword" placeholder="Re-enter password" required />
                            <i class="bi bi-eye toggle-pass" id="regToggleConfirmPw" onclick="togglePassword('regConfirmPassword', 'regToggleConfirmPw')" title="Show/Hide Password"></i>
                        </div>
                        <div class="field-warning" data-warn-for="regConfirmPassword" role="alert">
                            <i class="bi bi-exclamation-triangle-fill"></i>
                            <span id="confirmWarnText">Passwords do not match.</span>
                        </div>
                    </div>
                </div>

                <div class="reg-remember-row">
                    <label>
                        <input type="checkbox" id="agentRegRememberMe" name="rememberMe" value="true"/> Remember me
                    </label>
                </div>

                <button type="submit" class="btn-register-submit">
                    Submit Agent Registration <i class="bi bi-arrow-right"></i>
                </button>

                <div class="card-bottom-link">
                    Already an Agent? <g:link controller="auth" action="login" params="[type: 'agent']">Agent Login</g:link>
                </div>
            </form>
        </section>

        <!-- Section 2: Customer Registration -->
        <section id="customerRegisterSection" class="reg-section ${activeSection == 'customer' ? 'active' : ''}" role="tabpanel" aria-labelledby="tabCustomerRegister">
            <h2 class="reg-title">Customer Registration</h2>
            <p class="reg-subtitle">Create your personal EOS customer account for immediate portal access</p>

            <form action="${createLink(controller: 'user', action: 'saveRegistration')}" method="POST" id="customerRegisterForm" novalidate>
                <input type="hidden" name="accountType" value="CUSTOMER"/>

                <div class="input-grid-2">
                    <div class="input-box">
                        <label for="custFullName">Full Name <span style="color: #dc2626;">*</span></label>
                        <input type="text" id="custFullName" name="fullName" placeholder="e.g. Karthik Raja" required />
                        <div class="field-warning" data-warn-for="custFullName" role="alert">
                            <i class="bi bi-exclamation-triangle-fill"></i>
                            <span>Please enter your full name.</span>
                        </div>
                    </div>
                    <div class="input-box">
                        <label for="custMobile">Mobile Number <span style="color: #dc2626;">*</span></label>
                        <input type="tel" id="custMobile" name="mobile" placeholder="10-digit mobile" required />
                        <div class="field-warning" data-warn-for="custMobile" role="alert">
                            <i class="bi bi-exclamation-triangle-fill"></i>
                            <span>Please enter a valid 10-digit mobile number.</span>
                        </div>
                    </div>
                </div>

                <div class="input-box">
                    <label for="custEmail">Email Address <span style="color: #dc2626;">*</span></label>
                    <input type="email" id="custEmail" name="email" placeholder="customer@example.com" required />
                    <div class="field-warning" data-warn-for="custEmail" role="alert">
                        <i class="bi bi-exclamation-triangle-fill"></i>
                        <span>Please enter a valid email address.</span>
                    </div>
                </div>

                <div class="input-grid-2">
                    <div class="input-box">
                        <label for="custPassword">Create Password <span style="color: #dc2626;">*</span></label>
                        <div class="password-wrap">
                            <input type="password" id="custPassword" name="password" placeholder="Create strong password" required />
                            <i class="bi bi-eye toggle-pass" id="custTogglePw" onclick="togglePassword('custPassword', 'custTogglePw')" title="Show/Hide Password"></i>
                        </div>
                        <div class="field-warning" data-warn-for="custPassword" role="alert">
                            <i class="bi bi-exclamation-triangle-fill"></i>
                            <span>Password must be at least 8 characters.</span>
                        </div>
                    </div>
                    <div class="input-box">
                        <label for="custConfirmPassword">Confirm Password <span style="color: #dc2626;">*</span></label>
                        <div class="password-wrap">
                            <input type="password" id="custConfirmPassword" name="confirmPassword" placeholder="Re-enter password" required />
                            <i class="bi bi-eye toggle-pass" id="custToggleConfirmPw" onclick="togglePassword('custConfirmPassword', 'custToggleConfirmPw')" title="Show/Hide Password"></i>
                        </div>
                        <div class="field-warning" data-warn-for="custConfirmPassword" role="alert">
                            <i class="bi bi-exclamation-triangle-fill"></i>
                            <span id="custConfirmWarnText">Passwords do not match.</span>
                        </div>
                    </div>
                </div>

                <div class="reg-remember-row">
                    <label>
                        <input type="checkbox" id="custRegRememberMe" name="rememberMe" value="true"/> Remember me
                    </label>
                </div>

                <button type="submit" class="btn-register-submit">
                    Create Customer Account <i class="bi bi-arrow-right"></i>
                </button>

                <div class="card-bottom-link">
                    Already a Customer? <g:link controller="auth" action="login" params="[type: 'customer']">Customer Login</g:link>
                </div>
            </form>
        </section>
    </div>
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

function switchRegisterSection(type) {
    var isAgent = type === 'agent';
    var custTab = document.getElementById('tabCustomerRegister');
    var agentTab = document.getElementById('tabAgentRegister');
    var custSec = document.getElementById('customerRegisterSection');
    var agentSec = document.getElementById('agentRegisterSection');
    var pill = document.getElementById('regOnboardingPill');

    if (custTab && agentTab) {
        custTab.classList.toggle('active', !isAgent);
        custTab.setAttribute('aria-selected', !isAgent ? 'true' : 'false');
        agentTab.classList.toggle('active', isAgent);
        agentTab.setAttribute('aria-selected', isAgent ? 'true' : 'false');
    }
    if (custSec && agentSec) {
        custSec.classList.toggle('active', !isAgent);
        agentSec.classList.toggle('active', isAgent);
    }
    if (pill) {
        pill.textContent = isAgent ? 'Agent Onboarding' : 'Customer Onboarding';
    }
    var focusTarget = document.getElementById(isAgent ? 'regShopName' : 'custFullName');
    if (focusTarget) focusTarget.focus();
}

function wireRegisterValidation(formId, rules, pwId, confirmId, confirmRuleIndex) {
    var form = document.getElementById(formId);
    if (!form) return;

    function validateRule(rule) {
        var inp = document.getElementById(rule.id);
        var warn = document.querySelector('[data-warn-for="' + rule.id + '"]');
        if (!inp || !warn) return true;
        var ok = rule.check(inp.value);
        inp.classList.toggle('is-invalid', !ok);
        warn.classList.toggle('show', !ok);
        return ok;
    }

    var pwInput = document.getElementById(pwId);
    var confirmInput = document.getElementById(confirmId);
    if (pwInput && confirmInput) {
        pwInput.addEventListener('input', function() {
            if (confirmInput.value.length > 0 || confirmInput.classList.contains('is-invalid')) {
                validateRule(rules[confirmRuleIndex]);
            }
        });
    }

    rules.forEach(function(rule) {
        var inp = document.getElementById(rule.id);
        if (!inp) return;
        inp.addEventListener('blur', function() {
            if (form.dataset.submitted === 'true' || inp.classList.contains('is-invalid')) {
                validateRule(rule);
            }
        });
        inp.addEventListener('input', function() {
            if (inp.classList.contains('is-invalid')) {
                validateRule(rule);
            }
        });
    });

    form.addEventListener('submit', function(e) {
        form.dataset.submitted = 'true';
        var firstBad = null;
        rules.forEach(function(rule) {
            if (!validateRule(rule) && !firstBad) {
                firstBad = document.getElementById(rule.id);
            }
        });
        if (firstBad) {
            e.preventDefault();
            firstBad.focus();
        }
    });

    return validateRule;
}

// Customer Registration Validation
wireRegisterValidation('customerRegisterForm', [
    { id: 'custFullName', check: function(v) { return v.trim().length > 0; } },
    { id: 'custMobile', check: function(v) { return /^\d{10}$/.test(v.trim()); } },
    { id: 'custEmail', check: function(v) { return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(v.trim()); } },
    { id: 'custPassword', check: function(v) { return v.length >= 8; } },
    { id: 'custConfirmPassword', check: function(v) {
        var pw = document.getElementById('custPassword');
        var warnText = document.getElementById('custConfirmWarnText');
        if (!v) {
            if (warnText) warnText.textContent = 'Please confirm your password.';
            return false;
        }
        if (!pw || v !== pw.value) {
            if (warnText) warnText.textContent = 'Passwords do not match.';
            return false;
        }
        return true;
    } }
], 'custPassword', 'custConfirmPassword', 4);

// Agent Registration Validation
var agentRules = [
    { id: 'regShopName', check: function(v) { return v.trim().length > 0; } },
    { id: 'regFullName', check: function(v) { return v.trim().length > 0; } },
    { id: 'regMobile', check: function(v) { return /^\d{10}$/.test(v.trim()); } },
    { id: 'regEmail', check: function(v) { return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(v.trim()); } },
    { id: 'regPassword', check: function(v) { return v.length >= 8; } },
    { id: 'regConfirmPassword', check: function(v) {
        var pw = document.getElementById('regPassword');
        var warnText = document.getElementById('confirmWarnText');
        if (!v) {
            if (warnText) warnText.textContent = 'Please confirm your password.';
            return false;
        }
        if (!pw || v !== pw.value) {
            if (warnText) warnText.textContent = 'Passwords do not match.';
            return false;
        }
        return true;
    } }
];

wireRegisterValidation('agentRegisterForm', agentRules, 'regPassword', 'regConfirmPassword', 5);

(function setupRememberMeRegister() {
    var configs = [
        {
            formId: 'agentRegisterForm',
            checkId: 'agentRegRememberMe',
            storageKey: 'eos_remember_reg_agent',
            loginKey: 'eos_remember_login_agent',
            emailId: 'regEmail',
            fields: ['regShopName', 'regLicenseNumber', 'regFullName', 'regMobile', 'regEmail']
        },
        {
            formId: 'customerRegisterForm',
            checkId: 'custRegRememberMe',
            storageKey: 'eos_remember_reg_customer',
            loginKey: 'eos_remember_login_customer',
            emailId: 'custEmail',
            fields: ['custFullName', 'custMobile', 'custEmail']
        }
    ];

    configs.forEach(function(cfg) {
        var form = document.getElementById(cfg.formId);
        var chk = document.getElementById(cfg.checkId);
        if (!form || !chk) return;

        try {
            var raw = localStorage.getItem(cfg.storageKey);
            if (raw) {
                var saved = JSON.parse(raw);
                chk.checked = true;
                cfg.fields.forEach(function(id) {
                    var el = document.getElementById(id);
                    if (el && saved[id] && !el.value) el.value = saved[id];
                });
            }
        } catch (ignored) {}

        form.addEventListener('submit', function(e) {
            if (e.defaultPrevented) return;
            try {
                if (chk.checked) {
                    var payload = {};
                    cfg.fields.forEach(function(id) {
                        var el = document.getElementById(id);
                        if (el) payload[id] = el.value.trim();
                    });
                    localStorage.setItem(cfg.storageKey, JSON.stringify(payload));
                    var emailEl = document.getElementById(cfg.emailId);
                    if (emailEl && emailEl.value.trim()) {
                        localStorage.setItem(cfg.loginKey, emailEl.value.trim().toLowerCase());
                    }
                } else {
                    localStorage.removeItem(cfg.storageKey);
                }
            } catch (ignored) {}
        });
    });
})();
</script>

</body>
</html>
