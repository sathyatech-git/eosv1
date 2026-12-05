<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1"/>
    <title>Register E-Sevai Shop | Esevai</title>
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
            max-width: 1020px;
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
            width: 38%;
            background: linear-gradient(180deg, #0b2e6b 0%, #071e49 100%);
            color: #ffffff;
            padding: 24px 26px;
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
            padding: 10px 13px;
            border-radius: 13px;
            margin-bottom: 16px;
            box-shadow: 0 8px 20px -8px rgba(0, 0, 0, 0.35);
        }
        .brand-logo { width: 36px; height: 36px; flex-shrink: 0; }
        .aside-brand h4 { margin: 0; font-size: 19px; font-weight: 800; color: var(--navy-900); line-height: 1; }
        .aside-brand span { display: block; font-size: 11px; color: var(--slate-600); font-weight: 600; margin-top: 2px; }

        .aside-tagline {
            display: inline-block;
            font-size: 11.5px;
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
            padding: 9px 12px;
            border-radius: 11px;
            background: rgba(255, 255, 255, 0.08);
            border: 1px solid rgba(255, 255, 255, 0.14);
            margin-bottom: 8px;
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
            width: 62%;
            padding: 20px 30px;
            background: #ffffff;
            display: flex;
            flex-direction: column;
            justify-content: center;
        }

        .top-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 10px;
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
        .reg-title { font-size: 21px; font-weight: 800; margin: 0 0 2px 0; color: var(--navy-900); }
        .reg-subtitle { font-size: 12.5px; color: var(--slate-500); margin: 0 0 12px 0; }

        .input-grid-2 { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; }
        .input-box { margin-bottom: 9px; }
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
        .input-box select.is-placeholder {
            color: var(--slate-400);
        }
        .input-box select option {
            color: var(--navy-900);
        }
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
        .password-wrap {
            position: relative;
        }
        .password-wrap input {
            padding-right: 38px;
        }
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
        .password-wrap i.toggle-pass:hover {
            color: var(--blue-600);
        }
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

        .alert-error {
            background: #fef2f2;
            color: #b91c1c;
            border: 1px solid #fecaca;
            padding: 12px 14px;
            border-radius: 12px;
            margin-bottom: 16px;
            font-size: 13px;
            display: flex;
            align-items: flex-start;
            gap: 9px;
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
            margin-top: 2px;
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
            margin-top: 10px;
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
            .input-grid-2 { grid-template-columns: 1fr; }
        }
    </style>
</head>
<body>

