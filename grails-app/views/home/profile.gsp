<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1"/>
    <title>My Profile | EOS</title>
    <link rel="icon" href="${assetPath(src: 'eos-logo.png')}" type="image/png"/>
    <link rel="preconnect" href="https://fonts.googleapis.com"/>
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin/>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&family=JetBrains+Mono:wght@500;600;700&family=Plus+Jakarta+Sans:wght@600;700;800&display=swap" rel="stylesheet"/>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css"/>
    <style>
        :root {
            --font-sans: 'Inter', 'Segoe UI', system-ui, -apple-system, Roboto, sans-serif;
            --font-display: 'Plus Jakarta Sans', 'Inter', 'Segoe UI', system-ui, sans-serif;
            --font-mono: 'JetBrains Mono', 'Cascadia Code', 'Consolas', monospace;
            --navy-950: #061a3e;
            --navy-900: #0b2e6b;
            --blue-600: #1254c4;
            --sky-bg: #eef4fc;
            --sky-soft: #dcebff;
            --slate-100: #f1f5f9;
            --slate-200: #dbe6f5;
            --slate-400: #94a3b8;
            --slate-500: #64748b;
            --slate-600: #475569;
            --text-dark: #0f254b;
            --ease-fluid: cubic-bezier(0.16, 1, 0.3, 1);
            --shadow-card: 0 6px 20px -6px rgba(11, 46, 107, 0.12);
        }

        * { box-sizing: border-box; }
        html { scroll-behavior: smooth; }
        body {
            margin: 0;
            padding: 0;
            font-family: var(--font-sans);
            background: var(--sky-bg);
            color: var(--text-dark);
            min-height: 100vh;
            display: flex;
            flex-direction: column;
            -webkit-font-smoothing: antialiased;
        }
        h1, h2, h3, h4, .brand-title {
            font-family: var(--font-display);
            letter-spacing: -0.02em;
        }
        a { text-decoration: none; color: inherit; }
        .mono { font-family: var(--font-mono); font-variant-numeric: tabular-nums; }

        /* Top White Header */
        .top-header {
            background: rgba(255, 255, 255, 0.92);
            backdrop-filter: blur(14px) saturate(160%);
            -webkit-backdrop-filter: blur(14px) saturate(160%);
            border-bottom: 1px solid rgba(219, 230, 245, 0.9);
            min-height: 68px;
            padding: 6px 24px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 16px;
            position: sticky;
            top: 0;
            z-index: 60;
            box-shadow: 0 4px 18px -6px rgba(11, 46, 107, 0.08);
        }
        .header-left { display: flex; align-items: center; gap: 18px; }
        .mobile-nav-toggle {
            display: none;
            width: 38px;
            height: 38px;
            border-radius: 10px;
            border: 1px solid var(--slate-200);
            background: #ffffff;
            color: var(--navy-900);
            font-size: 20px;
            align-items: center;
            justify-content: center;
            cursor: pointer;
        }
        .brand { display: flex; align-items: center; }
        .brand-logo { height: 54px; width: auto; object-fit: contain; flex-shrink: 0; }

        .header-right { display: flex; align-items: center; gap: 12px; }
        .profile-menu-wrap { position: relative; }
        .profile-menu-trigger {
            display: inline-flex;
            align-items: center;
            justify-content: space-between;
            gap: 10px;
            width: auto;
            min-width: 0;
            max-width: 216px;
            padding: 4px 13px 4px 5px;
            border-radius: 999px;
            border: 1px solid var(--slate-200);
            background: #f8fbff;
            cursor: pointer;
            font-family: var(--font-sans);
            transition: border-color 0.22s ease, background 0.22s ease, transform 0.24s var(--ease-fluid);
        }
        .profile-menu-trigger-left {
            display: inline-flex;
            align-items: center;
            gap: 9px;
            min-width: 0;
        }
        .profile-menu-trigger:hover {
            border-color: #93b8f3;
            background: #ffffff;
            transform: translateY(-1px);
        }
        .profile-menu-trigger:active { transform: scale(0.98); }
        .profile-menu-trigger[aria-expanded="true"] {
            border-color: #93b8f3;
            background: #e8f1ff;
        }
        .profile-caret { font-size: 12px; color: var(--slate-500); transition: transform 0.2s; }
        .profile-menu-trigger[aria-expanded="true"] .profile-caret { transform: rotate(180deg); }
        .user-avatar-circle {
            width: 32px;
            height: 32px;
            border-radius: 50%;
            background: var(--blue-600);
            color: #ffffff;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            font-size: 14px;
            font-weight: 700;
            flex-shrink: 0;
        }
        .user-welcome-text { line-height: 1.15; font-size: 12px; text-align: left; min-width: 0; }
        .user-welcome-text span { display: block; color: var(--slate-500); font-size: 10.5px; }
        .user-welcome-text strong {
            display: block;
            color: var(--navy-900);
            font-weight: 700;
            max-width: 128px;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }
        .profile-dropdown {
            position: absolute;
            top: 0;
            right: 0;
            width: 248px;
            min-width: 100%;
            max-width: calc(100vw - 28px);
            background: #ffffff;
            border: 1px solid #cbd9ee;
            border-radius: 21px;
            box-shadow: 0 22px 48px -12px rgba(11, 46, 107, 0.22), 0 6px 16px -4px rgba(11, 46, 107, 0.08);
            overflow: hidden;
            opacity: 0;
            visibility: hidden;
            pointer-events: none;
            transform: scale(0.92, 0.78) translateY(-4px);
            transform-origin: top right;
            transition: opacity 0.22s var(--ease-fluid), transform 0.3s var(--ease-fluid), visibility 0.3s;
            will-change: transform, opacity;
            z-index: 95;
        }
        .profile-dropdown.open {
            opacity: 1;
            visibility: visible;
            pointer-events: auto;
            transform: scale(1, 1) translateY(0);
        }
        .profile-dropdown-header-btn {
            width: 100%;
            border: none;
            border-bottom: 1px solid #e2ebf8;
            background: linear-gradient(180deg, #f8fbff 0%, #f1f6fd 100%);
            padding: 6px 12px 6px 6px;
            min-height: 44px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 10px;
            cursor: pointer;
            font-family: var(--font-sans);
            text-align: left;
            transition: background 0.16s;
        }
        .profile-dropdown-header-btn:hover { background: #eef4fc; }
        .profile-dropdown-header-left {
            display: flex;
            align-items: center;
            gap: 9px;
            min-width: 0;
            flex: 1;
        }
        .profile-dropdown-header-text { min-width: 0; flex: 1; }
        .profile-dropdown-header-text strong {
            display: block;
            font-size: 13px;
            font-weight: 700;
            color: var(--navy-900);
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }
        .profile-dropdown-header-text span {
            display: block;
            font-size: 11px;
            color: var(--slate-500);
            margin-top: 1px;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }
        .profile-dropdown-close-caret {
            width: 26px;
            height: 26px;
            border-radius: 50%;
            background: #ffffff;
            border: 1px solid #d5e2f5;
            color: var(--navy-900);
            display: inline-flex;
            align-items: center;
            justify-content: center;
            font-size: 12px;
            flex-shrink: 0;
            transition: background 0.16s, border-color 0.16s, color 0.16s;
        }
        .profile-dropdown-header-btn:hover .profile-dropdown-close-caret {
            background: #e8f1ff;
            border-color: #93b8f3;
            color: var(--blue-600);
        }
        .profile-dropdown-body { padding: 6px; }
        .profile-dropdown-item {
            width: 100%;
            border: none;
            background: transparent;
            color: var(--text-dark);
            font-family: var(--font-sans);
            font-size: 13px;
            font-weight: 600;
            padding: 9px 12px;
            border-radius: 9px;
            display: flex;
            align-items: center;
            gap: 9px;
            cursor: pointer;
            text-align: left;
            transition: background 0.16s, color 0.16s;
        }
        .profile-dropdown-item i { font-size: 15px; color: var(--blue-600); }
        .profile-dropdown-item:hover { background: var(--sky-bg); color: var(--navy-900); }
        .profile-dropdown-divider { height: 1px; background: var(--slate-100); margin: 4px 0; }
        .profile-dropdown-item.is-danger { color: #dc2626; }
        .profile-dropdown-item.is-danger i { color: #dc2626; }
        .profile-dropdown-item.is-danger:hover { background: #fef2f2; color: #b91c1c; }

        /* App Shell & Sidebar */
        .app-shell { flex: 1; display: flex; min-height: 0; }
        .sidebar {
            width: 215px;
            flex-shrink: 0;
            background: linear-gradient(180deg, #0b2e6b 0%, #071e49 100%);
            color: #dbeafe;
            padding: 16px 0;
            box-shadow: 4px 0 18px rgba(7, 30, 73, 0.14);
        }
        .sidebar-menu { list-style: none; margin: 0; padding: 0; }
        .sidebar-item a {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 12px 20px;
            font-size: 14px;
            font-weight: 500;
            color: #dbeafe;
            border-left: 3px solid transparent;
            transition: background 0.22s ease, color 0.22s ease, transform 0.26s var(--ease-fluid), border-color 0.22s ease;
        }
        .sidebar-item a i { font-size: 17px; width: 20px; text-align: center; color: #93c5fd; transition: transform 0.24s var(--ease-fluid), color 0.2s ease; }
        .sidebar-item a:hover { background: rgba(255, 255, 255, 0.08); color: #ffffff; transform: translateX(3px); }
        .sidebar-item a.active {
            background: linear-gradient(90deg, #1358c8 0%, #0f4ab0 100%);
            color: #ffffff;
            font-weight: 700;
            border-left-color: #ffffff;
        }
        .sidebar-item a.active:hover { transform: none; }
        .sidebar-item a.active i { color: #ffffff; }

        /* Main Canvas */
        .main-canvas {
            flex: 1;
            min-width: 0;
            padding: 22px 26px 28px;
            display: flex;
            flex-direction: column;
            gap: 20px;
        }

        @keyframes profileFadeUp {
            from { opacity: 0; transform: translateY(12px); }
            to { opacity: 1; transform: translateY(0); }
        }
        .profile-hero {
            background: linear-gradient(105deg, #ffffff 0%, #e4f0ff 60%, #d2e6ff 100%);
            border: 1px solid #cfe0f7;
            border-radius: 16px;
            padding: 24px 28px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 18px;
            flex-wrap: wrap;
            box-shadow: var(--shadow-card);
            animation: profileFadeUp 0.48s var(--ease-fluid) backwards;
        }
        .profile-hero-left {
            display: flex;
            align-items: center;
            gap: 16px;
        }
        .btn-back-arrow {
            background: transparent;
            border: none;
            color: var(--navy-900);
            padding: 4px 6px;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            transition: opacity 0.2s, transform 0.15s;
        }
        .btn-back-arrow:hover { opacity: 0.75; transform: translateX(-3px); }
        .profile-avatar-lg {
            width: 58px;
            height: 58px;
            border-radius: 50%;
            background: linear-gradient(135deg, #165bc9, #0b2e6b);
            color: #ffffff;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 24px;
            font-weight: 800;
            font-family: var(--font-display);
            flex-shrink: 0;
            box-shadow: 0 8px 18px -6px rgba(11, 46, 107, 0.45);
        }
        .role-pill {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 4px 12px;
            border-radius: 999px;
            background: rgba(18, 84, 196, 0.1);
            border: 1px solid rgba(18, 84, 196, 0.25);
            color: var(--blue-600);
            font-size: 11.5px;
            font-weight: 700;
            margin-bottom: 6px;
        }
        .profile-hero h1 {
            margin: 0 0 3px 0;
            font-size: clamp(20px, 2.3vw, 26px);
            font-weight: 800;
            color: var(--navy-900);
        }
        .profile-hero p {
            margin: 0;
            font-size: 13.5px;
            color: var(--slate-600);
            font-weight: 500;
        }

        .panel-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 18px;
        }
        .info-card {
            background: #ffffff;
            border: 1px solid var(--slate-200);
            border-radius: 16px;
            overflow: hidden;
            box-shadow: var(--shadow-card);
        }
        .info-card-header {
            background: linear-gradient(90deg, #0b2e6b 0%, #1248a3 100%);
            color: #ffffff;
            padding: 13px 18px;
        }
        .info-card-header h2 {
            margin: 0;
            font-size: 15.5px;
            font-weight: 700;
            display: flex;
            align-items: center;
            gap: 8px;
        }
        .info-card-body { padding: 18px 20px; }
        .detail-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 12px;
            padding: 10px 0;
            border-bottom: 1px solid var(--slate-100);
            font-size: 13.5px;
        }
        .detail-row:last-child { border-bottom: none; }
        .detail-key { color: var(--slate-500); font-weight: 500; }
        .detail-val { color: var(--navy-900); font-weight: 700; text-align: right; word-break: break-word; }

        .status-pill {
            display: inline-block;
            padding: 3px 10px;
            border-radius: 999px;
            font-size: 11.5px;
            font-weight: 700;
            background: #dcfce7;
            color: #166534;
        }
        .status-pill.pending { background: #fef3c7; color: #92400e; }
        .status-pill.rejected { background: #fee2e2; color: #b91c1c; }

        .btn-action-primary {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
            padding: 10px 18px;
            border-radius: 10px;
            background: linear-gradient(135deg, #165bc9, #0e449e);
            color: #ffffff;
            font-size: 13.5px;
            font-weight: 700;
            box-shadow: 0 6px 16px -6px rgba(18, 84, 196, 0.55);
            transition: filter 0.2s, transform 0.15s;
        }
        .btn-action-primary:hover { filter: brightness(1.06); transform: translateY(-1px); }

        .site-footer {
            background: linear-gradient(90deg, #071e49 0%, #0b2e6b 100%);
            color: #cbd5e1;
            font-size: 12.5px;
            padding: 13px 24px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 10px;
        }
        .footer-links { display: flex; align-items: center; gap: 10px; }
        .footer-links a:hover { color: #ffffff; text-decoration: underline; }

        .preview-toast {
            position: fixed;
            bottom: 22px;
            right: 22px;
            background: #061a3e;
            color: #ffffff;
            padding: 11px 16px;
            border-radius: 12px;
            font-size: 13px;
            font-weight: 600;
            box-shadow: 0 14px 30px rgba(7, 30, 73, 0.35);
            display: flex;
            align-items: center;
            gap: 8px;
            z-index: 100;
            opacity: 0;
            visibility: hidden;
            pointer-events: none;
            transform: translateY(10px) scale(0.96);
            transition: opacity 0.26s var(--ease-fluid), transform 0.28s var(--ease-fluid), visibility 0.28s;
        }
        .preview-toast.show {
            opacity: 1;
            visibility: visible;
            transform: translateY(0) scale(1);
        }

        .success-toast,
        .error-toast {
            position: fixed;
            top: 82px;
            right: 24px;
            padding: 12px 16px;
            border-radius: 12px;
            font-size: 13.5px;
            font-weight: 600;
            display: flex;
            align-items: center;
            gap: 10px;
            z-index: 250;
            max-width: 420px;
            animation: profileFadeUp 0.32s var(--ease-fluid);
            transition: opacity 0.28s var(--ease-fluid), transform 0.28s var(--ease-fluid);
        }
        .success-toast {
            background: #ecfdf5;
            border: 1px solid #6ee7b7;
            color: #065f46;
            box-shadow: 0 14px 30px -8px rgba(6, 95, 70, 0.28);
        }
        .error-toast {
            background: #fef2f2;
            border: 1px solid #fecaca;
            color: #991b1b;
            box-shadow: 0 14px 30px -8px rgba(153, 27, 27, 0.26);
        }
        .success-toast.hide,
        .error-toast.hide { opacity: 0; transform: translateY(-10px) scale(0.96); pointer-events: none; }
        @media (prefers-reduced-motion: reduce) {
            *, *::before, *::after {
                animation-duration: 0.01ms !important;
                animation-iteration-count: 1 !important;
                transition-duration: 0.01ms !important;
            }
        }
        .toast-close {
            background: none;
            border: none;
            color: inherit;
            font-size: 18px;
            line-height: 1;
            cursor: pointer;
            padding: 0 2px;
        }

        @media (max-width: 980px) {
            .panel-grid { grid-template-columns: 1fr; }
        }
        @media (max-width: 900px) {
            .mobile-nav-toggle { display: inline-flex; }
            .sidebar {
                position: fixed;
                top: 68px;
                bottom: 0;
                left: 0;
                z-index: 70;
                transform: translateX(-100%);
                transition: transform 0.34s var(--ease-fluid);
            }
            .sidebar.open { transform: translateX(0); }
        }
        @media (max-width: 760px) {
            .top-header { padding: 6px 14px; min-height: 60px; gap: 10px; }
            .header-left { gap: 10px; min-width: 0; }
            .brand-logo { height: 42px; }
            .header-right { gap: 8px; flex-shrink: 0; }
            .sidebar { top: 60px; }
        }
        @media (max-width: 560px) {
            .user-welcome-text, .profile-caret { display: none; }
            .profile-menu-trigger { min-width: 0; max-width: none; padding: 2px; border-radius: 50%; }
            .profile-dropdown {
                width: min(244px, calc(100vw - 28px));
                min-width: 224px;
                border-radius: 19px;
                transform-origin: calc(100% - 19px) 19px;
            }
            .profile-dropdown-header-btn { min-height: 40px; padding: 5px 10px 5px 5px; }
            .main-canvas { padding: 16px; }
        }
    </style>
</head>
<body>

<header class="top-header">
    <div class="header-left">
        <button type="button" class="mobile-nav-toggle" id="sidebarToggleBtn" aria-label="Toggle Menu">
            <i class="bi bi-list"></i>
        </button>

        <a href="${createLink(uri: '/')}" class="brand">
            <img src="${assetPath(src: 'eos-logo.png')}" alt="EOS - eSeva and Online Services - Access, Apply, Track, Get Service" class="brand-logo"/>
        </a>
    </div>

    <div class="header-right">
        <g:render template="/shared/headerNotifications"/>

        <div class="profile-menu-wrap" id="profileMenuWrap">
            <button type="button" class="profile-menu-trigger" id="profileMenuBtn" aria-haspopup="true" aria-expanded="false" onclick="toggleProfileMenu(event)">
                <span class="profile-menu-trigger-left">
                    <span class="user-avatar-circle">${user?.fullName ? user.fullName.substring(0, 1).toUpperCase() : 'U'}</span>
                    <span class="user-welcome-text">
                        <span>Welcome,</span>
                        <strong>${user?.fullName ?: user?.username}</strong>
                    </span>
                </span>
                <i class="bi bi-chevron-down profile-caret"></i>
            </button>

            <div class="profile-dropdown" id="profileDropdown" role="menu">
                <button type="button" class="profile-dropdown-header-btn" onclick="closeProfileMenu()" aria-label="Close profile menu">
                    <span class="profile-dropdown-header-left">
                        <span class="user-avatar-circle">${user?.fullName ? user.fullName.substring(0, 1).toUpperCase() : 'U'}</span>
                        <span class="profile-dropdown-header-text">
                            <strong>${user?.fullName ?: user?.username}</strong>
                            <span>${roleTitle}</span>
                        </span>
                    </span>
                    <span class="profile-dropdown-close-caret"><i class="bi bi-chevron-up"></i></span>
                </button>
                <div class="profile-dropdown-body">
                    <a href="${createLink(controller: 'home', action: 'profile')}" class="profile-dropdown-item" role="menuitem" onclick="closeProfileMenu()">
                        <i class="bi bi-person"></i> My Profile
                    </a>
                    <button type="button" class="profile-dropdown-item" role="menuitem" onclick="closeProfileMenu(); showPreviewToast('Help')">
                        <i class="bi bi-question-circle"></i> Help
                    </button>
                    <div class="profile-dropdown-divider"></div>
                    <a href="${createLink(controller: 'auth', action: 'logout')}" class="profile-dropdown-item is-danger" role="menuitem" onclick="closeProfileMenu()">
                        <i class="bi bi-box-arrow-right"></i> Logout
                    </a>
                </div>
            </div>
        </div>
    </div>
</header>

<div class="app-shell">
    <aside class="sidebar" id="appSidebar">
        <ul class="sidebar-menu">
            <li class="sidebar-item">
                <a href="${createLink(uri: '/')}"><i class="bi bi-house-door-fill"></i> Home</a>
            </li>
            <li class="sidebar-item">
                <a href="${createLink(controller: 'home', action: 'dashboard')}"><i class="bi bi-speedometer2"></i> Dashboard</a>
            </li>
            <li class="sidebar-item">
                <a href="${createLink(controller: 'jobOrder', action: 'index')}"><i class="bi bi-clipboard-check-fill"></i> Job Orders</a>
            </li>
            <li class="sidebar-item">
                <a href="javascript:void(0)" onclick="showPreviewToast('My Services')"><i class="bi bi-card-list"></i> My Services</a>
            </li>
            <li class="sidebar-item">
                <a href="javascript:void(0)" onclick="showPreviewToast('Applications')"><i class="bi bi-file-earmark-text"></i> Applications</a>
            </li>
            <li class="sidebar-item">
                <a href="javascript:void(0)" onclick="var sub=document.getElementById('cfgSubMenu'); var open=sub.style.display==='none'; sub.style.display=open?'block':'none'; document.querySelectorAll('.sidebar-item > a.active').forEach(function(a){a.classList.remove('active');}); this.classList.add('active');" style="justify-content: space-between;">
                    <span style="display:flex; align-items:center; gap:12px;"><i class="bi bi-sliders"></i> Configuration</span>
                    <i class="bi bi-chevron-down" style="font-size:12px; width:auto;"></i>
                </a>
                <ul id="cfgSubMenu" style="list-style:none; margin:0; padding:4px 0 6px 0; background:rgba(0,0,0,0.16); display:none;">
                    <li><a href="${createLink(controller: 'configuration', action: 'index', params: [section: 'price', tab: 'price'])}" style="padding:9px 14px 9px 36px; font-size:13px; color:#bfdbfe;"><i class="bi bi-currency-rupee" style="font-size:13px;"></i> Price Details</a></li>
                    <li><a href="${createLink(controller: 'configuration', action: 'index', params: [section: 'job', tab: 'master'])}" style="padding:9px 14px 9px 36px; font-size:13px; color:#bfdbfe;"><i class="bi bi-briefcase-fill" style="font-size:13px;"></i> Job Details</a></li>
                    <li><a href="${createLink(controller: 'configuration', action: 'index', params: [section: 'party', tab: 'party'])}" style="padding:9px 14px 9px 36px; font-size:13px; color:#bfdbfe;"><i class="bi bi-people-fill" style="font-size:13px;"></i> Party Details</a></li>
                    <li><a href="${createLink(controller: 'configuration', action: 'index', params: [section: 'gst', tab: 'price'])}" style="padding:9px 14px 9px 36px; font-size:13px; color:#bfdbfe;"><i class="bi bi-percent" style="font-size:13px;"></i> GST Details</a></li>
                </ul>
            </li>
        </ul>
    </aside>

    <main class="main-canvas">
        <section class="profile-hero">
            <div class="profile-hero-left">
                <button type="button" class="btn-back-arrow" onclick="goBackPage()" aria-label="Go Back" title="Go Back">
                    <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                        <polyline points="15 18 9 12 15 6"></polyline>
                    </svg>
                </button>
                <div class="profile-avatar-lg">
                    ${user?.fullName ? user.fullName.substring(0, 1).toUpperCase() : 'U'}
                </div>
                <div>
                    <div class="role-pill"><i class="bi bi-person-badge"></i> ${roleTitle}</div>
                    <h1>${user?.fullName ?: user?.username}</h1>
                    <p>${user?.email ?: user?.username}</p>
                </div>
            </div>
        </section>

        <section class="panel-grid">
            <div class="info-card">
                <div class="info-card-header">
                    <h2><i class="bi bi-person-lines-fill"></i> Account Details</h2>
                </div>
                <div class="info-card-body">
                    <div class="detail-row">
                        <span class="detail-key">Full Name</span>
                        <span class="detail-val">${user?.fullName ?: 'Not Specified'}</span>
                    </div>
                    <div class="detail-row">
                        <span class="detail-key">Username</span>
                        <span class="detail-val mono">${user?.username}</span>
                    </div>
                    <div class="detail-row">
                        <span class="detail-key">Email Address</span>
                        <span class="detail-val">${user?.email ?: 'Not Specified'}</span>
                    </div>
                    <div class="detail-row">
                        <span class="detail-key">Mobile Number</span>
                        <span class="detail-val mono">${user?.mobile ?: 'Not Specified'}</span>
                    </div>
                    <div class="detail-row">
                        <span class="detail-key">Account Role</span>
                        <span class="detail-val">${roleTitle}</span>
                    </div>
                    <div class="detail-row">
                        <span class="detail-key">Account Status</span>
                        <span class="detail-val"><span class="status-pill">${user?.status ?: 'ACTIVE'}</span></span>
                    </div>
                    <div class="detail-row">
                        <span class="detail-key">Last Login</span>
                        <span class="detail-val">${user?.lastLogin ? new java.text.SimpleDateFormat('dd MMM yyyy, hh:mm a').format(user.lastLogin) : 'Active Session'}</span>
                    </div>
                </div>
            </div>

            <div class="info-card">
                <g:if test="${shop}">
                    <div class="info-card-header">
                        <h2><i class="bi bi-shop-window"></i> Center Details</h2>
                    </div>
                    <div class="info-card-body">
                        <div class="detail-row">
                            <span class="detail-key">Center / Shop Name</span>
                            <span class="detail-val">${shop.shopName}</span>
                        </div>
                        <div class="detail-row">
                            <span class="detail-key">Center Code</span>
                            <span class="detail-val mono">${shop.shopCode}</span>
                        </div>
                        <div class="detail-row">
                            <span class="detail-key">Owner Name</span>
                            <span class="detail-val">${shop.fullName}</span>
                        </div>
                        <div class="detail-row">
                            <span class="detail-key">License / Reg. No.</span>
                            <span class="detail-val mono">${shop.licenseNumber ?: 'Not Provided'}</span>
                        </div>
                        <div class="detail-row">
                            <span class="detail-key">Shop Approval</span>
                            <span class="detail-val">
                                <span class="status-pill ${shop.approvalStatus == 'PENDING' ? 'pending' : (shop.approvalStatus == 'REJECTED' ? 'rejected' : '')}">
                                    ${shop.approvalStatus}
                                </span>
                            </span>
                        </div>
                        <div class="detail-row">
                            <span class="detail-key">Subscription</span>
                            <span class="detail-val">${shop.subscriptionPlan ?: 'STANDARD'} (${shop.permitted ? 'ACTIVE' : 'PENDING'})</span>
                        </div>
                    </div>
                </g:if>
                <g:else>
                    <div class="info-card-header">
                        <h2><i class="bi bi-shield-check"></i> Portal Access Summary</h2>
                    </div>
                    <div class="info-card-body">
                        <div class="detail-row">
                            <span class="detail-key">Account Type</span>
                            <span class="detail-val">${isAdmin ? 'System Administrator' : 'Customer Self-Service'}</span>
                        </div>
                        <div class="detail-row">
                            <span class="detail-key">Portal Access</span>
                            <span class="detail-val"><span class="status-pill">Enabled</span></span>
                        </div>
                        <div class="detail-row">
                            <span class="detail-key">Member Since</span>
                            <span class="detail-val">${user?.dateCreated ? new java.text.SimpleDateFormat('dd MMM yyyy').format(user.dateCreated) : '-'}</span>
                        </div>
                    </div>
                </g:else>
            </div>
        </section>
    </main>
</div>

<footer class="site-footer">
    <span>&copy; ${new java.text.SimpleDateFormat('yyyy').format(new Date())} EOS. All rights reserved.</span>
    <div class="footer-links">
        <a href="javascript:void(0)" onclick="showPreviewToast('Privacy Policy')">Privacy Policy</a>
        <span>|</span>
        <a href="javascript:void(0)" onclick="showPreviewToast('Terms of Use')">Terms of Use</a>
        <span>|</span>
        <a href="javascript:void(0)" onclick="showPreviewToast('Contact Us')">Contact Us</a>
    </div>
</footer>

<g:if test="${flash.message}">
    <div class="success-toast" id="successToast" role="status">
        <i class="bi bi-check-circle-fill"></i>
        <span>${flash.message}</span>
        <button type="button" class="toast-close" onclick="dismissSuccessToast()" aria-label="Dismiss">&times;</button>
    </div>
</g:if>
<g:if test="${flash.error}">
    <div class="error-toast" id="errorToast" role="alert">
        <i class="bi bi-exclamation-triangle-fill"></i>
        <span>${flash.error}</span>
        <button type="button" class="toast-close" onclick="dismissErrorToast()" aria-label="Dismiss">&times;</button>
    </div>
</g:if>

<div class="preview-toast" id="previewToast">
    <i class="bi bi-info-circle-fill" style="color: #60a5fa;"></i>
    <span id="previewToastText">Coming soon</span>
</div>

<script>
    function goBackPage() {
        if (window.history.length > 1) {
            window.history.back();
        } else {
            window.location.href = "${createLink(controller: 'home', action: 'dashboard')}";
        }
    }

    var sidebarToggleBtn = document.getElementById('sidebarToggleBtn');
    var appSidebar = document.getElementById('appSidebar');
    if (sidebarToggleBtn && appSidebar) {
        sidebarToggleBtn.addEventListener('click', function() {
            appSidebar.classList.toggle('open');
        });
    }

    var toastTimer = null;
    function showPreviewToast(label) {
        var toast = document.getElementById('previewToast');
        var text = document.getElementById('previewToastText');
        if (!toast || !text) return;
        text.textContent = label + ' — module coming soon';
        toast.classList.add('show');
        clearTimeout(toastTimer);
        toastTimer = setTimeout(function() {
            toast.classList.remove('show');
        }, 2200);
    }

    function dismissSuccessToast() {
        var el = document.getElementById('successToast');
        if (el) el.classList.add('hide');
    }
    var successToastEl = document.getElementById('successToast');
    if (successToastEl) {
        setTimeout(dismissSuccessToast, 3500);
    }
    function dismissErrorToast() {
        var el = document.getElementById('errorToast');
        if (el) el.classList.add('hide');
    }
    var errorToastEl = document.getElementById('errorToast');
    if (errorToastEl) {
        setTimeout(dismissErrorToast, 4500);
    }

    function toggleProfileMenu(e) {
        if (e) e.stopPropagation();
        if (typeof closeNotifMenu === 'function') closeNotifMenu();
        var btn = document.getElementById('profileMenuBtn');
        var menu = document.getElementById('profileDropdown');
        if (!btn || !menu) return;
        var willOpen = !menu.classList.contains('open');
        menu.classList.toggle('open', willOpen);
        btn.setAttribute('aria-expanded', willOpen ? 'true' : 'false');
    }

    function closeProfileMenu() {
        var btn = document.getElementById('profileMenuBtn');
        var menu = document.getElementById('profileDropdown');
        if (menu) menu.classList.remove('open');
        if (btn) btn.setAttribute('aria-expanded', 'false');
    }
    window.closeProfileMenu = closeProfileMenu;

    document.addEventListener('click', function(e) {
        var wrap = document.getElementById('profileMenuWrap');
        if (wrap && !wrap.contains(e.target)) {
            closeProfileMenu();
        }
    });
</script>

</body>
</html>
