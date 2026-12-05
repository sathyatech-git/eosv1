<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1"/>
    <title>Dashboard | Esevai</title>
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
            --ease-fluid: cubic-bezier(0.22, 1, 0.36, 1);
            --shadow-card: 0 6px 20px -6px rgba(11, 46, 107, 0.12);
        }

        * { box-sizing: border-box; }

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

        h1, h2, h3, h4, .brand-title, .summary-value {
            font-family: var(--font-display);
            letter-spacing: -0.02em;
        }

        a { text-decoration: none; color: inherit; }

        .mono {
            font-family: var(--font-mono);
            font-variant-numeric: tabular-nums;
        }

        /* 1. Top White Header */
        .top-header {
            background: #ffffff;
            border-bottom: 1px solid var(--slate-200);
            height: 68px;
            padding: 0 24px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 16px;
            position: sticky;
            top: 0;
            z-index: 60;
            box-shadow: 0 2px 12px rgba(11, 46, 107, 0.05);
        }
        .header-left {
            display: flex;
            align-items: center;
            gap: 18px;
        }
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
        .brand {
            display: flex;
            align-items: center;
            gap: 11px;
        }
        .brand-logo { width: 44px; height: 44px; flex-shrink: 0; }
        .brand-title {
            font-size: 24px;
            font-weight: 800;
            color: var(--navy-900);
            line-height: 1;
            display: block;
        }
        .brand-sub {
            font-size: 11.5px;
            font-weight: 600;
            color: var(--slate-600);
            display: block;
            margin-top: 3px;
        }
        .header-divider { width: 1px; height: 34px; background: var(--slate-200); }
        .header-tagline {
            font-size: 14px;
            font-weight: 600;
            font-style: italic;
            color: var(--blue-600);
            white-space: nowrap;
        }
        .header-tagline span { margin: 0 6px; color: var(--slate-400); font-style: normal; }

        .header-right {
            display: flex;
            align-items: center;
            gap: 12px;
        }
        .notif-btn {
            position: relative;
            width: 38px;
            height: 38px;
            border-radius: 50%;
            border: 1px solid var(--slate-200);
            background: #f8fbff;
            color: var(--navy-900);
            display: inline-flex;
            align-items: center;
            justify-content: center;
            font-size: 17px;
            cursor: pointer;
        }
        .notif-badge {
            position: absolute;
            top: -3px;
            right: -3px;
            min-width: 18px;
            height: 18px;
            border-radius: 999px;
            background: #ef4444;
            color: #ffffff;
            font-size: 10.5px;
            font-weight: 700;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 0 5px;
            border: 2px solid #ffffff;
        }
        .user-welcome-pill {
            display: inline-flex;
            align-items: center;
            gap: 9px;
            padding: 4px 12px 4px 5px;
            border-radius: 999px;
            border: 1px solid var(--slate-200);
            background: #f8fbff;
        }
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
        }
        .user-welcome-text { line-height: 1.15; font-size: 12px; }
        .user-welcome-text span { display: block; color: var(--slate-500); font-size: 10.5px; }
        .user-welcome-text strong { color: var(--navy-900); font-weight: 700; }
        .btn-logout {
            padding: 8px 14px;
            border-radius: 10px;
            border: 1.5px solid var(--slate-200);
            background: #ffffff;
            color: var(--navy-900);
            font-size: 13px;
            font-weight: 600;
            display: inline-flex;
            align-items: center;
            gap: 6px;
            transition: all 0.2s;
        }
        .btn-logout:hover { border-color: #ef4444; color: #dc2626; }

        /* 2. App Shell */
        .app-shell {
            flex: 1;
            display: flex;
            min-height: 0;
        }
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
            transition: all 0.2s var(--ease-fluid);
        }
        .sidebar-item a i {
            font-size: 17px;
            width: 20px;
            text-align: center;
            color: #93c5fd;
        }
        .sidebar-item a:hover { background: rgba(255, 255, 255, 0.08); color: #ffffff; }
        .sidebar-item a.active {
            background: linear-gradient(90deg, #1358c8 0%, #0f4ab0 100%);
            color: #ffffff;
            font-weight: 700;
            border-left-color: #ffffff;
        }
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

        .flash-banner {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 12px;
            padding: 11px 16px;
            border-radius: 12px;
            font-size: 13.5px;
            font-weight: 600;
            background: #ecfdf5;
            border: 1px solid #a7f3d0;
            color: #065f46;
        }
        .flash-banner.error { background: #fef2f2; border-color: #fecaca; color: #991b1b; }
        .flash-close { background: none; border: none; font-size: 18px; color: inherit; cursor: pointer; }

        .welcome-banner {
            background: linear-gradient(105deg, #ffffff 0%, #e4f0ff 60%, #d2e6ff 100%);
            border: 1px solid #cfe0f7;
            border-radius: 16px;
            padding: 26px 30px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 18px;
            flex-wrap: wrap;
            box-shadow: var(--shadow-card);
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
            font-size: 12px;
            font-weight: 700;
            margin-bottom: 8px;
        }
        .welcome-banner h1 {
            margin: 0 0 4px 0;
            font-size: clamp(22px, 2.5vw, 28px);
            font-weight: 800;
            color: var(--navy-900);
        }
        .welcome-banner p {
            margin: 0;
            font-size: 14px;
            color: var(--slate-600);
            font-weight: 500;
        }
        .btn-banner {
            padding: 10px 18px;
            border-radius: 10px;
            background: linear-gradient(135deg, #165bc9, #0e449e);
            color: #ffffff;
            font-size: 13.5px;
            font-weight: 700;
            display: inline-flex;
            align-items: center;
            gap: 7px;
            box-shadow: 0 6px 16px -6px rgba(18, 84, 196, 0.55);
        }

        /* 3 Simple Summary Cards */
        .summary-grid {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 16px;
        }
        .summary-card {
            background: #ffffff;
            border: 1px solid var(--slate-200);
            border-radius: 14px;
            padding: 20px;
            box-shadow: var(--shadow-card);
            display: flex;
            align-items: center;
            gap: 14px;
        }
        .summary-circle {
            width: 48px;
            height: 48px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 20px;
            color: #ffffff;
            flex-shrink: 0;
        }
        .summary-label {
            font-size: 11.5px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.4px;
            color: var(--slate-500);
        }
        .summary-value {
            font-size: 17px;
            font-weight: 800;
            color: var(--navy-900);
            margin: 2px 0;
        }
        .summary-sub { font-size: 12.5px; color: var(--slate-500); }

        /* Account & Quick Workspace Card */
        .panel-grid {
            display: grid;
            grid-template-columns: 1.35fr 1fr;
            gap: 16px;
        }
        .info-card {
            background: #ffffff;
            border: 1px solid var(--slate-200);
            border-radius: 14px;
            overflow: hidden;
            box-shadow: var(--shadow-card);
        }
        .info-card-header {
            background: linear-gradient(90deg, #0b2e6b 0%, #1248a3 100%);
            color: #ffffff;
            padding: 12px 18px;
        }
        .info-card-header h2 {
            margin: 0;
            font-size: 15px;
            font-weight: 700;
            display: flex;
            align-items: center;
            gap: 8px;
        }
        .info-card-body { padding: 14px 18px; }
        .detail-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 10px 0;
            border-bottom: 1px solid var(--slate-100);
            font-size: 13.5px;
            gap: 12px;
        }
        .detail-row:last-child { border-bottom: none; }
        .detail-key { color: var(--slate-500); font-weight: 500; }
        .detail-val { color: var(--navy-900); font-weight: 700; text-align: right; }
        .status-pill {
            display: inline-flex;
            align-items: center;
            padding: 3px 10px;
            border-radius: 999px;
            font-size: 11.5px;
            font-weight: 700;
            background: #ecfdf5;
            color: #15803d;
            border: 1px solid #bbf7d0;
        }

        .action-list {
            display: flex;
            flex-direction: column;
            gap: 10px;
        }
        .action-item {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 11px 14px;
            border-radius: 10px;
            background: #f8fbff;
            border: 1px solid var(--slate-200);
            font-size: 13.5px;
            font-weight: 600;
            color: var(--navy-900);
            transition: all 0.2s;
        }
        .action-item:hover {
            border-color: var(--blue-600);
            color: var(--blue-600);
            background: #ffffff;
        }
        .action-item span { display: inline-flex; align-items: center; gap: 9px; }
        .action-item i.bi-grid-fill,
        .action-item i.bi-house-door-fill,
        .action-item i.bi-box-arrow-right { color: var(--blue-600); }
        .btn-create-job-only {
            width: 100%;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 10px;
            padding: 13px 20px;
            border-radius: 12px;
            background: linear-gradient(135deg, #165bc9, #0b2e6b);
            color: #ffffff;
            font-size: 14.5px;
            font-weight: 700;
            box-shadow: 0 10px 22px -8px rgba(11, 46, 107, 0.55);
            transition: filter 0.2s, transform 0.15s;
        }
        .btn-create-job-only:hover {
            filter: brightness(1.06);
            transform: translateY(-1px);
            color: #ffffff;
        }

        /* Admin Approval Table */
        .approval-card-header {
            background: linear-gradient(90deg, #0b2e6b 0%, #1248a3 100%);
            color: #ffffff;
            padding: 12px 18px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 12px;
        }
        .approval-card-header h2 {
            margin: 0;
            font-size: 15px;
            font-weight: 700;
            display: flex;
            align-items: center;
            gap: 8px;
        }
        .pending-count-badge {
            background: #f97316;
            color: #ffffff;
            font-size: 11.5px;
            font-weight: 700;
            padding: 3px 10px;
            border-radius: 999px;
        }
        .table-wrap { width: 100%; overflow-x: auto; }
        .approval-table {
            width: 100%;
            border-collapse: collapse;
            font-size: 13px;
        }
        .approval-table th {
            text-align: left;
            padding: 10px 12px;
            font-size: 11.5px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.4px;
            color: var(--slate-500);
            background: #f8fbff;
            border-bottom: 1px solid var(--slate-200);
        }
        .approval-table td {
            padding: 12px;
            border-bottom: 1px solid var(--slate-100);
            vertical-align: middle;
        }
        .approval-table tr:last-child td { border-bottom: none; }
        .status-pill.pending { background: #fffbeb; color: #b45309; border-color: #fde68a; }
        .status-pill.rejected { background: #fef2f2; color: #b91c1c; border-color: #fecaca; }
        .btn-row-actions { display: inline-flex; gap: 7px; align-items: center; }
        .btn-approve, .btn-reject {
            padding: 6px 12px;
            border-radius: 8px;
            font-size: 12px;
            font-weight: 700;
            border: none;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 5px;
            transition: filter 0.2s, transform 0.15s;
        }
        .btn-approve { background: #16a34a; color: #ffffff; }
        .btn-reject { background: #fef2f2; color: #dc2626; border: 1px solid #fecaca; }
        .btn-disapprove { background: #fffbeb; color: #b45309; border: 1px solid #fde68a; }
        .btn-delete { background: #dc2626; color: #ffffff; }
        .btn-disapprove, .btn-delete {
            padding: 6px 12px;
            border-radius: 8px;
            font-size: 12px;
            font-weight: 700;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 5px;
            transition: filter 0.2s, transform 0.15s;
        }
        .btn-delete { border: none; }
        .btn-approve:hover, .btn-reject:hover, .btn-disapprove:hover, .btn-delete:hover {
            filter: brightness(0.95);
            transform: translateY(-1px);
        }
        .filter-bar {
            display: flex;
            align-items: center;
            gap: 6px;
            flex-wrap: wrap;
        }
        .filter-chip {
            border: 1px solid rgba(255, 255, 255, 0.25);
            background: rgba(255, 255, 255, 0.1);
            color: #dbeafe;
            padding: 4px 11px;
            border-radius: 999px;
            font-size: 11.5px;
            font-weight: 700;
            cursor: pointer;
            transition: all 0.2s;
        }
        .filter-chip:hover { background: rgba(255, 255, 255, 0.2); color: #ffffff; }
        .filter-chip.active { background: #ffffff; color: var(--navy-900); border-color: #ffffff; }
        .confirm-backdrop {
            position: fixed;
            inset: 0;
            background: rgba(6, 26, 62, 0.55);
            backdrop-filter: blur(4px);
            display: none;
            align-items: center;
            justify-content: center;
            padding: 18px;
            z-index: 120;
        }
        .confirm-backdrop.show { display: flex; }
        .confirm-modal {
            background: #ffffff;
            border: 1px solid var(--slate-200);
            border-radius: 16px;
            max-width: 420px;
            width: 100%;
            padding: 24px;
            box-shadow: 0 24px 50px rgba(6, 26, 62, 0.35);
        }
        .confirm-modal h3 { margin: 0 0 8px 0; font-size: 18px; font-weight: 800; color: var(--navy-900); }
        .confirm-modal p { margin: 0 0 18px 0; font-size: 13.5px; color: var(--slate-600); line-height: 1.5; }
        .confirm-actions { display: flex; justify-content: flex-end; gap: 10px; }
        .btn-cancel-modal {
            padding: 8px 15px;
            border-radius: 9px;
            border: 1px solid var(--slate-200);
            background: #ffffff;
            color: var(--navy-900);
            font-size: 13px;
            font-weight: 600;
            cursor: pointer;
        }
        .empty-state {
            text-align: center;
            padding: 26px 16px;
            color: var(--slate-500);
            font-size: 13.5px;
        }

        /* Bottom Dark Navy Footer */
        .site-footer {
            background: linear-gradient(90deg, #071e49 0%, #0b2e6b 100%);
            color: #cbd5e1;
            font-size: 12.5px;
            padding: 12px 24px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 10px;
        }
        .footer-links { display: flex; align-items: center; gap: 12px; }
        .footer-links a:hover { color: #ffffff; text-decoration: underline; }

        .preview-toast {
            position: fixed;
            bottom: 58px;
            right: 24px;
            background: var(--navy-900);
            color: #ffffff;
            padding: 10px 16px;
            border-radius: 10px;
            font-size: 13px;
            font-weight: 600;
            box-shadow: 0 12px 28px rgba(7, 30, 73, 0.35);
            display: none;
            align-items: center;
            gap: 8px;
            z-index: 90;
        }
        .preview-toast.show { display: flex; }

        @media (max-width: 980px) {
            .summary-grid, .panel-grid { grid-template-columns: 1fr; }
        }
        @media (max-width: 900px) {
            .header-divider, .header-tagline { display: none; }
            .mobile-nav-toggle { display: inline-flex; }
            .sidebar {
                position: fixed;
                top: 68px;
                bottom: 0;
                left: 0;
                z-index: 70;
                transform: translateX(-100%);
                transition: transform 0.25s var(--ease-fluid);
            }
            .sidebar.open { transform: translateX(0); }
        }
        @media (max-width: 560px) {
            .user-welcome-pill { display: none; }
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
            <svg class="brand-logo" viewBox="0 0 64 64" fill="none" aria-hidden="true">
                <path d="M12 34C12 20 22 10 34 10C43 10 50 15 53 23" stroke="#f97316" stroke-width="5.5" stroke-linecap="round"/>
                <path d="M52 30C52 44 42 54 30 54C21 54 14 49 11 41" stroke="#1254c4" stroke-width="5.5" stroke-linecap="round"/>
                <circle cx="25" cy="24" r="4.5" fill="#f97316"/>
                <circle cx="39" cy="24" r="4.5" fill="#0b2e6b"/>
                <path d="M18 39C19 33 23 30 26 30C29 30 31 32 32 34C33 32 35 30 38 30C41 30 45 33 46 39" stroke="#0b2e6b" stroke-width="4" stroke-linecap="round"/>
            </svg>
            <div>
                <span class="brand-title">Esevai</span>
                <span class="brand-sub">Online Services Management System</span>
            </div>
        </a>

        <div class="header-divider"></div>
        <div class="header-tagline">
            Access <span>&bull;</span> Apply <span>&bull;</span> Track <span>&bull;</span> Get Service
        </div>
    </div>

    <div class="header-right">
        <g:if test="${isAdmin}">
            <button type="button" class="notif-btn" onclick="showPreviewToast('Notifications')" aria-label="Notifications">
                <i class="bi bi-bell"></i>
                <span class="notif-badge">3</span>
            </button>
        </g:if>

        <div class="user-welcome-pill">
            <span class="user-avatar-circle">${user?.fullName ? user.fullName.substring(0, 1).toUpperCase() : 'U'}</span>
            <span class="user-welcome-text">
                <span>Welcome,</span>
                <strong>${user?.fullName ?: user?.username}</strong>
            </span>
        </div>

        <a href="${createLink(controller: 'auth', action: 'logout')}" class="btn-logout">
            <i class="bi bi-box-arrow-right"></i> Logout
        </a>
    </div>
</header>

<div class="app-shell">
    <aside class="sidebar" id="appSidebar">
        <ul class="sidebar-menu">
            <li class="sidebar-item">
                <a href="${createLink(controller: 'home', action: 'dashboard')}" class="active"><i class="bi bi-speedometer2"></i> Dashboard</a>
            </li>
            <li class="sidebar-item">
                <a href="${createLink(controller: 'jobOrder', action: 'index')}"><i class="bi bi-clipboard-check-fill"></i> Job Orders</a>
            </li>
            <g:if test="${isAdmin}">
                <li class="sidebar-item">
                    <a href="${createLink(uri: '/')}"><i class="bi bi-house-door-fill"></i> Home</a>
                </li>
                <li class="sidebar-item">
                    <a href="javascript:void(0)" onclick="showPreviewToast('My Services')"><i class="bi bi-card-list"></i> My Services</a>
                </li>
                <li class="sidebar-item">
                    <a href="javascript:void(0)" onclick="showPreviewToast('Applications')"><i class="bi bi-file-earmark-text"></i> Applications</a>
                </li>
                <li class="sidebar-item">
                    <a href="javascript:void(0)" onclick="showPreviewToast('Notifications')"><i class="bi bi-bell-fill"></i> Notifications</a>
                </li>
                <li class="sidebar-item">
                    <a href="javascript:void(0)" onclick="showPreviewToast('Profile')"><i class="bi bi-person-fill"></i> Profile</a>
                </li>
                <li class="sidebar-item">
                    <a href="javascript:void(0)" onclick="showPreviewToast('Change Password')"><i class="bi bi-lock-fill"></i> Change Password</a>
                </li>
                <li class="sidebar-item">
                    <a href="javascript:void(0)" onclick="showPreviewToast('Help')"><i class="bi bi-question-circle-fill"></i> Help</a>
                </li>
            </g:if>
            <li class="sidebar-item">
                <a href="${createLink(controller: 'auth', action: 'logout')}"><i class="bi bi-box-arrow-right"></i> Logout</a>
            </li>
        </ul>
    </aside>

    <main class="main-canvas">
        <g:if test="${flash.message}">
            <div class="flash-banner">
                <span><i class="bi bi-check-circle-fill"></i> ${flash.message}</span>
                <button type="button" class="flash-close" onclick="this.parentElement.remove()" aria-label="Dismiss">&times;</button>
            </div>
        </g:if>
        <g:if test="${flash.error}">
            <div class="flash-banner error">
                <span><i class="bi bi-exclamation-triangle-fill"></i> ${flash.error}</span>
                <button type="button" class="flash-close" onclick="this.parentElement.remove()" aria-label="Dismiss">&times;</button>
            </div>
        </g:if>

        <section class="welcome-banner">
            <div>
                <div class="role-pill"><i class="bi bi-shield-check"></i> ${roleTitle}</div>
                <h1>Welcome, ${user?.fullName ?: user?.username}</h1>
                <p>
                    <g:if test="${shop}">
                        ${shop.shopName} &bull; Center Code: <span class="mono">${shop.shopCode}</span>
                    </g:if>
                    <g:else>
                        Esevai Portal &bull; System Administration Console
                    </g:else>
                </p>
            </div>
            <g:if test="${isAdmin}">
                <a href="${createLink(uri: '/')}" class="btn-banner">
                    <i class="bi bi-house-door"></i> Go to Home Portal
                </a>
            </g:if>
        </section>

        <section class="summary-grid">
            <div class="summary-card">
                <div class="summary-circle" style="background: linear-gradient(135deg, #2563eb, #1d4ed8);">
                    <i class="bi bi-person-badge"></i>
                </div>
                <div>
                    <div class="summary-label">Account Role</div>
                    <div class="summary-value">${roleTitle}</div>
                    <div class="summary-sub">Active session</div>
                </div>
            </div>

            <div class="summary-card">
                <div class="summary-circle" style="background: linear-gradient(135deg, #2dd4bf, #0d9488);">
                    <i class="bi bi-shop"></i>
                </div>
                <div>
                    <div class="summary-label">E-Sevai Center</div>
                    <div class="summary-value">${shop ? shop.shopName : 'Admin Console'}</div>
                    <div class="summary-sub">${shop ? (shop.district ?: 'Tamil Nadu') : 'Platform Management'}</div>
                </div>
            </div>

            <div class="summary-card">
                <div class="summary-circle" style="background: linear-gradient(135deg, #22c55e, #15803d);">
                    <i class="bi bi-check2-circle"></i>
                </div>
                <div>
                    <g:if test="${isAdmin}">
                        <div class="summary-label">Pending Approvals</div>
                        <div class="summary-value">${pendingShops?.size() ?: 0} Request${(pendingShops?.size() ?: 0) == 1 ? '' : 's'}</div>
                        <div class="summary-sub">${allShops?.size() ?: 0} total centers registered</div>
                    </g:if>
                    <g:else>
                        <div class="summary-label">Account Status</div>
                        <div class="summary-value">${user?.status ?: 'ACTIVE'}</div>
                        <div class="summary-sub">${shop ? ('Approval: ' + shop.approvalStatus) : 'Full Portal Access'}</div>
                    </g:else>
                </div>
            </div>
        </section>

        <g:if test="${isAdmin}">
            <section class="info-card">
                <div class="approval-card-header">
                    <h2><i class="bi bi-shop-window"></i> E-Sevai Shop Approval Requests</h2>
                    <div style="display: flex; align-items: center; gap: 10px; flex-wrap: wrap;">
                        <div class="filter-bar" id="shopFilterBar">
                            <button type="button" class="filter-chip active" data-status="ALL">All</button>
                            <button type="button" class="filter-chip" data-status="PENDING">Pending</button>
                            <button type="button" class="filter-chip" data-status="APPROVED">Approved</button>
                            <button type="button" class="filter-chip" data-status="REJECTED">Rejected</button>
                        </div>
                        <span class="pending-count-badge">${pendingShops?.size() ?: 0} Pending</span>
                    </div>
                </div>
                <div class="info-card-body" style="padding: 0;">
                    <g:if test="${allShops}">
                        <div class="table-wrap" id="shopsTableWrap">
                            <table class="approval-table" id="shopsApprovalTable">
                                <thead>
                                    <tr>
                                        <th>Center &amp; Code</th>
                                        <th>Owner &amp; Contact</th>
                                        <th>District</th>
                                        <th>Status</th>
                                        <th style="text-align: right;">Action</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <g:each in="${allShops}" var="s">
                                        <tr data-status="${s.approvalStatus}">
                                            <td>
                                                <div style="font-weight: 700; color: var(--navy-900);">${s.shopName}</div>
                                                <div class="mono" style="font-size: 11.5px; color: var(--slate-500);">${s.shopCode}</div>
                                            </td>
                                            <td>
                                                <div style="font-weight: 600;">${s.ownerName}</div>
                                                <div style="font-size: 12px; color: var(--slate-500);">${s.contactEmail ?: '-'} &bull; ${s.contactMobile ?: '-'}</div>
                                            </td>
                                            <td>${s.district ?: 'Tamil Nadu'}</td>
                                            <td>
                                                <span class="status-pill ${s.approvalStatus == 'PENDING' ? 'pending' : (s.approvalStatus == 'REJECTED' ? 'rejected' : '')}">
                                                    ${s.approvalStatus}
                                                </span>
                                            </td>
                                            <td style="text-align: right;">
                                                <div class="btn-row-actions">
                                                    <g:if test="${s.approvalStatus == 'PENDING'}">
                                                        <form action="${createLink(controller: 'home', action: 'approveShop', id: s.id)}" method="POST" style="margin: 0;">
                                                            <button type="submit" class="btn-approve">
                                                                <i class="bi bi-check-lg"></i> Approve
                                                            </button>
                                                        </form>
                                                        <form action="${createLink(controller: 'home', action: 'rejectShop', id: s.id)}" method="POST" style="margin: 0;">
                                                            <button type="submit" class="btn-reject">
                                                                <i class="bi bi-x-lg"></i> Reject
                                                            </button>
                                                        </form>
                                                    </g:if>
                                                    <g:elseif test="${s.approvalStatus == 'APPROVED'}">
                                                        <form action="${createLink(controller: 'home', action: 'disapproveShop', id: s.id)}" method="POST" style="margin: 0;">
                                                            <button type="submit" class="btn-disapprove">
                                                                <i class="bi bi-slash-circle"></i> Disapprove
                                                            </button>
                                                        </form>
                                                        <button type="button" class="btn-delete" onclick="openDeleteModal('${createLink(controller: 'home', action: 'deleteShop', id: s.id)}', '${s.shopName?.encodeAsJavaScript()}')">
                                                            <i class="bi bi-trash3"></i> Delete
                                                        </button>
                                                    </g:elseif>
                                                    <g:else>
                                                        <form action="${createLink(controller: 'home', action: 'approveShop', id: s.id)}" method="POST" style="margin: 0;">
                                                            <button type="submit" class="btn-approve">
                                                                <i class="bi bi-arrow-repeat"></i> Re-Approve
                                                            </button>
                                                        </form>
                                                        <button type="button" class="btn-delete" onclick="openDeleteModal('${createLink(controller: 'home', action: 'deleteShop', id: s.id)}', '${s.shopName?.encodeAsJavaScript()}')">
                                                            <i class="bi bi-trash3"></i> Delete
                                                        </button>
                                                    </g:else>
                                                </div>
                                            </td>
                                        </tr>
                                    </g:each>
                                </tbody>
                            </table>
                        </div>
                        <div class="empty-state" id="filteredEmptyState" style="display: none;">No records found</div>
                    </g:if>
                    <g:else>
                        <div class="empty-state">No records found</div>
                    </g:else>
                </div>
            </section>
        </g:if>

        <section class="panel-grid">
            <div class="info-card">
                <div class="info-card-header">
                    <h2><i class="bi bi-person-lines-fill"></i> Account &amp; Center Details</h2>
                </div>
                <div class="info-card-body">
                    <div class="detail-row">
                        <span class="detail-key">Full Name</span>
                        <span class="detail-val">${user?.fullName ?: 'Not Specified'}</span>
                    </div>
                    <div class="detail-row">
                        <span class="detail-key">Username / Email</span>
                        <span class="detail-val mono">${user?.username}</span>
                    </div>
                    <div class="detail-row">
                        <span class="detail-key">Role</span>
                        <span class="detail-val">${roleTitle}</span>
                    </div>
                    <g:if test="${shop}">
                        <div class="detail-row">
                            <span class="detail-key">Shop Code</span>
                            <span class="detail-val mono">${shop.shopCode}</span>
                        </div>
                        <div class="detail-row">
                            <span class="detail-key">Shop Approval</span>
                            <span class="detail-val"><span class="status-pill">${shop.approvalStatus}</span></span>
                        </div>
                    </g:if>
                    <div class="detail-row">
                        <span class="detail-key">Status</span>
                        <span class="detail-val"><span class="status-pill">${user?.status}</span></span>
                    </div>
                </div>
            </div>

            <div class="info-card">
                <div class="info-card-header">
                    <h2><i class="bi bi-lightning-charge-fill"></i> ${isAdmin ? 'Quick Actions' : 'Job Orders'}</h2>
                </div>
                <div class="info-card-body">
                    <g:if test="${isAdmin}">
                        <div class="action-list">
                            <a href="${createLink(uri: '/')}" class="action-item">
                                <span><i class="bi bi-house-door-fill"></i> Home Portal</span>
                                <i class="bi bi-chevron-right"></i>
                            </a>
                            <a href="javascript:void(0)" onclick="showPreviewToast('My Services')" class="action-item">
                                <span><i class="bi bi-grid-fill"></i> My Services</span>
                                <i class="bi bi-chevron-right"></i>
                            </a>
                            <a href="${createLink(controller: 'auth', action: 'logout')}" class="action-item">
                                <span><i class="bi bi-box-arrow-right"></i> Logout</span>
                                <i class="bi bi-chevron-right"></i>
                            </a>
                        </div>
                    </g:if>
                    <g:else>
                        <div style="display: flex; flex-direction: column; gap: 12px; padding: 6px 0;">
                            <p style="margin: 0; font-size: 13.5px; color: var(--slate-600); line-height: 1.5;">
                                Manage customer service requests and create new E-Sevai job orders from your center.
                            </p>
                            <a href="${createLink(controller: 'jobOrder', action: 'index')}" id="userCreateJobOrderBtn" class="btn-create-job-only">
                                <i class="bi bi-plus-circle-fill"></i> Create Job Order
                            </a>
                        </div>
                    </g:else>
                </div>
            </div>
        </section>
    </main>
</div>

<footer class="site-footer">
    <span>&copy; ${new java.text.SimpleDateFormat('yyyy').format(new Date())} Esevai. All rights reserved.</span>
    <div class="footer-links">
        <a href="javascript:void(0)" onclick="showPreviewToast('Privacy Policy')">Privacy Policy</a>
        <span>|</span>
        <a href="javascript:void(0)" onclick="showPreviewToast('Terms of Use')">Terms of Use</a>
        <span>|</span>
        <a href="javascript:void(0)" onclick="showPreviewToast('Contact Us')">Contact Us</a>
    </div>
</footer>

<div class="confirm-backdrop" id="deleteConfirmModal" role="dialog" aria-modal="true" aria-labelledby="deleteModalTitle">
    <div class="confirm-modal">
        <h3 id="deleteModalTitle"><i class="bi bi-exclamation-triangle-fill" style="color: #dc2626;"></i> Delete Customer &amp; Shop?</h3>
        <p id="deleteModalMessage">Are you sure you want to permanently delete this shop and its linked user account?</p>
        <div class="confirm-actions">
            <button type="button" class="btn-cancel-modal" onclick="closeDeleteModal()">Cancel</button>
            <form id="deleteConfirmForm" method="POST" style="margin: 0;">
                <button type="submit" class="btn-delete">
                    <i class="bi bi-trash3"></i> Yes, Delete
                </button>
            </form>
        </div>
    </div>
</div>

<div class="preview-toast" id="previewToast">
    <i class="bi bi-info-circle-fill" style="color: #60a5fa;"></i>
    <span id="previewToastText">Coming soon</span>
</div>

<script>
    var filterChips = document.querySelectorAll('#shopFilterBar .filter-chip');
    var shopRows = document.querySelectorAll('#shopsApprovalTable tbody tr');
    var shopsTableWrap = document.getElementById('shopsTableWrap');
    var filteredEmptyState = document.getElementById('filteredEmptyState');
    for (var f = 0; f < filterChips.length; f++) {
        filterChips[f].addEventListener('click', function() {
            for (var k = 0; k < filterChips.length; k++) {
                filterChips[k].classList.remove('active');
            }
            this.classList.add('active');
            var status = this.getAttribute('data-status');
            var visibleCount = 0;
            for (var r = 0; r < shopRows.length; r++) {
                var rowStatus = shopRows[r].getAttribute('data-status');
                var showRow = (status === 'ALL' || rowStatus === status);
                shopRows[r].style.display = showRow ? '' : 'none';
                if (showRow) visibleCount++;
            }
            if (shopsTableWrap && filteredEmptyState) {
                shopsTableWrap.style.display = visibleCount > 0 ? '' : 'none';
                filteredEmptyState.style.display = visibleCount > 0 ? 'none' : '';
            }
        });
    }

    function openDeleteModal(actionUrl, shopName) {
        var modal = document.getElementById('deleteConfirmModal');
        var form = document.getElementById('deleteConfirmForm');
        var msg = document.getElementById('deleteModalMessage');
        if (form) form.action = actionUrl;
        if (msg) msg.textContent = 'Permanently delete "' + shopName + '" and its linked owner account? This cannot be undone.';
        if (modal) modal.classList.add('show');
    }

    function closeDeleteModal() {
        var modal = document.getElementById('deleteConfirmModal');
        if (modal) modal.classList.remove('show');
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
</script>

</body>
</html>