<div class="reg-card-wrap">
    <div class="reg-sidebar">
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
                    <h4>Esevai</h4>
                    <span>Online Services Management System</span>
                </div>
            </div>

            <span class="aside-tagline">Access &bull; Apply &bull; Track &bull; Get Service</span>
            <h3>Join the E-Sevai Maiyam Network</h3>
            <p>Empowering citizen services with an integrated workflow for shop onboarding, job orders, and service delivery.</p>

            <div class="reg-feature">
                <i class="bi bi-shield-check"></i>
                <div>
                    <h5>Verified Citizen Network</h5>
                    <span>Official accreditation with Admin approval.</span>
                </div>
            </div>

            <div class="reg-feature">
                <i class="bi bi-briefcase"></i>
                <div>
                    <h5>Fast. Secure. Convenient.</h5>
                    <span>Process citizen applications with real-time tracking.</span>
                </div>
            </div>

            <div class="reg-feature">
                <i class="bi bi-people"></i>
                <div>
                    <h5>Center &amp; Staff Access</h5>
                    <span>Dedicated portal workspace for owners and staff.</span>
                </div>
            </div>
        </div>

        <div class="aside-footer">
            <span>Helpline: 1800-123-4567</span>
            <span>&copy; ${new java.text.SimpleDateFormat('yyyy').format(new Date())} Esevai</span>
        </div>
    </div>

    <div class="reg-main">
        <div class="top-row">
            <a href="${createLink(uri: '/')}" class="back-link">
                <i class="bi bi-arrow-left"></i> Back to Home
            </a>
            <span class="onboarding-pill">Shop Onboarding</span>
        </div>

        <h2 class="reg-title">Register E-Sevai Shop</h2>
        <p class="reg-subtitle">Enter your center &amp; owner details to submit for Admin approval</p>

        <g:if test="${flash.error}">
            <div class="alert-error">
                <i class="bi bi-exclamation-triangle-fill"></i>
                <span>${flash.error}</span>
            </div>
        </g:if>

        <form action="${createLink(controller: 'user', action: 'saveRegistration')}" method="POST" id="registerForm" novalidate>
            <div class="input-grid-2">
                <div class="input-box">
                    <label>E-Sevai Shop Name <span style="color: #dc2626;">*</span></label>
                    <input type="text" id="regShopName" name="shopName" placeholder="e.g. Guindy E-Sevai Maiyam" required autofocus />
                    <div class="field-warning" data-warn-for="regShopName" role="alert">
                        <i class="bi bi-exclamation-triangle-fill"></i>
                        <span>Please enter your E-Sevai shop name.</span>
                    </div>
                </div>
                <div class="input-box">
                    <label>License / Registration No.</label>
                    <input type="text" name="licenseNumber" placeholder="e.g. TN-ESEVAI-9021" />
                </div>
            </div>

            <div class="input-grid-2">
                <div class="input-box">
                    <label>Owner Full Name <span style="color: #dc2626;">*</span></label>
                    <input type="text" id="regFullName" name="fullName" placeholder="e.g. K. Senthil Nathan" required />
                    <div class="field-warning" data-warn-for="regFullName" role="alert">
                        <i class="bi bi-exclamation-triangle-fill"></i>
                        <span>Please enter the owner's full name.</span>
                    </div>
                </div>
                <div class="input-box">
                    <label>Mobile Number <span style="color: #dc2626;">*</span></label>
                    <input type="tel" id="regMobile" name="mobile" placeholder="10-digit mobile" required />
                    <div class="field-warning" data-warn-for="regMobile" role="alert">
                        <i class="bi bi-exclamation-triangle-fill"></i>
                        <span>Please enter a valid 10-digit mobile number.</span>
                    </div>
                </div>
            </div>

            <div class="input-grid-2">
                <div class="input-box">
                    <label>Official Email Address <span style="color: #dc2626;">*</span></label>
                    <input type="email" id="regEmail" name="email" placeholder="owner@example.com" required />
                    <div class="field-warning" data-warn-for="regEmail" role="alert">
                        <i class="bi bi-exclamation-triangle-fill"></i>
                        <span>Please enter a valid email address.</span>
                    </div>
                </div>
                <div class="input-box">
                    <label>District <span style="color: #dc2626;">*</span></label>
                    <select id="regDistrict" name="district" class="is-placeholder" required>
                        <option value="" disabled selected>Select district</option>
                        <option value="Ariyalur">Ariyalur</option>
                        <option value="Chengalpattu">Chengalpattu</option>
                        <option value="Chennai">Chennai</option>
                        <option value="Coimbatore">Coimbatore</option>
                        <option value="Cuddalore">Cuddalore</option>
                        <option value="Dharmapuri">Dharmapuri</option>
                        <option value="Dindigul">Dindigul</option>
                        <option value="Erode">Erode</option>
                        <option value="Kallakurichi">Kallakurichi</option>
                        <option value="Kanchipuram">Kanchipuram</option>
                        <option value="Kanyakumari">Kanyakumari</option>
                        <option value="Karur">Karur</option>
                        <option value="Krishnagiri">Krishnagiri</option>
                        <option value="Madurai">Madurai</option>
                        <option value="Mayiladuthurai">Mayiladuthurai</option>
                        <option value="Nagapattinam">Nagapattinam</option>
                        <option value="Namakkal">Namakkal</option>
                        <option value="Nilgiris">Nilgiris</option>
                        <option value="Perambalur">Perambalur</option>
                        <option value="Pudukkottai">Pudukkottai</option>
                        <option value="Ramanathapuram">Ramanathapuram</option>
                        <option value="Ranipet">Ranipet</option>
                        <option value="Salem">Salem</option>
                        <option value="Sivaganga">Sivaganga</option>
                        <option value="Tenkasi">Tenkasi</option>
                        <option value="Thanjavur">Thanjavur</option>
                        <option value="Theni">Theni</option>
                        <option value="Thoothukudi">Thoothukudi</option>
                        <option value="Tiruchirappalli">Tiruchirappalli</option>
                        <option value="Tirunelveli">Tirunelveli</option>
                        <option value="Tirupathur">Tirupathur</option>
                        <option value="Tiruppur">Tiruppur</option>
                        <option value="Tiruvallur">Tiruvallur</option>
                        <option value="Tiruvannamalai">Tiruvannamalai</option>
                        <option value="Tiruvarur">Tiruvarur</option>
                        <option value="Vellore">Vellore</option>
                        <option value="Viluppuram">Viluppuram</option>
                        <option value="Virudhunagar">Virudhunagar</option>
                    </select>
                    <div class="field-warning" data-warn-for="regDistrict" role="alert">
                        <i class="bi bi-exclamation-triangle-fill"></i>
                        <span>Please select your district.</span>
                    </div>
                </div>
            </div>

            <div class="input-grid-2">
                <div class="input-box">
                    <label>Create Password <span style="color: #dc2626;">*</span></label>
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
                    <label>Confirm Password <span style="color: #dc2626;">*</span></label>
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

            <div class="input-box">
                <label>Shop Address</label>
                <input type="text" name="address" placeholder="Door No, Street, Landmark" />
            </div>

            <button type="submit" class="btn-register-submit">
                Submit for Admin Approval <i class="bi bi-arrow-right"></i>
            </button>

            <div class="card-bottom-link">
                Already registered? <g:link controller="auth" action="login">Login here</g:link>
            </div>
        </form>
    </div>
