<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1"/>
    <title>Dashboard | EOS</title>
    <link rel="icon" href="${assetPath(src: 'eos-logo.png')}" type="image/png"/>
    <link rel="preconnect" href="https://fonts.googleapis.com"/>
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin/>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&family=JetBrains+Mono:wght@500;600;700&family=Plus+Jakarta+Sans:wght@600;700;800&display=swap" rel="stylesheet" media="print" onload="this.media='all'"/>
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
        html { scroll-behavior: smooth; overflow-x: clip; }

        body {
            margin: 0;
            padding: 0;
            font-family: var(--font-sans);
            background: var(--sky-bg);
            color: var(--text-dark);
            min-height: 100vh;
            overflow-x: clip;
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
        }
        .brand-logo { height: 54px; width: auto; object-fit: contain; flex-shrink: 0; }

        .header-right {
            display: flex;
            align-items: center;
            gap: 12px;
        }
        .profile-menu-wrap {
            position: relative;
        }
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
        .profile-caret {
            font-size: 12px;
            color: var(--slate-500);
            transition: transform 0.2s;
        }
        .profile-menu-trigger[aria-expanded="true"] .profile-caret {
            transform: rotate(180deg);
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
        .profile-dropdown-divider {
            height: 1px;
            background: var(--slate-100);
            margin: 4px 0;
        }
        .profile-dropdown-item.is-danger { color: #dc2626; }
        .profile-dropdown-item.is-danger i { color: #dc2626; }
        .profile-dropdown-item.is-danger:hover { background: #fef2f2; color: #b91c1c; }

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
            transition: background 0.22s ease, color 0.22s ease, transform 0.26s var(--ease-fluid), border-color 0.22s ease;
        }
        .sidebar-item a i {
            font-size: 17px;
            width: 20px;
            text-align: center;
            color: #93c5fd;
            transition: transform 0.24s var(--ease-fluid), color 0.2s ease;
        }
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

        @keyframes dashFadeUp {
            from { opacity: 0; transform: translateY(12px); }
            to { opacity: 1; transform: translateY(0); }
        }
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
            animation: dashFadeUp 0.48s var(--ease-fluid) backwards;
        }
        .welcome-banner-left {
            display: flex;
            align-items: center;
            gap: 14px;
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
            overflow: visible;
            box-shadow: var(--shadow-card);
        }
        .info-card-header {
            background: linear-gradient(90deg, #0b2e6b 0%, #1248a3 100%);
            color: #ffffff;
            padding: 12px 18px;
            border-radius: 13px 13px 0 0;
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
            border-radius: 13px 13px 0 0;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 12px;
            flex-wrap: wrap;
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
            padding: 4px 10px;
            border-radius: 999px;
            white-space: nowrap;
        }
        .table-wrap { width: 100%; overflow-x: auto; border-radius: 0 0 13px 13px; }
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
        .hdr-filter-bar {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            flex-wrap: wrap;
        }
        .eos-select {
            position: relative;
            width: auto;
        }
        .eos-native-select {
            position: absolute;
            inset: 0;
            width: 100%;
            height: 100%;
            opacity: 0;
            pointer-events: none;
            margin: 0;
        }
        .eos-select-trigger {
            width: auto;
            height: 32px;
            padding: 0 11px;
            border: 1px solid rgba(255, 255, 255, 0.28);
            border-radius: 999px;
            background: rgba(255, 255, 255, 0.14);
            color: #ffffff;
            font-family: inherit;
            font-size: 12px;
            font-weight: 700;
            display: inline-flex;
            align-items: center;
            justify-content: space-between;
            gap: 7px;
            cursor: pointer;
            text-align: left;
            outline: none;
            transition: border-color 0.22s ease, background-color 0.22s ease;
        }
        .eos-select-trigger:hover,
        .eos-select.open .eos-select-trigger,
        .eos-select-trigger:focus-visible {
            background: rgba(255, 255, 255, 0.24);
            border-color: rgba(255, 255, 255, 0.72);
        }
        .eos-select-caret {
            font-size: 11px;
            color: #ffffff;
            flex-shrink: 0;
            transition: transform 0.24s var(--ease-fluid);
        }
        .eos-select.open .eos-select-caret { transform: rotate(180deg); }
        .eos-select-menu {
            position: absolute;
            top: calc(100% + 6px);
            left: 0;
            min-width: 100%;
            width: max-content;
            max-width: min(240px, calc(100vw - 32px));
            background: #ffffff;
            border: 1px solid #cbd9ee;
            border-radius: 14px;
            box-shadow: 0 20px 44px -12px rgba(11, 46, 107, 0.22), 0 4px 12px -2px rgba(11, 46, 107, 0.06);
            padding: 5px;
            display: none;
            opacity: 0;
            pointer-events: none;
            transform: translateY(-4px) scale(0.97);
            transform-origin: top center;
            transition: opacity 0.2s var(--ease-fluid), transform 0.26s var(--ease-fluid);
            will-change: transform, opacity;
            z-index: 220;
        }
        .eos-select.open .eos-select-menu {
            display: block;
            opacity: 1;
            pointer-events: auto;
            transform: translateY(0) scale(1);
        }
        .eos-select-option {
            width: 100%;
            border: none;
            background: transparent;
            color: var(--text-dark);
            font-family: inherit;
            font-size: 12.5px;
            font-weight: 600;
            padding: 7px 10px;
            border-radius: 8px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 10px;
            white-space: nowrap;
            cursor: pointer;
            text-align: left;
            transition: background 0.16s ease, color 0.16s ease;
        }
        .eos-select-option:hover { background: var(--sky-bg); color: var(--navy-900); }
        .eos-select-option.is-selected { background: #e8f1ff; color: var(--blue-600); font-weight: 700; }
        .eos-select-option i { font-size: 14px; opacity: 0; flex-shrink: 0; }
        .eos-select-option.is-selected i { opacity: 1; }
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
        form button[type="submit"]:disabled,
        form button[type="submit"].is-submitting {
            opacity: 0.72;
            cursor: not-allowed;
            pointer-events: none;
            transform: none;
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
            display: flex;
            align-items: center;
            gap: 8px;
            z-index: 90;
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
            animation: dashFadeUp 0.32s var(--ease-fluid);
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
            .summary-grid, .panel-grid { grid-template-columns: 1fr; }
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
                <a href="${createLink(controller: 'home', action: 'dashboard')}" class="active"><i class="bi bi-speedometer2"></i> Dashboard</a>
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
                    <li><a href="${createLink(controller: 'configuration', action: 'index', params: [section: 'gst', tab: 'gst'])}" style="padding:9px 14px 9px 36px; font-size:13px; color:#bfdbfe;"><i class="bi bi-percent" style="font-size:13px;"></i> Tax Details</a></li>
                </ul>
            </li>
        </ul>
    </aside>

    <main class="main-canvas">
        <section class="welcome-banner">
            <div class="welcome-banner-left">
                <button type="button" class="btn-back-arrow" onclick="goBackPage()" aria-label="Go Back" title="Go Back">
                    <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                        <polyline points="15 18 9 12 15 6"></polyline>
                    </svg>
                </button>
                <div>
                    <div class="role-pill"><i class="bi bi-shield-check"></i> ${roleTitle}</div>
                    <h1>Welcome, ${user?.fullName ?: user?.username}</h1>
                    <p>
                        <g:if test="${shop}">
                            ${shop.shopName} &bull; Center Code: <span class="mono">${shop.shopCode}</span>
                        </g:if>
                        <g:else>
                            EOS Portal &bull; ${isAdmin ? 'System Administration Console' : 'Customer Service Portal'}
                        </g:else>
                    </p>
                </div>
            </div>
            <a href="${createLink(controller: 'jobOrder', action: 'index', params: [showForm: 'true'])}" class="btn-banner">
                <i class="bi bi-plus-circle-fill"></i> Create Job Order
            </a>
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
                    <div class="summary-label">${shop ? 'E-Sevai Center' : (isAdmin ? 'Portal Console' : 'Account Type')}</div>
                    <div class="summary-value">${shop ? shop.shopName : (isAdmin ? 'Admin Console' : 'Customer Account')}</div>
                    <div class="summary-sub">${shop ? (shop.district ?: 'Tamil Nadu') : (isAdmin ? 'Platform Management' : 'Citizen Self-Service')}</div>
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
                    <div class="hdr-filter-bar">
                        <select id="shopStatusFilter" class="eos-enhance-select" aria-label="Filter approval requests by status">
                            <option value="ALL" selected>All Status</option>
                            <option value="PENDING">Pending</option>
                            <option value="APPROVED">Approved</option>
                            <option value="REJECTED">Rejected</option>
                        </select>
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
                                                <div style="font-weight: 600;">${s.fullName}</div>
                                                <div style="font-size: 12px; color: var(--slate-500);">${s.email ?: '-'} &bull; ${s.mobile ?: '-'}</div>
                                            </td>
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
    var cameFromAuth = ${flash.justLoggedIn ? 'true' : 'false'} || /\/(login|auth|register|user\/saveRegistration)(\/|\?|$)/i.test(document.referrer || '');
    function goBackPage() {
        if (cameFromAuth || window.history.length <= 1) {
            window.location.href = "${createLink(uri: '/')}";
        } else {
            window.history.back();
        }
    }

    var eosSelectInstances = [];
    function closeSelectInstance(wrap) {
        if (!wrap) return;
        wrap.classList.remove('open');
        var btn = wrap.querySelector('.eos-select-trigger');
        var menu = wrap.querySelector('.eos-select-menu');
        if (btn) btn.setAttribute('aria-expanded', 'false');
        if (menu) {
            if (wrap._closeTimer) clearTimeout(wrap._closeTimer);
            wrap._closeTimer = setTimeout(function() {
                if (!wrap.classList.contains('open')) {
                    menu.style.display = '';
                }
            }, 260);
        }
    }

    function closeAllEosSelects(exceptWrap) {
        for (var i = 0; i < eosSelectInstances.length; i++) {
            var inst = eosSelectInstances[i];
            if (inst !== exceptWrap && inst.classList.contains('open')) {
                closeSelectInstance(inst);
            }
        }
    }

    function initEosSelect(selectEl) {
        if (!selectEl || selectEl.dataset.eosEnhanced) return;
        selectEl.dataset.eosEnhanced = 'true';

        var wrap = document.createElement('div');
        wrap.className = 'eos-select';
        selectEl.parentNode.insertBefore(wrap, selectEl);
        wrap.appendChild(selectEl);
        selectEl.classList.add('eos-native-select');

        var trigger = document.createElement('button');
        trigger.type = 'button';
        trigger.className = 'eos-select-trigger';
        trigger.setAttribute('aria-haspopup', 'listbox');
        trigger.setAttribute('aria-expanded', 'false');

        var textSpan = document.createElement('span');
        textSpan.className = 'eos-select-text';
        var caret = document.createElement('i');
        caret.className = 'bi bi-chevron-down eos-select-caret';

        trigger.appendChild(textSpan);
        trigger.appendChild(caret);

        var menu = document.createElement('div');
        menu.className = 'eos-select-menu';
        menu.setAttribute('role', 'listbox');

        function renderOptions() {
            menu.innerHTML = '';
            var selectedOpt = selectEl.options[selectEl.selectedIndex];
            for (var i = 0; i < selectEl.options.length; i++) {
                var opt = selectEl.options[i];
                (function(optionEl) {
                    var itemBtn = document.createElement('button');
                    itemBtn.type = 'button';
                    itemBtn.className = 'eos-select-option' + (optionEl.selected ? ' is-selected' : '');
                    itemBtn.setAttribute('role', 'option');
                    itemBtn.setAttribute('aria-selected', optionEl.selected ? 'true' : 'false');

                    var optText = document.createElement('span');
                    optText.textContent = optionEl.textContent;
                    var checkIcon = document.createElement('i');
                    checkIcon.className = 'bi bi-check2';

                    itemBtn.appendChild(optText);
                    itemBtn.appendChild(checkIcon);

                    itemBtn.addEventListener('click', function(e) {
                        e.stopPropagation();
                        selectEl.value = optionEl.value;
                        selectEl.dispatchEvent(new Event('change', { bubbles: true }));
                        closeAllEosSelects();
                    });
                    menu.appendChild(itemBtn);
                })(opt);
            }
            if (selectedOpt) {
                textSpan.textContent = selectedOpt.textContent;
            }
        }

        trigger.addEventListener('click', function(e) {
            e.stopPropagation();
            if (typeof window.closeNotifMenu === 'function') window.closeNotifMenu();
            if (typeof window.closeProfileMenu === 'function') window.closeProfileMenu();
            var willOpen = !wrap.classList.contains('open');
            closeAllEosSelects(wrap);
            if (willOpen) {
                if (wrap._closeTimer) {
                    clearTimeout(wrap._closeTimer);
                    wrap._closeTimer = null;
                }
                menu.style.display = 'block';
                menu.style.left = '0';
                menu.style.right = 'auto';
                var rect = menu.getBoundingClientRect();
                if (rect.right > window.innerWidth - 14) {
                    menu.style.left = 'auto';
                    menu.style.right = '0';
                }
                menu.offsetHeight;
                wrap.classList.add('open');
                trigger.setAttribute('aria-expanded', 'true');
            } else {
                closeSelectInstance(wrap);
            }
        });

        selectEl.addEventListener('change', renderOptions);
        wrap.appendChild(trigger);
        wrap.appendChild(menu);
        eosSelectInstances.push(wrap);
        renderOptions();
    }

    var shopStatusSelect = document.getElementById('shopStatusFilter');
    if (shopStatusSelect) initEosSelect(shopStatusSelect);

    var shopRows = document.querySelectorAll('#shopsApprovalTable tbody tr');
    var shopsTableWrap = document.getElementById('shopsTableWrap');
    var filteredEmptyState = document.getElementById('filteredEmptyState');
    if (shopStatusSelect) {
        shopStatusSelect.addEventListener('change', function() {
            var status = this.value;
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

    document.addEventListener('click', function(e) {
        if (!e.target.closest('.eos-select')) {
            closeAllEosSelects();
        }
    });
    document.addEventListener('keydown', function(e) {
        if (e.key === 'Escape') {
            closeAllEosSelects();
        }
    });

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
        closeAllEosSelects();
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

    (function protectDashboardFormMultiTap() {
        var postForms = document.querySelectorAll('form[method="POST"]');
        for (var i = 0; i < postForms.length; i++) {
            (function(form) {
                form.addEventListener('submit', function(e) {
                    if (form.dataset.submitting === 'true') {
                        e.preventDefault();
                        return;
                    }
                    if (e.defaultPrevented) return;
                    form.dataset.submitting = 'true';
                    var submitBtn = form.querySelector('button[type="submit"], input[type="submit"]');
                    if (submitBtn) {
                        submitBtn.disabled = true;
                        submitBtn.classList.add('is-submitting');
                    }
                });
            })(postForms[i]);
        }
        window.addEventListener('pageshow', function() {
            for (var i = 0; i < postForms.length; i++) {
                var f = postForms[i];
                f.dataset.submitting = '';
                var btn = f.querySelector('button[type="submit"], input[type="submit"]');
                if (btn) {
                    btn.disabled = false;
                    btn.classList.remove('is-submitting');
                }
            }
        });
    })();
</script>

</body>
</html>