</div>

<script>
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

(function() {
    var form = document.getElementById('registerForm');
    var rules = [
        { id: 'regShopName', check: function(v) { return v.trim().length > 0; } },
        { id: 'regFullName', check: function(v) { return v.trim().length > 0; } },
        { id: 'regMobile', check: function(v) { return /^\d{10}$/.test(v.trim()); } },
        { id: 'regEmail', check: function(v) { return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(v.trim()); } },
        { id: 'regDistrict', check: function(v) { return v.trim().length > 0; } },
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

    var districtSel = document.getElementById('regDistrict');
    if (districtSel) {
        districtSel.addEventListener('change', function() {
            districtSel.classList.toggle('is-placeholder', !districtSel.value);
            if (form.dataset.submitted === 'true' || districtSel.classList.contains('is-invalid')) {
                validateRule(rules[4]);
            }
        });
    }

    var pwInput = document.getElementById('regPassword');
    var confirmInput = document.getElementById('regConfirmPassword');
    if (pwInput && confirmInput) {
        pwInput.addEventListener('input', function() {
            if (confirmInput.value.length > 0 || confirmInput.classList.contains('is-invalid')) {
                validateRule(rules[6]);
            }
        });
    }

    function validateRule(rule) {
        var inp = document.getElementById(rule.id);
        var warn = document.querySelector('[data-warn-for="' + rule.id + '"]');
        if (!inp || !warn) return true;
        var ok = rule.check(inp.value);
        inp.classList.toggle('is-invalid', !ok);
        warn.classList.toggle('show', !ok);
        return ok;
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

    if (form) {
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
    }
})();
</script>

</body>
</html>
