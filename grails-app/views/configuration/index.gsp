<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1"/>
    <title>Configuration | EOS</title>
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
            --navy-800: #103f91;
            --blue-600: #1254c4;
            --blue-500: #2563eb;
            --saffron-500: #f97316;
            --sky-bg: #eef4fc;
            --sky-soft: #dcebff;
            --slate-900: #0f172a;
            --slate-700: #334155;
            --slate-600: #475569;
            --slate-500: #64748b;
            --slate-400: #94a3b8;
            --slate-200: #dbe6f5;
            --slate-100: #f1f5f9;
            --text-dark: #0f254b;
            --white: #ffffff;
            --ease-fluid: cubic-bezier(0.16, 1, 0.3, 1);
        }

        * { box-sizing: border-box; }
        html { scroll-behavior: smooth; overflow-x: clip; }
        body {
            margin: 0;
            padding: 0;
            font-family: var(--font-sans);
            background: var(--sky-bg);
            color: var(--text-dark);
            height: 100vh;
            overflow: hidden;
            display: flex;
            flex-direction: column;
            -webkit-font-smoothing: antialiased;
        }
        h1, h2, h3, h4 { font-family: var(--font-display); letter-spacing: -0.02em; }
        a { color: inherit; text-decoration: none; }
        .mono { font-family: var(--font-mono); font-variant-numeric: tabular-nums; }

        .top-header {
            position: sticky;
            top: 0;
            z-index: 60;
            min-height: 68px;
            background: rgba(255, 255, 255, 0.92);
            backdrop-filter: blur(14px) saturate(160%);
            -webkit-backdrop-filter: blur(14px) saturate(160%);
            border-bottom: 1px solid rgba(219, 230, 245, 0.9);
            box-shadow: 0 4px 18px -6px rgba(11, 46, 107, 0.08);
            padding: 6px 24px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 16px;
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
            min-width: 176px;
            max-width: 248px;
            padding: 5px 12px 5px 5px;
            border-radius: 999px;
            border: 1px solid var(--slate-200);
            background: #f8fbff;
            color: var(--navy-900);
            cursor: pointer;
            text-align: left;
            transition: background-color 0.24s ease, border-color 0.24s ease, box-shadow 0.24s ease;
        }
        .profile-menu-trigger:hover { background: #eef5ff; border-color: #93b8f3; }
        .profile-menu-trigger-left { display: flex; align-items: center; gap: 9px; min-width: 0; }
        .user-avatar-circle {
            width: 34px;
            height: 34px;
            border-radius: 50%;
            background: linear-gradient(135deg, #165bc9, #0b2e6b);
            color: #ffffff;
            font-size: 13.5px;
            font-weight: 700;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            flex-shrink: 0;
        }
        .user-welcome-text { display: flex; flex-direction: column; min-width: 0; line-height: 1.15; }
        .user-welcome-text span { font-size: 10.5px; color: var(--slate-500); font-weight: 500; }
        .user-welcome-text strong {
            font-size: 12.5px;
            color: var(--navy-900);
            font-weight: 700;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }
        .profile-caret { font-size: 12px; color: var(--slate-500); flex-shrink: 0; }

        .profile-dropdown {
            position: absolute;
            top: 0;
            right: 0;
            width: 100%;
            min-width: 228px;
            background: #ffffff;
            border: 1px solid #cbd9ee;
            border-radius: 22px;
            box-shadow: 0 22px 48px -12px rgba(11, 46, 107, 0.26), 0 4px 14px -2px rgba(11, 46, 107, 0.06);
            overflow: hidden;
            visibility: hidden;
            opacity: 0;
            pointer-events: none;
            transform: scale(0.92, 0.56);
            transform-origin: calc(100% - 22px) 22px;
            transition: transform 0.34s var(--ease-fluid), opacity 0.22s ease, visibility 0.34s;
            z-index: 95;
        }
        .profile-dropdown.open {
            visibility: visible;
            opacity: 1;
            pointer-events: auto;
            transform: scale(1, 1);
        }
        .profile-dropdown-header-btn {
            width: 100%;
            min-height: 44px;
            padding: 5px 12px 5px 5px;
            border: none;
            border-bottom: 1px solid var(--slate-200);
            background: #f8fbff;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 10px;
            cursor: pointer;
            text-align: left;
            font-family: inherit;
        }
        .profile-dropdown-header-left { display: flex; align-items: center; gap: 9px; min-width: 0; }
        .profile-dropdown-header-text { min-width: 0; line-height: 1.15; }
        .profile-dropdown-header-text strong {
            display: block;
            font-size: 12.5px;
            font-weight: 700;
            color: var(--navy-900);
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }
        .profile-dropdown-header-text span {
            display: block;
            font-size: 10.5px;
            color: var(--slate-500);
            font-weight: 500;
        }
        .profile-dropdown-close-caret { font-size: 12px; color: var(--blue-600); flex-shrink: 0; }
        .profile-dropdown-body { padding: 6px; }
        .profile-dropdown-item {
            width: 100%;
            display: flex;
            align-items: center;
            gap: 10px;
            padding: 9px 11px;
            border: none;
            border-radius: 10px;
            background: transparent;
            color: var(--text-dark);
            font-family: inherit;
            font-size: 13px;
            font-weight: 600;
            text-align: left;
            cursor: pointer;
        }
        .profile-dropdown-item:hover { background: var(--sky-bg); color: var(--navy-900); }
        .profile-dropdown-item.is-danger { color: #dc2626; }
        .profile-dropdown-item.is-danger:hover { background: #fef2f2; }
        .profile-dropdown-divider { height: 1px; background: var(--slate-200); margin: 4px 6px; }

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

        .main-canvas {
            flex: 1;
            min-width: 0;
            min-height: 0;
            overflow: hidden;
            padding: 22px 26px 22px;
            display: flex;
            flex-direction: column;
            gap: 18px;
        }
        .flash-banner {
            padding: 12px 16px;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 10px;
            background: #fef2f2;
            border: 1px solid #fecaca;
            color: #b91c1c;
            font-size: 13.5px;
            font-weight: 600;
        }
        .flash-close {
            background: none;
            border: none;
            font-size: 18px;
            cursor: pointer;
            color: inherit;
            opacity: 0.75;
        }
        .flash-close:hover { opacity: 1; }

        .info-card {
            background: #ffffff;
            border: 1px solid var(--slate-200);
            border-radius: 16px;
            overflow: visible;
            box-shadow: 0 6px 18px -10px rgba(15, 23, 42, 0.1);
        }
        .cfg-unified-header {
            background: linear-gradient(125deg, #0b2e6b 0%, #144eb0 58%, #1a66db 100%);
            color: #ffffff;
            padding: 18px 22px;
            border-radius: 16px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 14px;
            flex-wrap: wrap;
            box-shadow: 0 12px 28px -12px rgba(11, 46, 107, 0.45);
        }
        .title-with-back { display: flex; align-items: center; gap: 12px; }
        .btn-back-dash {
            background: transparent;
            border: none;
            color: #ffffff;
            padding: 4px 6px;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            transition: opacity 0.2s, transform 0.15s;
        }
        .btn-back-dash:hover { opacity: 0.85; transform: translateX(-3px); }
        .cfg-unified-header h1 {
            margin: 0;
            font-size: 21px;
            font-weight: 800;
            letter-spacing: -0.02em;
        }
        .cfg-top-actions {
            display: flex;
            align-items: center;
            gap: 8px;
            flex-wrap: wrap;
        }
        .cfg-top-btn {
            background: #f97316;
            border: 1px solid #f97316;
            color: #ffffff;
            font-family: inherit;
            font-size: 12.5px;
            font-weight: 700;
            padding: 7px 14px;
            border-radius: 999px;
            display: inline-flex;
            align-items: center;
            gap: 6px;
            cursor: pointer;
            box-shadow: 0 8px 18px -6px rgba(249, 115, 22, 0.55);
            transition: background-color 0.2s ease, border-color 0.2s ease, transform 0.16s var(--ease-fluid);
        }
        .cfg-top-btn:hover {
            background: #ea580c;
            border-color: #ea580c;
            transform: translateY(-1px);
        }
        .cfg-top-btn:active {
            transform: translateY(0) scale(0.96);
            filter: brightness(0.95);
        }
        .cfg-top-btn.active {
            background: #f97316;
            border-color: #f97316;
            color: #ffffff;
            box-shadow: 0 8px 18px -6px rgba(249, 115, 22, 0.55);
        }

        /* 2-Level Master Builder Grid: Business Types + Job Names */
        .master-grid {
            display: grid;
            grid-template-columns: minmax(220px, 1fr) minmax(240px, 1.05fr) minmax(260px, 1.1fr);
            gap: 14px;
            align-items: stretch;
            flex: 1;
            min-height: 0;
        }
        .cfg-view-pane { display: none; }
        .cfg-view-pane.active {
            display: flex;
            flex-direction: column;
            flex: 1;
            min-height: 0;
            animation: cfgPaneReveal 0.28s var(--ease-fluid);
        }
        @keyframes cfgPaneReveal {
            from { opacity: 0; transform: translateY(8px); }
            to { opacity: 1; transform: translateY(0); }
        }
        .cfg-swap-pane {
            transition: opacity 0.22s ease, transform 0.28s var(--ease-fluid);
            will-change: opacity, transform;
        }
        .cfg-swap-pane.is-leaving {
            opacity: 0;
            transform: translateY(6px);
        }
        #routingTable tbody {
            transition: opacity 0.2s ease, transform 0.26s var(--ease-fluid);
            will-change: opacity, transform;
        }
        #routingTable tbody.is-leaving {
            opacity: 0;
            transform: translateY(5px);
        }
        .cfg-section-card {
            background: #ffffff;
            border: 1px solid var(--slate-200);
            border-radius: 16px;
            box-shadow: 0 6px 18px -10px rgba(15, 23, 42, 0.1);
            display: flex;
            flex-direction: column;
            flex: 1;
            min-height: 0;
            overflow: hidden;
        }
        .cfg-section-head {
            background: linear-gradient(90deg, #0b2e6b 0%, #1248a3 100%);
            color: #ffffff;
            padding: 13px 18px;
            border-radius: 15px 15px 0 0;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 12px;
            flex-wrap: wrap;
        }
        .cfg-section-title h2 {
            margin: 0;
            font-size: 15px;
            font-weight: 700;
            display: flex;
            align-items: center;
            gap: 8px;
        }
        .cfg-section-sub {
            font-size: 11.5px;
            color: #bfdbfe;
            margin-top: 2px;
        }
        .cfg-toggle-group {
            position: relative;
            display: inline-flex;
            align-items: center;
            gap: 4px;
            background: rgba(255, 255, 255, 0.14);
            border: 1px solid rgba(255, 255, 255, 0.24);
            padding: 4px;
            border-radius: 999px;
        }
        .cfg-toggle-thumb {
            position: absolute;
            top: 4px;
            left: 0;
            height: calc(100% - 8px);
            border-radius: 999px;
            background: #f97316;
            box-shadow: 0 4px 12px -4px rgba(249, 115, 22, 0.65);
            transition: transform 0.2s var(--ease-fluid), width 0.2s var(--ease-fluid), opacity 0.16s ease;
            pointer-events: none;
            z-index: 1;
            opacity: 0;
        }
        .cfg-toggle-pill {
            position: relative;
            z-index: 2;
            border: none;
            background: transparent;
            color: #dbeafe;
            font-family: inherit;
            font-size: 12px;
            font-weight: 700;
            padding: 6px 13px;
            border-radius: 999px;
            display: inline-flex;
            align-items: center;
            gap: 6px;
            cursor: pointer;
            transition: color 0.24s ease, transform 0.16s var(--ease-fluid);
        }
        .cfg-toggle-pill:hover { color: #ffffff; }
        .cfg-toggle-pill:active { transform: scale(0.96); }
        .cfg-toggle-pill.active {
            color: #ffffff;
        }
        .cfg-toggle-group.no-thumb .cfg-toggle-pill.active {
            background: #f97316;
            box-shadow: 0 4px 12px -4px rgba(249, 115, 22, 0.65);
        }
        .cfg-toggle-count {
            background: rgba(255, 255, 255, 0.22);
            color: #ffffff;
            font-size: 10.5px;
            font-weight: 800;
            min-width: 18px;
            height: 18px;
            padding: 0 5px;
            border-radius: 999px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
        }
        .route-modal-dialog {
            width: min(960px, calc(100vw - 32px)) !important;
            max-width: 960px !important;
            height: 465px;
            display: flex;
            flex-direction: column;
            overflow: visible !important;
            border: 1px solid rgba(203, 217, 238, 0.9);
            box-shadow: 0 28px 65px -16px rgba(11, 46, 107, 0.42);
            transition: opacity 0.24s ease, transform 0.32s var(--ease-fluid) !important;
        }
        .route-modal-dialog .form-body {
            flex: 1;
            min-height: 0;
            display: flex;
            flex-direction: column;
            padding: 18px 22px 16px;
        }
        .route-modal-dialog .route-bottom-bar {
            margin-top: auto;
        }
        .route-form-layout {
            display: grid;
            grid-template-columns: minmax(0, 1.35fr) minmax(295px, 0.95fr);
            gap: 18px;
            align-items: start;
        }
        .route-fields-grid {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 14px 16px;
            align-items: start;
        }
        .route-num-input {
            text-align: right;
            font-variant-numeric: tabular-nums;
            font-weight: 600;
            transition: border-color 0.2s ease, background-color 0.2s ease, color 0.2s ease, box-shadow 0.2s ease;
        }
        .route-num-input[readonly],
        .route-num-input:disabled {
            background: #f1f5fb;
            border-color: #dce6f5;
            color: #1e3a6d;
            cursor: default;
            pointer-events: none;
            user-select: none;
            -webkit-user-select: none;
            -moz-appearance: textfield;
        }
        .route-num-input::-webkit-outer-spin-button,
        .route-num-input::-webkit-inner-spin-button {
            -webkit-appearance: none;
            margin: 0;
        }
        .route-total-input[readonly] {
            background: #eff6ff;
            border-color: #bfdbfe;
            color: #0b2e6b;
            font-weight: 800;
        }
        .route-gst-inline-group {
            align-self: end;
            padding-top: 19px;
        }
        .route-gst-inline-lbl {
            display: inline-flex;
            align-items: center;
            justify-content: flex-start;
            gap: 12px;
            height: 36px;
            padding: 0 12px;
            border-radius: 9px;
            border: 1.5px solid var(--slate-200);
            background: #f8fafc;
            cursor: pointer;
            user-select: none;
            width: fit-content;
            transition: border-color 0.2s ease, background-color 0.2s ease, box-shadow 0.2s ease;
        }
        .route-gst-inline-lbl:hover {
            border-color: #93c5fd;
            background: #f0f7ff;
        }
        .route-gst-inline-lbl.is-checked {
            border-color: #165bc9;
            background: #eff6ff;
            box-shadow: 0 4px 12px -6px rgba(22, 91, 201, 0.35);
        }
        .route-gst-inline-lbl.is-disabled {
            opacity: 0.55;
            cursor: not-allowed;
            background: #f1f5f9;
            border-color: var(--slate-200);
            box-shadow: none;
        }
        .route-gst-inline-lbl.is-disabled .route-gst-checkbox {
            cursor: not-allowed;
        }
        .route-gst-checkbox {
            appearance: none;
            -webkit-appearance: none;
            position: relative;
            width: 19px;
            height: 19px;
            border: 1.8px solid #94a3b8;
            border-radius: 6px;
            background: #ffffff;
            cursor: pointer;
            margin: 0;
            flex-shrink: 0;
            transition: border-color 0.2s ease, background-color 0.22s ease, transform 0.18s var(--ease-fluid), box-shadow 0.2s ease;
        }
        .route-gst-checkbox::after {
            content: '';
            position: absolute;
            left: 5px;
            top: 2px;
            width: 5px;
            height: 9px;
            border: solid #ffffff;
            border-width: 0 2.2px 2.2px 0;
            transform: rotate(45deg) scale(0);
            opacity: 0;
            transition: transform 0.2s var(--ease-fluid), opacity 0.16s ease;
        }
        .route-gst-checkbox:checked {
            background: linear-gradient(135deg, #165bc9, #0b2e6b);
            border-color: #165bc9;
            box-shadow: 0 2px 8px -2px rgba(22, 91, 201, 0.45);
        }
        .route-gst-checkbox:checked::after {
            transform: rotate(45deg) scale(1);
            opacity: 1;
        }
        .route-gst-checkbox:active { transform: scale(0.92); }
        .route-tax-card {
            background: linear-gradient(180deg, #f8fbff 0%, #f1f6fe 100%);
            border: 1.5px solid #d5e2f5;
            border-radius: 15px;
            padding: 14px 16px;
            box-shadow: 0 10px 26px -14px rgba(11, 46, 107, 0.18);
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            gap: 8px;
            height: 274px;
        }
        .route-tax-title {
            margin: 0;
            font-size: 13.5px;
            font-weight: 800;
            color: var(--navy-900);
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 8px;
        }
        .route-tax-head {
            display: grid;
            grid-template-columns: 60px minmax(0, 1fr) minmax(0, 1fr);
            gap: 10px;
            align-items: center;
            background: #e9f1fc;
            color: var(--navy-900);
            border-radius: 8px;
            padding: 7px 10px;
            font-size: 11.5px;
            font-weight: 800;
        }
        .route-tax-row {
            display: grid;
            grid-template-columns: 60px minmax(0, 1fr) minmax(0, 1fr);
            gap: 10px;
            align-items: center;
            padding: 7px 10px;
            border-bottom: 1px solid #e4edf9;
        }
        .route-tax-row:last-child {
            border-bottom: none;
        }
        .route-tax-name {
            font-size: 12.5px;
            font-weight: 700;
            color: var(--slate-700);
        }
        .route-tax-pct {
            text-align: center;
            font-size: 12.5px;
            font-weight: 700;
            color: var(--navy-900);
            font-variant-numeric: tabular-nums;
        }
        .route-tax-amt-text {
            text-align: right;
            font-size: 12.5px;
            font-weight: 700;
            color: var(--navy-900);
            font-variant-numeric: tabular-nums;
        }
        .route-amt-wrap {
            position: relative;
            display: flex;
            align-items: center;
            width: 100%;
        }
        .route-amt-sym {
            position: absolute;
            left: 11px;
            font-size: 13px;
            font-weight: 700;
            color: #1e3a6d;
            pointer-events: none;
        }
        .route-amt-wrap .route-num-input {
            padding-left: 24px;
        }
        .route-total-tax-bar {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 10px;
            padding: 8px 10px;
            background: #edf4ff;
            border: 1px solid #cbdcf7;
            border-radius: 10px;
            margin-top: 2px;
        }
        .route-total-tax-bar span {
            font-size: 12.5px;
            font-weight: 800;
            color: var(--navy-900);
        }
        .route-total-tax-val {
            min-width: 96px;
            text-align: right;
            font-size: 13.5px;
            font-weight: 800;
            color: #0b2e6b;
            background: #dbeafe;
            padding: 4px 10px;
            border-radius: 7px;
            font-variant-numeric: tabular-nums;
        }
        .route-right-col {
            display: flex;
            flex-direction: column;
            gap: 10px;
            min-width: 0;
        }
        .route-bottom-bar {
            margin-top: 12px;
            padding-top: 12px;
            border-top: 1px solid var(--slate-200);
            display: flex;
            align-items: center;
            justify-content: flex-end;
            gap: 14px;
            flex-wrap: wrap;
        }
        .route-grand-total-wrap {
            display: flex;
            align-items: center;
            width: 100%;
        }
        .route-grand-pill {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 12px;
            width: 100%;
            background: linear-gradient(135deg, #0b2e6b 0%, #165bc9 100%);
            border: 1.5px solid #1248a3;
            border-radius: 12px;
            padding: 8px 10px 8px 16px;
            box-shadow: 0 10px 22px -10px rgba(11, 46, 107, 0.55);
        }
        .route-grand-pill span.lbl {
            font-size: 13.5px;
            font-weight: 800;
            letter-spacing: 0.01em;
            color: #ffffff;
        }
        .route-grand-val {
            min-width: 104px;
            text-align: right;
            font-size: 15.5px;
            font-weight: 800;
            color: #0b2e6b;
            background: #ffffff;
            padding: 5px 12px;
            border-radius: 8px;
            font-variant-numeric: tabular-nums;
            box-shadow: 0 2px 6px rgba(7, 30, 73, 0.16);
            transition: background-color 0.2s ease, transform 0.2s var(--ease-fluid);
        }
        .route-modal-dialog .eos-select-menu {
            position: absolute !important;
            top: calc(100% + 5px) !important;
            left: 0 !important;
            width: 100% !important;
            max-height: 215px !important;
            display: block !important;
            padding: 5px !important;
            margin-top: 0 !important;
            border-width: 1px !important;
            overflow-y: auto !important;
            z-index: 330 !important;
            visibility: hidden !important;
            opacity: 0 !important;
            pointer-events: none !important;
            transform: translateY(-6px) scale(0.98) !important;
            box-shadow: 0 18px 40px -12px rgba(11, 46, 107, 0.24) !important;
            transition: opacity 0.18s ease, transform 0.24s var(--ease-fluid), visibility 0.18s ease !important;
        }
        .route-modal-dialog .eos-select.open .eos-select-menu {
            visibility: visible !important;
            opacity: 1 !important;
            pointer-events: auto !important;
            transform: translateY(0) scale(1) !important;
        }
        .route-modal-dialog .eos-select.route-drop-up .eos-select-menu {
            top: auto !important;
            bottom: calc(100% + 5px) !important;
            transform: translateY(6px) scale(0.98) !important;
        }
        .route-modal-dialog .eos-select.route-drop-up.open .eos-select-menu {
            transform: translateY(0) scale(1) !important;
        }
        .eos-select-search-wrap {
            position: sticky;
            top: -5px;
            z-index: 2;
            background: #ffffff;
            padding: 4px 2px 6px;
            margin-bottom: 4px;
            border-bottom: 1px solid #eef2f7;
            display: flex;
            align-items: center;
        }
        .eos-select-search-wrap i.bi-search {
            position: absolute;
            left: 11px;
            font-size: 11.5px;
            color: var(--slate-400);
            pointer-events: none;
        }
        .eos-select-search {
            width: 100%;
            height: 30px;
            padding: 0 10px 0 28px;
            border: 1.5px solid #dbe4f2;
            border-radius: 8px;
            background: #f8fbff;
            color: var(--navy-900);
            font-family: inherit;
            font-size: 12px;
            font-weight: 500;
            outline: none;
        }
        .eos-select-search:focus {
            border-color: var(--blue-600);
            background: #ffffff;
        }
        .eos-select-empty {
            display: none;
            padding: 10px 8px;
            text-align: center;
            font-size: 12px;
            color: var(--slate-400);
            font-weight: 500;
        }
        .eos-select.is-disabled .eos-select-trigger {
            background: #eef2f7;
            color: var(--slate-400);
            cursor: not-allowed;
            opacity: 0.78;
        }
        .route-modal-dialog .eos-select.is-disabled .eos-select-trigger {
            background: #f1f5fb;
            border-color: #dce6f5;
            color: #1e3a6d;
            cursor: default;
            opacity: 1;
        }
        .route-modal-dialog .eos-select.is-disabled .eos-select-caret {
            display: none;
        }
        @media (max-width: 860px) {
            .route-modal-dialog { height: auto; max-height: 92vh; }
            .route-form-layout { grid-template-columns: 1fr; }
            #businessMasterModal .cfg-modal-dialog,
            #taxMasterModal .cfg-modal-dialog,
            #addBizModal .cfg-modal-dialog,
            #businessMappingModal .cfg-modal-dialog,
            #taxMappingModal .cfg-modal-dialog,
            #taxRoutingModal .cfg-modal-dialog {
                height: auto;
                max-height: 92vh;
            }
            #businessMasterModal .form-body,
            #taxMasterModal .form-body,
            #addBizModal .form-body,
            #businessMappingModal .form-body,
            #taxMappingModal .form-body,
            #taxRoutingModal .form-body {
                overflow-y: auto;
            }
        }
        @media (max-width: 560px) {
            .route-fields-grid { grid-template-columns: 1fr; }
            .route-gst-inline-group { padding-top: 0; align-self: start; }
        }
        .cfg-table-wrap { width: 100%; flex: 1; min-height: 0; overflow-y: auto; overflow-x: auto; border-radius: 0 0 15px 15px; }
        .cfg-table { width: 100%; border-collapse: collapse; font-size: 13px; }
        .cfg-table th {
            text-align: left;
            padding: 11px 16px;
            background: #f8fbff;
            color: var(--slate-600);
            font-size: 11px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.04em;
            border-bottom: 1px solid var(--slate-200);
        }
        .cfg-table td {
            padding: 11px 16px;
            border-bottom: 1px solid var(--slate-100);
            vertical-align: middle;
        }
        .cfg-table tbody tr:last-child td { border-bottom: none; }
        .gst-switch {
            position: relative;
            display: inline-block;
            width: 44px;
            height: 24px;
            cursor: pointer;
        }
        .gst-switch input {
            opacity: 0;
            width: 0;
            height: 0;
        }
        .gst-slider {
            position: absolute;
            inset: 0;
            background: #cbd5e1;
            border-radius: 999px;
            transition: background 0.2s ease;
        }
        .gst-slider::before {
            content: "";
            position: absolute;
            width: 18px;
            height: 18px;
            left: 3px;
            top: 3px;
            background: #ffffff;
            border-radius: 50%;
            box-shadow: 0 1px 3px rgba(0,0,0,0.25);
            transition: transform 0.2s ease;
        }
        .gst-switch input:checked + .gst-slider {
            background: #16a34a;
        }
        .gst-switch input:checked + .gst-slider::before {
            transform: translateX(20px);
        }
        .cfg-inline-input {
            height: 34px;
            padding: 0 10px;
            border: 1.5px solid var(--slate-200);
            border-radius: 8px;
            font-family: inherit;
            font-size: 12.5px;
            color: var(--slate-900);
            background: #f8fafc;
            outline: none;
            width: 100%;
            min-width: 110px;
        }
        .cfg-inline-input:focus { border-color: var(--blue-600); background: #ffffff; }
        .cfg-inline-select {
            height: 34px;
            padding: 0 26px 0 10px;
            border: 1.5px solid var(--slate-200);
            border-radius: 8px;
            font-family: inherit;
            font-size: 12.5px;
            font-weight: 600;
            color: var(--navy-900);
            background: #f8fafc url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='12' height='12' fill='%23475569' viewBox='0 0 16 16'%3E%3Cpath fill-rule='evenodd' d='M1.646 4.646a.5.5 0 0 1 .708 0L8 10.293l5.646-5.647a.5.5 0 0 1 .708.708l-6 6a.5.5 0 0 1-.708 0l-6-6a.5.5 0 0 1 0-.708'/%3E%3C/svg%3E") no-repeat right 9px center;
            appearance: none;
            -webkit-appearance: none;
            outline: none;
            cursor: pointer;
        }
        .cfg-inline-select:focus { border-color: var(--blue-600); background-color: #ffffff; }
        .route-pill {
            display: inline-flex;
            align-items: center;
            gap: 5px;
            padding: 4px 10px;
            border-radius: 999px;
            font-size: 11px;
            font-weight: 700;
            white-space: nowrap;
        }
        .route-pill.insource { background: #ecfdf5; color: #15803d; border: 1px solid #bbf7d0; }
        .route-pill.outsource { background: #fff7ed; color: #c2410c; border: 1px solid #fed7aa; }
        .btn-mini-action {
            border: none;
            border-radius: 8px;
            padding: 7px 13px;
            font-family: inherit;
            font-size: 12px;
            font-weight: 700;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 5px;
            white-space: nowrap;
        }
        .btn-mini-action.primary { background: linear-gradient(135deg, #165bc9, #0b2e6b); color: #ffffff; }
        .btn-mini-action.primary:hover { filter: brightness(1.07); }
        .btn-mini-action.warn { background: #fef2f2; color: #dc2626; border: 1px solid #fecaca; }
        .btn-mini-action.warn:hover { filter: brightness(0.96); }
        .master-panel {
            background: #ffffff;
            border: 1px solid var(--slate-200);
            border-radius: 16px;
            box-shadow: 0 6px 18px -10px rgba(15, 23, 42, 0.1);
            display: flex;
            flex-direction: column;
            min-width: 0;
            min-height: 0;
            overflow: hidden;
        }
        .master-panel-head {
            background: linear-gradient(90deg, #0b2e6b 0%, #1248a3 100%);
            color: #ffffff;
            padding: 12px 15px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 10px;
        }
        .master-panel-title {
            min-width: 0;
        }
        .master-panel-title h2 {
            margin: 0;
            font-size: 14.5px;
            font-weight: 700;
            display: flex;
            align-items: center;
            gap: 7px;
        }
        .panel-count-pill {
            background: #f97316;
            color: #ffffff;
            font-size: 11px;
            font-weight: 800;
            min-width: 22px;
            height: 20px;
            padding: 0 7px;
            border-radius: 999px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            line-height: 1;
            box-shadow: 0 4px 10px -4px rgba(249, 115, 22, 0.65);
        }
        .bm-master-section {
            margin-bottom: 14px;
        }
        .bm-master-top {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 12px;
            flex-wrap: wrap;
        }
        .bm-search-wrap {
            position: relative;
            display: flex;
            align-items: center;
            flex: 1 1 220px;
            max-width: 340px;
            min-width: 0;
        }
        .bm-search-wrap i.bi-search {
            position: absolute;
            left: 11px;
            color: var(--slate-400);
            font-size: 12.5px;
            pointer-events: none;
        }
        .bm-search-input {
            width: 100%;
            height: 34px;
            padding: 0 28px 0 30px;
            border: 1.5px solid var(--slate-200);
            border-radius: 999px;
            background: #f8fbff;
            color: var(--navy-900);
            font-family: inherit;
            font-size: 12.5px;
            font-weight: 500;
            outline: none;
            transition: border-color 0.2s ease, background-color 0.2s ease, box-shadow 0.2s ease;
        }
        .bm-search-input:focus {
            border-color: var(--blue-600);
            background: #ffffff;
            box-shadow: 0 0 0 3px rgba(18, 84, 196, 0.1);
        }
        .bm-search-clear {
            position: absolute;
            right: 7px;
            width: 18px;
            height: 18px;
            border: none;
            border-radius: 50%;
            background: #e2e8f0;
            color: var(--slate-600);
            font-size: 12px;
            line-height: 1;
            display: none;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            padding: 0;
        }
        .bm-search-clear.show { display: inline-flex; }
        .bm-cards-row {
            display: flex;
            align-items: stretch;
            gap: 10px;
            margin-top: 10px;
            flex-wrap: wrap;
        }
        .bm-type-card {
            border: 1.5px solid var(--slate-200);
            border-radius: 11px;
            background: #f8fbff;
            padding: 8px 14px;
            display: inline-flex;
            align-items: center;
            gap: 9px;
            cursor: pointer;
            font-family: inherit;
            color: var(--navy-900);
            transition: border-color 0.2s ease, background-color 0.2s ease, box-shadow 0.2s ease, transform 0.18s var(--ease-fluid);
        }
        .bm-type-card:hover {
            border-color: #93b8f3;
            background: #ffffff;
            transform: translateY(-1px);
        }
        .bm-type-card.active {
            border-color: var(--blue-600);
            background: #eff6ff;
            box-shadow: 0 6px 16px -8px rgba(18, 84, 196, 0.35);
        }
        .bm-type-card .bm-type-icon {
            width: 28px;
            height: 28px;
            border-radius: 8px;
            background: #e2ecf9;
            color: var(--blue-600);
            display: inline-flex;
            align-items: center;
            justify-content: center;
            font-size: 14px;
            flex-shrink: 0;
        }
        .bm-type-card.active .bm-type-icon {
            background: linear-gradient(135deg, #165bc9, #0b2e6b);
            color: #ffffff;
        }
        .bm-type-card strong { font-size: 13px; font-weight: 700; }
        .bm-cards-empty {
            display: none;
            font-size: 12.5px;
            color: var(--slate-500);
            padding: 8px 4px;
        }
        /* Business Mapping Popup Switch & Cards */
        .bmap-header-right {
            display: inline-flex;
            align-items: center;
            gap: 14px;
        }
        .bmap-switch-wrap {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            font-size: 12.5px;
            font-weight: 700;
        }
        .bmap-switch-lbl {
            cursor: pointer;
            color: rgba(255, 255, 255, 0.72);
            transition: color 0.2s ease;
            user-select: none;
        }
        .bmap-switch-lbl.active { color: #ffffff; }
        .bmap-switch {
            position: relative;
            width: 48px;
            height: 24px;
            border-radius: 999px;
            border: 1.5px solid rgba(255, 255, 255, 0.5);
            background: rgba(255, 255, 255, 0.16);
            cursor: pointer;
            padding: 0;
            transition: background-color 0.25s ease, border-color 0.25s ease;
        }
        .bmap-switch.is-exist {
            background: #f97316;
            border-color: #fdba74;
        }
        .bmap-switch-knob {
            position: absolute;
            top: 2px;
            left: 2px;
            width: 17px;
            height: 17px;
            border-radius: 50%;
            background: #ffffff;
            box-shadow: 0 2px 6px rgba(7, 30, 73, 0.3);
            transition: transform 0.28s var(--ease-fluid);
        }
        .bmap-switch.is-exist .bmap-switch-knob {
            transform: translateX(24px);
        }
        .bmap-section { margin-bottom: 14px; }
        .bmap-section-head {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 12px;
            margin-bottom: 9px;
            flex-wrap: wrap;
        }
        .bmap-search-wrap {
            flex: 1 1 200px;
            max-width: 280px;
        }
        .bmap-hint {
            font-size: 12px;
            color: var(--slate-400);
            font-weight: 500;
        }
        .bmap-cards-grid .bmap-hint {
            flex: 1 1 auto;
            text-align: center;
            padding: 8px 0;
            white-space: nowrap;
        }
        .bmap-carousel-wrap {
            display: flex;
            align-items: center;
            gap: 8px;
            margin-top: 2px;
            width: 100%;
            min-width: 0;
        }
        .bmap-nav-btn {
            width: 32px;
            height: 32px;
            border-radius: 50%;
            border: 1px solid var(--slate-200);
            background: #ffffff;
            color: var(--navy-900);
            display: inline-flex;
            align-items: center;
            justify-content: center;
            font-size: 14px;
            cursor: pointer;
            flex-shrink: 0;
            box-shadow: 0 4px 10px -4px rgba(11, 46, 107, 0.18);
            transition: border-color 0.2s ease, background-color 0.2s ease, color 0.2s ease, opacity 0.2s ease, transform 0.18s var(--ease-fluid);
        }
        .bmap-nav-btn:hover:not(:disabled) {
            border-color: var(--blue-600);
            background: #eff6ff;
            color: var(--blue-600);
        }
        .bmap-nav-btn:active:not(:disabled) { transform: scale(0.93); }
        .bmap-nav-btn:disabled {
            opacity: 0.38;
            cursor: default;
            box-shadow: none;
        }
        .bmap-cards-grid {
            display: flex;
            align-items: stretch;
            flex-wrap: nowrap;
            gap: 8px;
            flex: 1 1 0%;
            width: 0;
            min-width: 0;
            overflow-x: auto;
            scroll-behavior: smooth;
            padding: 2px 1px;
            scrollbar-width: none;
            -ms-overflow-style: none;
            transition: opacity 0.22s var(--ease-fluid), transform 0.28s var(--ease-fluid);
            will-change: opacity, transform;
        }
        .bmap-cards-grid::-webkit-scrollbar { display: none; width: 0; height: 0; }
        .bmap-job-grid {
            width: 100%;
            min-width: 0;
            margin-top: 2px;
            display: grid;
            grid-template-columns: repeat(3, minmax(0, 1fr));
            grid-auto-rows: 1fr;
            gap: 8px;
            align-items: stretch;
            align-content: start;
            max-height: 176px;
            overflow-y: auto;
            scroll-behavior: smooth;
            scrollbar-width: thin;
            scrollbar-color: #cbd9ee transparent;
            padding: 3px 5px 3px 2px;
            transition: opacity 0.22s var(--ease-fluid), transform 0.28s var(--ease-fluid);
            will-change: opacity, transform;
        }
        .bmap-job-grid::-webkit-scrollbar { width: 5px; }
        .bmap-job-grid::-webkit-scrollbar-track { background: transparent; }
        .bmap-job-grid::-webkit-scrollbar-thumb { background: #cbd9ee; border-radius: 999px; }
        .bmap-job-grid .bmap-card {
            width: 100%;
            height: 100%;
            min-height: 40px;
            min-width: 0;
            white-space: normal;
            text-align: left;
            justify-content: flex-start;
            align-items: center;
            padding: 7px 10px;
        }
        .bmap-job-grid .bmap-card > span:last-child {
            white-space: normal;
            overflow-wrap: anywhere;
            word-break: break-word;
            line-height: 1.25;
            min-width: 0;
            text-align: left;
        }
        .bmap-job-grid .bmap-hint {
            grid-column: 1 / -1;
            text-align: center;
            padding: 14px 8px;
        }
        .bmap-cards-grid.is-leaving,
        .bmap-job-grid.is-leaving {
            opacity: 0;
            transform: translateY(6px) scale(0.985);
        }
        @keyframes bmapCardIn {
            from { opacity: 0; transform: translateY(6px) scale(0.95); }
            to { opacity: 1; transform: translateY(0) scale(1); }
        }
        .bmap-cards-grid.is-entering .bmap-card,
        .bmap-job-grid.is-entering .bmap-card {
            animation: bmapCardIn 0.24s var(--ease-fluid) backwards;
        }
        .bmap-card {
            flex: 0 0 auto;
            border: 1.5px solid var(--slate-200);
            border-radius: 10px;
            background: #f8fbff;
            color: var(--navy-900);
            padding: 6px 11px;
            font-family: inherit;
            font-size: 12.5px;
            font-weight: 700;
            white-space: nowrap;
            display: inline-flex;
            align-items: center;
            gap: 7px;
            cursor: pointer;
            transition: border-color 0.2s ease, background-color 0.2s ease, box-shadow 0.2s ease, transform 0.2s var(--ease-fluid);
        }
        .bmap-card:hover {
            border-color: #93b8f3;
            background: #ffffff;
            transform: translateY(-1px);
        }
        .bmap-card:active { transform: scale(0.96); }
        .bmap-card-icon {
            width: 26px;
            height: 26px;
            border-radius: 7px;
            background: #e2ecf9;
            color: var(--blue-600);
            display: inline-flex;
            align-items: center;
            justify-content: center;
            font-size: 13px;
            flex-shrink: 0;
            transition: background-color 0.2s ease, color 0.2s ease;
        }
        .bmap-card.active {
            border-color: var(--blue-600);
            background: #eff6ff;
            color: #0b2e6b;
            box-shadow: 0 6px 16px -8px rgba(18, 84, 196, 0.35);
        }
        .bmap-card.active .bmap-card-icon {
            background: linear-gradient(135deg, #165bc9, #0b2e6b);
            color: #ffffff;
        }
        .bmap-card.is-unmap {
            border-color: #fca5a5;
            background: #fef2f2;
            color: #b91c1c;
        }
        .bmap-card.is-unmap .bmap-card-icon {
            background: #fee2e2;
            color: #dc2626;
        }
        .tmap-card-text {
            display: flex;
            flex-direction: column;
            min-width: 0;
            gap: 2px;
        }
        .tmap-card-title {
            font-size: 12.5px;
            font-weight: 700;
            line-height: 1.25;
        }
        .tmap-card-sub {
            font-size: 10.5px;
            font-weight: 500;
            color: var(--slate-500);
            line-height: 1.2;
        }
        .bmap-card.active .tmap-card-sub {
            color: #1e40af;
        }
        .bmap-card.is-unmap .tmap-card-sub {
            color: #dc2626;
        }
        .tr-biz-cnt {
            font-size: 10px;
            font-weight: 800;
            padding: 1px 6px;
            border-radius: 999px;
            background: #dbeafe;
            color: #1d4ed8;
            line-height: 1.35;
        }
        .bmap-card.active .tr-biz-cnt {
            background: #1d4ed8;
            color: #ffffff;
        }
        .tr-job-existing {
            margin-left: auto;
            font-size: 10px;
            font-weight: 700;
            padding: 1px 6px;
            border-radius: 999px;
            background: #eef2ff;
            color: #475569;
            border: 1px solid #cbd5e1;
            flex-shrink: 0;
        }
        .bmap-card.active .tr-job-existing {
            background: #dbeafe;
            color: #1e40af;
            border-color: #93c5fd;
        }
        .bmap-card-del {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            width: 20px;
            height: 20px;
            border-radius: 6px;
            background: #fee2e2;
            color: #dc2626;
            font-size: 11px;
            margin-left: 2px;
            transition: background-color 0.16s ease;
        }
        .bmap-card-del:hover { background: #fecaca; }
        .master-panel-sub {
            font-size: 11px;
            color: #bfdbfe;
            margin-top: 2px;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }
        .btn-panel-add {
            background: #f97316;
            color: #ffffff;
            border: none;
            padding: 6px 11px;
            border-radius: 8px;
            font-size: 12px;
            font-weight: 700;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 5px;
            white-space: nowrap;
            flex-shrink: 0;
            transition: filter 0.15s;
        }
        .btn-panel-add:hover:not(:disabled) { filter: brightness(1.07); }
        .btn-panel-add:disabled { opacity: 0.45; cursor: not-allowed; }

        .panel-search-box {
            padding: 10px 12px;
            border-bottom: 1px solid var(--slate-100);
            background: #f8fbff;
        }
        .panel-search-wrap {
            position: relative;
            display: flex;
            align-items: center;
        }
        .panel-search-wrap i {
            position: absolute;
            left: 10px;
            color: var(--slate-400);
            font-size: 12px;
            pointer-events: none;
        }
        .panel-search-input {
            width: 100%;
            height: 32px;
            padding: 0 10px 0 28px;
            border: 1px solid var(--slate-200);
            border-radius: 999px;
            background: #ffffff;
            color: var(--navy-900);
            font-family: inherit;
            font-size: 12px;
            outline: none;
        }
        .panel-search-input:focus { border-color: var(--blue-600); }

        .master-list {
            padding: 8px;
            display: flex;
            flex-direction: column;
            gap: 6px;
            flex: 1;
            min-height: 0;
            overflow-y: auto;
        }
        .master-row {
            display: flex;
            align-items: center;
            gap: 8px;
            border: 1.5px solid var(--slate-200);
            border-radius: 11px;
            background: #ffffff;
            padding: 8px 10px;
            transition: border-color 0.18s, background-color 0.18s, box-shadow 0.18s;
        }
        .master-row:hover { border-color: #93b8f3; background: #f8fbff; }
        .master-row.active {
            border-color: var(--blue-600);
            background: #eff6ff;
            box-shadow: 0 6px 14px -8px rgba(18, 84, 196, 0.35);
        }
        .master-row-link {
            flex: 1;
            min-width: 0;
            display: flex;
            align-items: center;
            gap: 9px;
        }
        .biz-icon-box {
            width: 32px;
            height: 32px;
            border-radius: 8px;
            background: #e6f0ff;
            color: var(--blue-600);
            display: inline-flex;
            align-items: center;
            justify-content: center;
            font-size: 14px;
            flex-shrink: 0;
        }
        .master-row.active .biz-icon-box {
            background: linear-gradient(135deg, #165bc9, #0b2e6b);
            color: #ffffff;
        }
        .master-row-meta { min-width: 0; flex: 1; }
        .master-row-meta strong {
            display: block;
            font-size: 13px;
            font-weight: 700;
            color: var(--navy-900);
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }
        .master-row-meta span {
            display: block;
            font-size: 11px;
            color: var(--slate-500);
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }
        .mini-count-pill {
            font-size: 10.5px;
            font-weight: 700;
            padding: 2px 7px;
            border-radius: 999px;
            background: #eef4fc;
            color: var(--blue-600);
            border: 1px solid #d5e4fa;
            white-space: nowrap;
            flex-shrink: 0;
        }
        .btn-icon-edit,
        .btn-icon-del {
            width: 28px;
            height: 28px;
            border-radius: 7px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            font-size: 12.5px;
            cursor: pointer;
            flex-shrink: 0;
        }
        .btn-icon-edit {
            border: 1px solid #bfdbfe;
            background: #eff6ff;
            color: #1d4ed8;
        }
        .btn-icon-edit:hover { filter: brightness(0.95); }
        .btn-icon-del {
            border: 1px solid #fecaca;
            background: #fef2f2;
            color: #dc2626;
        }
        .btn-icon-del:hover { filter: brightness(0.94); }

        .fields-table-wrap { width: 100%; overflow-x: auto; }
        .fields-table { width: 100%; border-collapse: collapse; font-size: 12.5px; }
        .fields-table th {
            text-align: left;
            padding: 10px 12px;
            background: #f8fafc;
            color: var(--slate-600);
            font-size: 11px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.04em;
            border-bottom: 1px solid var(--slate-200);
        }
        .fields-table td {
            padding: 10px 12px;
            border-bottom: 1px solid var(--slate-100);
            vertical-align: middle;
        }
        .fields-table tbody tr:last-child td { border-bottom: none; }
        .pill-chip {
            display: inline-flex;
            align-items: center;
            gap: 4px;
            padding: 2px 8px;
            border-radius: 999px;
            font-size: 10.5px;
            font-weight: 700;
            background: #eef4fc;
            color: var(--blue-600);
            border: 1px solid #d5e4fa;
            white-space: nowrap;
        }
        .pill-chip.req-pill { background: #fff7ed; color: #c2410c; border-color: #fed7aa; }
        .pill-chip.opt-pill { background: #f1f5f9; color: var(--slate-600); border-color: #e2e8f0; }

        .empty-state {
            text-align: center;
            padding: 28px 14px;
            color: var(--slate-500);
            font-size: 13px;
        }

        /* Modals */
        .cfg-modal-overlay {
            position: fixed;
            inset: 0;
            background: rgba(7, 30, 73, 0.56);
            display: none;
            align-items: center;
            justify-content: center;
            padding: 12px;
            overflow-y: auto;
            scrollbar-width: none;
            -ms-overflow-style: none;
            opacity: 0;
            pointer-events: none;
            transition: opacity 0.14s ease;
            z-index: 200;
        }
        .cfg-modal-overlay::-webkit-scrollbar { display: none; }
        .cfg-modal-overlay.open { display: flex; opacity: 1; pointer-events: auto; }
        .cfg-modal-dialog {
            width: 100%;
            max-width: 680px;
            min-width: 0;
            margin: auto;
            border-radius: 18px;
            overflow: hidden;
            box-shadow: 0 28px 60px -15px rgba(7, 30, 73, 0.45);
            opacity: 0;
            transform: translateY(8px) scale(0.985);
            transition: opacity 0.14s ease, transform 0.16s var(--ease-fluid);
        }
        .cfg-modal-dialog .approval-card-header { padding: 11px 18px; flex-shrink: 0; }
        .cfg-modal-overlay.open .cfg-modal-dialog { opacity: 1; transform: translateY(0) scale(1); }
        #businessMasterModal .cfg-modal-dialog,
        #addBizModal .cfg-modal-dialog {
            width: min(600px, calc(100vw - 32px));
            max-width: 600px !important;
            height: 295px;
            display: flex;
            flex-direction: column;
        }
        #taxMasterModal .cfg-modal-dialog {
            width: min(600px, calc(100vw - 32px));
            max-width: 600px !important;
            height: 365px;
            display: flex;
            flex-direction: column;
        }
        .tm-hint-input {
            border-radius: 999px !important;
            padding: 8px 16px !important;
        }
        #businessMappingModal .cfg-modal-dialog,
        #taxMappingModal .cfg-modal-dialog {
            width: min(740px, calc(100vw - 32px));
            max-width: 740px !important;
            height: 465px;
            display: flex;
            flex-direction: column;
        }
        #taxRoutingModal .cfg-modal-dialog {
            width: min(740px, calc(100vw - 32px));
            max-width: 740px !important;
            height: 530px;
            display: flex;
            flex-direction: column;
        }
        #businessMasterModal .form-body,
        #taxMasterModal .form-body,
        #addBizModal .form-body,
        #businessMappingModal .form-body,
        #taxMappingModal .form-body,
        #taxRoutingModal .form-body {
            flex: 1;
            min-height: 0;
            display: flex;
            flex-direction: column;
        }
        #businessMasterModal .form-footer-actions,
        #taxMasterModal .form-footer-actions,
        #addBizModal .form-footer-actions,
        #businessMappingModal .form-footer-actions,
        #taxMappingModal .form-footer-actions,
        #taxRoutingModal .form-footer-actions {
            margin-top: auto;
        }
        .tr-fields-2col {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 10px 14px;
            margin-bottom: 10px;
        }
        .tr-fields-2col .form-group { margin-bottom: 0; }
        .tr-ro-input {
            background: #f1f5fb !important;
            border-color: #dce6f5 !important;
            color: #1e3a6d !important;
            font-weight: 600 !important;
            cursor: default !important;
            pointer-events: none;
        }
        .tr-pct-row {
            max-width: 240px;
            margin-bottom: 14px;
        }
        #taxRoutingModal .bmap-section {
            margin-bottom: 12px;
        }
        #taxRoutingModal .bmap-section-head {
            margin-bottom: 7px;
        }
        .tr-job-wrap {
            border: 1.5px solid #cbd9ee;
            border-radius: 12px;
            background: #f8fafc;
            padding: 8px 10px;
            min-height: 112px;
            max-height: 118px;
            display: flex;
            flex-direction: column;
        }
        #trJobCards.bmap-job-grid {
            margin-top: 0;
            padding: 2px;
            max-height: 100px;
            grid-template-columns: repeat(3, minmax(0, 1fr));
        }
        .approval-card-header {
            background: linear-gradient(90deg, #0b2e6b 0%, #1248a3 100%);
            color: #ffffff;
            padding: 13px 18px;
            border-radius: 17px 17px 0 0;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 12px;
        }
        .approval-card-header h2 {
            margin: 0;
            font-size: 15.5px;
            font-weight: 700;
            display: flex;
            align-items: center;
            gap: 8px;
        }
        .form-body { padding: 14px 18px 16px; width: 100%; min-width: 0; }
        .form-grid {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 10px 14px;
            align-items: start;
            width: 100%;
        }
        .form-group { display: flex; flex-direction: column; gap: 4px; min-width: 0; }
        .form-group.full-span { grid-column: 1 / -1; }
        .form-label { font-size: 12px; font-weight: 700; color: var(--navy-900); }
        .req { color: #dc2626; }
        .form-control {
            width: 100%;
            min-width: 0;
            height: 36px;
            padding: 0 11px;
            border: 1.5px solid var(--slate-200);
            border-radius: 9px;
            font-family: inherit;
            font-size: 13px;
            color: var(--slate-900);
            background: #f8fafc;
            outline: none;
            transition: border-color 0.2s, background 0.2s;
        }
        .form-control:focus { border-color: var(--blue-600); background: #ffffff; }
        .check-grid {
            display: flex;
            flex-wrap: wrap;
            gap: 12px 18px;
            padding: 10px 12px;
            border: 1px solid var(--slate-200);
            border-radius: 10px;
            background: #f8fbff;
        }
        .check-item {
            display: inline-flex;
            align-items: center;
            gap: 7px;
            font-size: 13px;
            font-weight: 600;
            color: var(--navy-900);
            cursor: pointer;
        }
        .form-footer-actions {
            margin-top: 12px;
            display: flex;
            justify-content: flex-end;
            gap: 10px;
        }
        .btn-cancel {
            padding: 9px 16px;
            border-radius: 9px;
            border: 1px solid var(--slate-200);
            background: #ffffff;
            color: var(--slate-700);
            font-size: 13px;
            font-weight: 600;
            cursor: pointer;
        }
        .btn-save-cfg {
            padding: 9px 18px;
            border-radius: 9px;
            border: none;
            background: linear-gradient(135deg, #165bc9, #0b2e6b);
            color: #ffffff;
            font-size: 13.5px;
            font-weight: 700;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 7px;
        }
        .btn-save-cfg:hover { filter: brightness(1.06); }
        button[type="submit"]:disabled,
        button[type="submit"].is-submitting {
            opacity: 0.74;
            cursor: not-allowed;
            pointer-events: none;
        }
        @keyframes btnSpin { to { transform: rotate(360deg); } }
        .btn-spin { display: inline-block; animation: btnSpin 0.7s linear infinite; }

        /* EOS Select */
        .eos-select { position: relative; width: 100%; min-width: 0; }
        .eos-native-select { position: absolute; inset: 0; width: 100%; height: 100%; opacity: 0; pointer-events: none; margin: 0; }
        .eos-select-trigger {
            width: 100%;
            height: 36px;
            padding: 0 11px;
            border: 1.5px solid var(--slate-200);
            border-radius: 9px;
            background: #f8fafc;
            color: var(--navy-900);
            font-family: inherit;
            font-size: 13px;
            font-weight: 500;
            display: inline-flex;
            align-items: center;
            justify-content: space-between;
            gap: 8px;
            cursor: pointer;
            text-align: left;
            outline: none;
        }
        .eos-select-label {
            flex: 1;
            min-width: 0;
            overflow: hidden;
            display: inline-flex;
            align-items: center;
            gap: 8px;
        }
        .eos-opt-main { display: inline-flex; align-items: center; gap: 9px; min-width: 0; }
        .eos-opt-icon {
            width: 24px;
            height: 24px;
            border-radius: 7px;
            background: #e6f0ff;
            color: var(--blue-600);
            display: inline-flex;
            align-items: center;
            justify-content: center;
            font-size: 13px;
            flex-shrink: 0;
        }
        .eos-select-option.is-selected .eos-opt-icon {
            background: linear-gradient(135deg, #165bc9, #0b2e6b);
            color: #ffffff;
        }
        .eos-select-text { display: block; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
        .eos-select-caret { font-size: 12px; color: var(--slate-500); flex-shrink: 0; transition: transform 0.2s; }
        .eos-select.open .eos-select-caret { transform: rotate(180deg); color: var(--blue-600); }
        .eos-select-menu {
            position: absolute;
            top: calc(100% + 5px);
            left: 0;
            width: 100%;
            max-height: 220px;
            overflow-y: auto;
            scrollbar-width: thin;
            scrollbar-color: #cbd9ee transparent;
            background: #ffffff;
            border: 1px solid #cbd9ee;
            border-radius: 12px;
            box-shadow: 0 20px 44px -12px rgba(11, 46, 107, 0.22);
            padding: 5px;
            display: none;
            z-index: 230;
        }
        .eos-select-menu::-webkit-scrollbar { width: 5px; }
        .eos-select-menu::-webkit-scrollbar-track { background: transparent; }
        .eos-select-menu::-webkit-scrollbar-thumb { background: #cbd9ee; border-radius: 999px; }
        .eos-select.open .eos-select-menu { display: block; }
        .cfg-modal-dialog .eos-select-menu {
            position: relative;
            top: auto;
            left: auto;
            display: block;
            max-height: 0;
            opacity: 0;
            padding: 0 5px;
            margin-top: 0;
            border-width: 0;
            overflow: hidden;
            pointer-events: none;
            transform: translateY(-6px);
            box-shadow: 0 10px 24px -10px rgba(11, 46, 107, 0.14);
            transition: max-height 0.28s var(--ease-fluid),
                        opacity 0.2s ease,
                        margin-top 0.24s var(--ease-fluid),
                        padding 0.24s var(--ease-fluid),
                        transform 0.26s var(--ease-fluid),
                        border-width 0.2s ease;
        }
        .cfg-modal-dialog .eos-select.open .eos-select-menu {
            max-height: 156px;
            opacity: 1;
            padding: 5px;
            margin-top: 6px;
            border-width: 1px;
            overflow-y: auto;
            pointer-events: auto;
            transform: translateY(0);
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
            gap: 8px;
            cursor: pointer;
            text-align: left;
        }
        .eos-select-option:hover { background: var(--sky-bg); color: var(--navy-900); }
        .eos-select-option.is-selected { background: #e8f1ff; color: var(--blue-600); font-weight: 700; }
        .eos-select-option i.eos-select-check { opacity: 0; flex-shrink: 0; }
        .eos-select-option.is-selected i.eos-select-check { opacity: 1; }

        /* Confirm Remove Modal */
        .confirm-backdrop {
            position: fixed;
            inset: 0;
            background: rgba(6, 26, 62, 0.58);
            display: none;
            align-items: center;
            justify-content: center;
            padding: 18px;
            z-index: 240;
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
        .btn-remove-confirm {
            border: 1px solid #dc2626;
            background: #dc2626;
            color: #ffffff;
            padding: 8px 16px;
            border-radius: 8px;
            font-size: 13px;
            font-weight: 700;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 6px;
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
            transition: opacity 0.25s ease, transform 0.25s ease;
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
        .error-toast.hide { opacity: 0; transform: translateY(-10px); pointer-events: none; }
        .toast-close { background: none; border: none; color: inherit; font-size: 18px; cursor: pointer; }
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
            display: flex;
            align-items: center;
            gap: 8px;
            z-index: 120;
            opacity: 0;
            visibility: hidden;
            pointer-events: none;
            transform: translateY(10px);
            transition: all 0.25s var(--ease-fluid);
        }
        .preview-toast.show { opacity: 1; visibility: visible; transform: translateY(0); }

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

        @media (max-width: 1120px) {
            .master-grid { grid-template-columns: 1fr 1fr; }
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
            .top-header { padding: 6px 14px; min-height: 60px; }
            .brand-logo { height: 42px; }
            .sidebar { top: 60px; }
            .master-grid { grid-template-columns: 1fr; }
            .form-grid { grid-template-columns: 1fr; }
        }
        @media (max-width: 560px) {
            .user-welcome-text, .profile-caret { display: none; }
            .profile-menu-trigger { min-width: 0; max-width: none; padding: 2px; border-radius: 50%; }
            .bmap-job-grid { grid-template-columns: repeat(2, minmax(0, 1fr)); }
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
                <a href="javascript:void(0)" onclick="var sub=document.getElementById('cfgSubMenu'); sub.style.display = sub.style.display === 'none' ? 'block' : 'none';" style="justify-content: space-between;">
                    <span style="display:flex; align-items:center; gap:12px;"><i class="bi bi-sliders"></i> Configuration</span>
                    <i class="bi bi-chevron-down" style="font-size:12px; width:auto;"></i>
                </a>
                <ul id="cfgSubMenu" style="list-style:none; margin:0; padding:4px 0 6px 0; background:rgba(0,0,0,0.16); display:block;">
                    <li><a href="${createLink(controller: 'configuration', action: 'index', params: [section: 'price', tab: 'price'])}" class="${activeSection == 'price' ? 'active' : ''}" onclick="return switchCfgSection('price', 'price', this);" style="padding:9px 14px 9px 36px; font-size:13px;"><i class="bi bi-currency-rupee" style="font-size:13px;"></i> Price Details</a></li>
                    <li><a href="${createLink(controller: 'configuration', action: 'index', params: [section: 'job', tab: 'master'])}" class="${activeSection == 'job' ? 'active' : ''}" onclick="return switchCfgSection('job', 'master', this);" style="padding:9px 14px 9px 36px; font-size:13px;"><i class="bi bi-briefcase-fill" style="font-size:13px;"></i> Job Details</a></li>
                    <li><a href="${createLink(controller: 'configuration', action: 'index', params: [section: 'party', tab: 'party'])}" class="${activeSection == 'party' ? 'active' : ''}" onclick="return switchCfgSection('party', 'party', this);" style="padding:9px 14px 9px 36px; font-size:13px;"><i class="bi bi-people-fill" style="font-size:13px;"></i> Party Details</a></li>
                    <li><a href="${createLink(controller: 'configuration', action: 'index', params: [section: 'gst', tab: 'gst'])}" class="${activeSection == 'gst' ? 'active' : ''}" onclick="return switchCfgSection('gst', 'gst', this);" style="padding:9px 14px 9px 36px; font-size:13px;"><i class="bi bi-percent" style="font-size:13px;"></i> Tax Details</a></li>
                </ul>
            </li>
        </ul>
    </aside>

    <main class="main-canvas">
        <section class="cfg-unified-header">
            <div class="title-with-back">
                <button type="button" class="btn-back-dash" onclick="goBackPage()" aria-label="Go Back" title="Go Back">
                    <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                        <polyline points="15 18 9 12 15 6"></polyline>
                    </svg>
                </button>
                <div>
                    <h1 id="cfgPageTitle">${activeSection == 'party' ? 'Party Details' : (activeSection == 'price' ? 'Price Details' : (activeSection == 'gst' ? 'Tax Details' : 'Job Details'))}</h1>
                </div>
            </div>
            <div class="cfg-top-actions" id="cfgTopActionsBtns" role="group" aria-label="Configuration sections" style="${activeSection == 'price' ? 'display:none;' : ''}">
                <button type="button" class="cfg-top-btn ${['master', 'party', 'price', 'gst'].contains(activeTab) ? 'active' : ''}" id="cfgBtnBusinessMaster" onclick="selectCfgTopTab(this, 'Business Master')">
                    <i class="bi ${activeSection == 'party' ? 'bi-people-fill' : (activeSection == 'price' ? 'bi-currency-rupee' : (activeSection == 'gst' ? 'bi-percent' : 'bi-briefcase-fill'))}"></i>
                    ${activeSection == 'party' ? 'Party Master' : (activeSection == 'price' ? 'Price Master' : (activeSection == 'gst' ? 'Tax Master' : 'Business Master'))}
                </button>
                <button type="button" class="cfg-top-btn ${activeTab == 'mapping' ? 'active' : ''}" id="cfgBtnMapping" onclick="selectCfgTopTab(this, 'Mapping')">
                    <i class="bi bi-diagram-3-fill"></i> Mapping
                </button>
                <button type="button" class="cfg-top-btn ${activeTab == 'routing' ? 'active' : ''}" id="cfgBtnRouting" onclick="selectCfgTopTab(this, 'Routing')">
                    <i class="bi bi-signpost-split-fill"></i> Routing
                </button>
            </div>
            <span class="panel-count-pill" id="cfgPriceRecordCount" style="${activeSection == 'price' ? '' : 'display:none;'} font-size:13px; padding:5px 14px;">${priceDetails?.size() ?: 0}</span>
        </section>

        <!-- View 1: Business Master (Business Types & Job Names) -->
        <div class="cfg-view-pane ${activeTab == 'master' ? 'active' : ''}" id="cfgViewMaster">
        <section class="master-grid">
            <!-- Panel 1: Business Types -->
            <div class="master-panel">
                <div class="master-panel-head">
                    <div class="master-panel-title">
                        <h2><i class="bi bi-briefcase-fill"></i> 1. Business Types <span class="panel-count-pill">${businessTypes?.size() ?: 0}</span></h2>
                        <div class="master-panel-sub">Select a business type to configure job names</div>
                    </div>
                </div>
                <div class="panel-search-box">
                    <div class="panel-search-wrap">
                        <i class="bi bi-search"></i>
                        <input type="text" id="bizListSearch" class="panel-search-input" placeholder="Search business types..."/>
                    </div>
                </div>
                <div class="master-list" id="bizMasterList">
                    <g:if test="${businessTypes}">
                        <g:each in="${businessTypes}" var="bt">
                            <div class="master-row ${selectedBiz?.id == bt.id ? 'active' : ''}" data-search="${bt.label?.toLowerCase()} ${bt.code?.toLowerCase()}">
                                <a href="${createLink(controller: 'configuration', action: 'index', params: [bizId: bt.id])}" class="master-row-link">
                                    <span class="biz-icon-box"><i class="bi ${bt.icon ?: 'bi-briefcase-fill'}"></i></span>
                                    <span class="master-row-meta">
                                        <strong>${bt.label}</strong>
                                        <span>${bt.subLabel ?: bt.code}</span>
                                    </span>
                                    <span class="mini-count-pill">${jobNameCounts[bt.id] ?: 0} jobs</span>
                                </a>
                                <button type="button" class="btn-icon-edit" title="Edit ${bt.label}"
                                        data-id="${bt.id}"
                                        data-label="${bt.label}"
                                        data-sub-label="${bt.subLabel ?: ''}"
                                        data-icon="${bt.icon ?: 'bi-briefcase-fill'}"
                                        data-customer-mode="${bt.requiresCustomer ? 'REQUIRED' : (bt.showCustomerOptional ? 'OPTIONAL' : 'WALK_IN')}"
                                        data-default-fee="${bt.defaultFee ?: 0}"
                                        data-uses-quantity="${bt.usesQuantity == true}"
                                        onclick="openEditBizModal(this)">
                                    <i class="bi bi-pencil-square"></i>
                                </button>
                                <button type="button" class="btn-icon-del" title="Remove ${bt.label}"
                                        onclick="openRemoveModal('${createLink(controller: 'configuration', action: 'delete', id: bt.id)}', 'Business Type', '${bt.label?.encodeAsJavaScript()}')">
                                    <i class="bi bi-trash3"></i>
                                </button>
                            </div>
                        </g:each>
                    </g:if>
                    <g:else>
                        <div class="empty-state">No business type configured yet.</div>
                    </g:else>
                </div>
            </div>

            <!-- Panel 2: Job Names -->
            <div class="master-panel">
                <div class="master-panel-head">
                    <div class="master-panel-title">
                        <h2><i class="bi bi-card-checklist"></i> 2. Job Names <span class="panel-count-pill">${selectedBiz ? (jobNames?.size() ?: 0) : 0}</span></h2>
                        <div class="master-panel-sub">${selectedBiz ? selectedBiz.label : 'No business type selected'}</div>
                    </div>
                </div>
                <div class="panel-search-box">
                    <div class="panel-search-wrap">
                        <i class="bi bi-search"></i>
                        <input type="text" id="jobListSearch" class="panel-search-input" placeholder="Search job names..."/>
                    </div>
                </div>
                <div class="master-list" id="jobMasterList">
                    <g:if test="${selectedBiz && jobNames}">
                        <g:each in="${jobNames}" var="jn">
                            <g:set var="jnBjm" value="${selectedBizMappingByJobId?.get(jn.id)}"/>
                            <g:set var="jnHasBjmCfg" value="${configuredBjmJobIds?.contains(jn.id)}"/>
                            <g:set var="jnUnitFee" value="${(jnBjm && (jnBjm.routingConfigured == true || jnBjm.serviceRate != null)) ? (jnBjm.serviceRate ?: 0.0G) : (!jnHasBjmCfg ? (jn.defaultFee ?: 0.0G) : 0.0G)}"/>
                            <div class="master-row ${selectedJob?.id == jn.id ? 'active' : ''}" data-search="${jn.label?.toLowerCase()} ${jn.code?.toLowerCase()}">
                                <a href="${createLink(controller: 'configuration', action: 'index', params: [bizId: selectedBiz.id, jobId: jn.id])}" class="master-row-link">
                                    <span class="biz-icon-box"><i class="bi bi-file-earmark-text"></i></span>
                                    <span class="master-row-meta">
                                        <strong>${jn.label}</strong>
                                        <span>&#8377;<g:formatNumber number="${jnUnitFee}" type="number" minFractionDigits="2" maxFractionDigits="2"/></span>
                                    </span>
                                </a>
                                <button type="button" class="btn-icon-edit" title="Edit ${jn.label}"
                                        data-id="${jn.id}"
                                        data-biz-id="${selectedBiz?.id ?: ''}"
                                        data-label="${jn.label}"
                                        data-default-fee="${jnUnitFee}"
                                        data-description="${jn.description ?: ''}"
                                        onclick="openEditJobModal(this)">
                                    <i class="bi bi-pencil-square"></i>
                                </button>
                                <button type="button" class="btn-icon-del" title="Unmap ${jn.label}"
                                        onclick="openRemoveModal('${createLink(controller: 'configuration', action: 'unmapJob', id: jn.id, params: [tab: 'master', bizId: selectedBiz.id])}', 'Job Mapping', '${jn.label?.encodeAsJavaScript()}')">
                                    <i class="bi bi-trash3"></i>
                                </button>
                            </div>
                        </g:each>
                    </g:if>
                    <g:elseif test="${selectedBiz}">
                        <div class="empty-state">No job name configured for <strong>${selectedBiz.label}</strong>.</div>
                    </g:elseif>
                    <g:else>
                        <div class="empty-state">Select or add a Business Type first.</div>
                    </g:else>
                </div>
            </div>

            <!-- Panel 3: Routing -->
            <g:set var="routedJobs" value="${(selectedBiz && jobNames) ? jobNames.findAll { jn ->
                def rBjmTmp = selectedBizMappingByJobId?.get(jn.id)
                rBjmTmp != null && (rBjmTmp.routingConfigured == true || rBjmTmp.serviceRate != null)
            } : []}"/>
            <div class="master-panel">
                <div class="master-panel-head">
                    <div class="master-panel-title">
                        <h2><i class="bi bi-signpost-split-fill"></i> 3. Routing <span class="panel-count-pill">${selectedBiz ? (routedJobs?.size() ?: 0) : 0}</span></h2>
                        <div class="master-panel-sub">${selectedBiz ? selectedBiz.label : 'Insource / Outsource'}</div>
                    </div>
                </div>
                <div class="panel-search-box">
                    <div class="panel-search-wrap">
                        <i class="bi bi-search"></i>
                        <input type="text" id="jobRouteSearch" class="panel-search-input" placeholder="Search routing..."/>
                    </div>
                </div>
                <div class="master-list" id="jobRouteList">
                    <g:if test="${selectedBiz && routedJobs}">
                        <g:each in="${routedJobs}" var="jn">
                            <g:set var="rBjm" value="${selectedBizMappingByJobId?.get(jn.id)}"/>
                            <g:set var="rHasBjmCfg" value="${configuredBjmJobIds?.contains(jn.id)}"/>
                            <g:set var="rUseBjm" value="${rBjm != null && (rBjm.routingConfigured == true || rBjm.serviceRate != null)}"/>
                            <g:set var="rMode" value="${(rUseBjm ? (rBjm.routingType ?: 'INSOURCE') : (!rHasBjmCfg ? (jn.routingType ?: 'INSOURCE') : 'INSOURCE')).toUpperCase()}"/>
                            <g:set var="rPartner" value="${rUseBjm ? rBjm.mayyam?.partyName : (!rHasBjmCfg ? (jn.mayyam?.partyName ?: jn.partnerName) : null)}"/>
                            <g:set var="rGrandTotal" value="${routingTotalByJobId?.get(jn.id) != null ? routingTotalByJobId.get(jn.id) : (rUseBjm ? (rBjm.serviceRate ?: 0.0G) : (!rHasBjmCfg ? (jn.defaultFee ?: 0.0G) : 0.0G))}"/>
                            <div class="master-row" data-search="${jn.label?.toLowerCase()} ${(rPartner ?: '').toLowerCase()} ${rMode.toLowerCase()}" style="justify-content: space-between; padding: 10px 12px;">
                                <div style="min-width:0;">
                                    <div style="font-weight:700; font-size:13px; color:var(--slate-800); white-space:nowrap; overflow:hidden; text-overflow:ellipsis;">${jn.label}</div>
                                    <div style="font-size:11.5px; color:var(--slate-500); margin-top:2px;">
                                        <span class="mono">&#8377;${String.format('%.2f', rGrandTotal as BigDecimal)}</span>
                                        <g:if test="${rMode == 'OUTSOURCE' && rPartner}">
                                            &middot; ${rPartner}
                                        </g:if>
                                    </div>
                                </div>
                                <div style="display:flex; align-items:center; gap:6px; flex-shrink:0;">
                                    <span style="font-size:11px; font-weight:700; padding:3px 9px; border-radius:999px; white-space:nowrap; ${rMode == 'OUTSOURCE' ? 'background:#fff7ed; color:#c2410c; border:1px solid #fed7aa;' : 'background:#ecfdf5; color:#047857; border:1px solid #a7f3d0;'}">
                                        ${rMode == 'OUTSOURCE' ? 'Outsource' : 'Insource'}
                                    </span>
                                    <button type="button" class="btn-icon-edit" title="Edit ${jn.label} routing"
                                            data-biz-id="${selectedBiz.id}"
                                            data-job-id="${jn.id}"
                                            onclick="event.stopPropagation(); openEditJobRoutingModal(this)">
                                        <i class="bi bi-pencil-square"></i>
                                    </button>
                                </div>
                            </div>
                        </g:each>
                    </g:if>
                    <g:elseif test="${selectedBiz}">
                        <div class="empty-state">No routing configured for <strong>${selectedBiz.label}</strong>.</div>
                    </g:elseif>
                    <g:else>
                        <div class="empty-state">Select a Business Type to view routing.</div>
                    </g:else>
                </div>
            </div>
        </section>
        </div>

        <!-- View 2: Mapping (New = Unmapped, Existing = Mapped) -->
        <div class="cfg-view-pane ${activeTab == 'mapping' ? 'active' : ''}" id="cfgViewMapping">
            <section class="cfg-section-card">
                <div class="cfg-section-head">
                    <div class="cfg-section-title">
                        <h2><i class="bi bi-diagram-3-fill"></i> Job to Business Mapping</h2>
                        <div class="cfg-section-sub">Map newly created Job Names to a Business Type or manage existing mappings</div>
                    </div>
                    <div class="cfg-toggle-group" id="mappingToggleGroup" role="tablist" aria-label="Mapping filter">
                        <span class="cfg-toggle-thumb" aria-hidden="true"></span>
                        <button type="button" class="cfg-toggle-pill ${(params.mapFilter ?: 'new') != 'existing' ? 'active' : ''}" id="mapTabNew" onclick="switchMapToggle('new')">
                            New <span class="cfg-toggle-count">${unmappedJobs?.size() ?: 0}</span>
                        </button>
                        <button type="button" class="cfg-toggle-pill ${params.mapFilter == 'existing' ? 'active' : ''}" id="mapTabExisting" onclick="switchMapToggle('existing')">
                            Existing <span class="cfg-toggle-count">${mappedJobs?.size() ?: 0}</span>
                        </button>
                    </div>
                </div>

                <!-- New (Unmapped Jobs) -->
                <div id="mapPaneNew" class="cfg-swap-pane" style="${(params.mapFilter ?: 'new') != 'existing' ? '' : 'display: none;'}">
                    <g:if test="${unmappedJobs}">
                        <div class="cfg-table-wrap">
                            <table class="cfg-table">
                                <thead>
                                    <tr>
                                        <th>Job Name</th>
                                        <th>Status</th>
                                        <th>Select Business Type</th>
                                        <th style="text-align: right;">Action</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <g:each in="${unmappedJobs}" var="uj">
                                        <tr>
                                            <td>
                                                <div style="font-weight: 700; color: var(--navy-900);">${uj.label}</div>
                                                <g:if test="${uj.description}">
                                                    <div style="font-size: 11.5px; color: var(--slate-500);">${uj.description}</div>
                                                </g:if>
                                            </td>
                                            <td><span class="pill-chip req-pill">New (Unmapped)</span></td>
                                            <td>
                                                <form action="${createLink(controller: 'configuration', action: 'mapJob')}" method="POST" id="mapForm_${uj.id}" style="display: flex; align-items: center; gap: 8px; margin: 0;">
                                                    <input type="hidden" name="jobId" value="${uj.id}"/>
                                                    <input type="hidden" name="mapFilter" value="new"/>
                                                    <select name="businessTypeId" class="cfg-inline-select" style="min-width: 220px;" required>
                                                        <option value="">-- Choose Business Type --</option>
                                                        <g:each in="${businessTypes}" var="bt">
                                                            <option value="${bt.id}">${bt.label}</option>
                                                        </g:each>
                                                    </select>
                                                </form>
                                            </td>
                                            <td style="text-align: right;">
                                                <div style="display: inline-flex; gap: 6px; justify-content: flex-end; align-items: center;">
                                                    <button type="submit" form="mapForm_${uj.id}" class="btn-mini-action primary">
                                                        <i class="bi bi-link-45deg"></i> Map to Business
                                                    </button>
                                                    <button type="button" class="btn-mini-action warn" title="Delete ${uj.label}"
                                                            onclick="openRemoveModal('${createLink(controller: 'configuration', action: 'deleteJobName', id: uj.id, params: [tab: 'mapping', mapFilter: 'new'])}', 'Unmapped Job', '${uj.label?.encodeAsJavaScript()}')">
                                                        <i class="bi bi-trash3"></i> Delete
                                                    </button>
                                                </div>
                                            </td>
                                        </tr>
                                    </g:each>
                                </tbody>
                            </table>
                        </div>
                    </g:if>
                    <g:else>
                        <div class="empty-state">
                            No unmapped (<strong>New</strong>) job names right now. To add an unmapped job, click <strong>Business Master</strong> and enter a Job Name without a Business Type.
                        </div>
                    </g:else>
                </div>

                <!-- Existing (Mapped Jobs) -->
                <div id="mapPaneExisting" class="cfg-swap-pane" style="${params.mapFilter == 'existing' ? '' : 'display: none;'}">
                    <g:if test="${mappedJobs}">
                        <div class="cfg-table-wrap">
                            <table class="cfg-table">
                                <thead>
                                    <tr>
                                        <th>Job Name</th>
                                        <th>Current Business Type</th>
                                        <th>Change Business Type</th>
                                        <th style="text-align: right;">Actions</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <g:each in="${mappedJobs}" var="mj">
                                        <tr>
                                            <td>
                                                <div style="font-weight: 700; color: var(--navy-900);">${mj.jobName?.label}</div>
                                                <div style="font-size: 11.5px; color: var(--slate-500);">&#8377;<g:formatNumber number="${(mj.serviceRate != null ? mj.serviceRate : (!configuredBjmJobIds?.contains(mj.jobName?.id) ? (mj.jobName?.defaultFee ?: 0) : 0))}" type="number" minFractionDigits="2" maxFractionDigits="2"/></div>
                                            </td>
                                            <td><span class="pill-chip"><i class="bi ${mj.businessType?.icon ?: 'bi-briefcase-fill'}"></i> ${mj.businessType?.label}</span></td>
                                            <td>
                                                <form action="${createLink(controller: 'configuration', action: 'mapJob')}" method="POST" id="remapForm_${mj.id}" style="margin: 0;">
                                                    <input type="hidden" name="mappingId" value="${mj.id}"/>
                                                    <input type="hidden" name="jobId" value="${mj.jobName?.id}"/>
                                                    <input type="hidden" name="mapFilter" value="existing"/>
                                                    <select name="businessTypeId" class="cfg-inline-select" style="min-width: 210px;" required>
                                                        <g:each in="${businessTypes}" var="bt">
                                                            <option value="${bt.id}" ${mj.businessType?.id == bt.id ? 'selected' : ''}>${bt.label}</option>
                                                        </g:each>
                                                    </select>
                                                </form>
                                            </td>
                                            <td style="text-align: right;">
                                                <div style="display: inline-flex; gap: 6px; justify-content: flex-end;">
                                                    <button type="submit" form="remapForm_${mj.id}" class="btn-mini-action primary">
                                                        <i class="bi bi-check2"></i> Update
                                                    </button>
                                                    <form action="${createLink(controller: 'configuration', action: 'unmapJob', id: mj.jobName?.id, params: [mappingId: mj.id, bizId: mj.businessType?.id])}" method="POST" style="margin: 0;">
                                                        <button type="submit" class="btn-mini-action warn" title="Move back to New (Unmapped)">
                                                            <i class="bi bi-x-circle"></i> Unmap
                                                        </button>
                                                    </form>
                                                </div>
                                            </td>
                                        </tr>
                                    </g:each>
                                </tbody>
                            </table>
                        </div>
                    </g:if>
                    <g:else>
                        <div class="empty-state">No existing mapped jobs yet.</div>
                    </g:else>
                </div>
            </section>
        </div>

        <!-- View 4: Party Details (3-Box Layout) -->
        <div class="cfg-view-pane ${activeTab == 'party' ? 'active' : ''}" id="cfgViewParty">
        <section class="master-grid">
            <!-- Box 1: Parties -->
            <div class="master-panel">
                <div class="master-panel-head">
                    <div class="master-panel-title">
                        <h2><i class="bi bi-people-fill"></i> 1. Parties <span class="panel-count-pill">${partyDetails?.size() ?: 0}</span></h2>
                        <div class="master-panel-sub">Select a party to edit or delete</div>
                    </div>
                </div>
                <div class="panel-search-box">
                    <div class="panel-search-wrap">
                        <i class="bi bi-search"></i>
                        <input type="text" id="partyListSearch" class="panel-search-input" placeholder="Search parties..."/>
                    </div>
                </div>
                <div class="master-list" id="partyMasterList">
                    <g:if test="${partyDetails}">
                        <g:each in="${partyDetails}" var="pt">
                            <div class="master-row party-select-row" data-search="${pt.partyName?.toLowerCase()} ${(pt.mobileNumber ?: '').toLowerCase()} ${(pt.gstin ?: '').toLowerCase()} ${(pt.mayyamType ?: '').toLowerCase()}" style="justify-content: space-between; padding: 10px 12px; cursor:pointer;"
                                 onclick="selectPartyRow(this, '${pt.partyName?.encodeAsJavaScript()}')">
                                <div style="min-width:0; flex:1;">
                                    <div style="font-weight:700; font-size:13px; color:var(--slate-800); white-space:nowrap; overflow:hidden; text-overflow:ellipsis;">
                                        ${pt.partyName}
                                        <span style="font-size:10px; font-weight:700; padding:2px 6px; border-radius:999px; margin-left:4px; ${pt.mayyamType == 'INSOURCE' ? 'background:#ecfdf5; color:#047857;' : 'background:#fff7ed; color:#c2410c;'}">${pt.mayyamType == 'INSOURCE' ? 'Insource' : 'Outsource'}</span>
                                    </div>
                                    <div style="font-size:11.5px; color:var(--slate-500); margin-top:2px;">
                                        <span class="mono">${pt.mobileNumber}</span>
                                        <g:if test="${pt.gstin}"> &middot; ${pt.gstin}</g:if>
                                    </div>
                                </div>
                                <div style="display:flex; gap:4px; flex-shrink:0;" onclick="event.stopPropagation();">
                                    <button type="button" class="btn-mini-action primary"
                                            onclick="editParty('${pt.id}', '${pt.partyName?.encodeAsJavaScript()}', '${(pt.contactPerson ?: '').encodeAsJavaScript()}', '${(pt.mobileNumber ?: '').encodeAsJavaScript()}', '${(pt.email ?: '').encodeAsJavaScript()}', '${(pt.gstin ?: '').encodeAsJavaScript()}', '${(pt.address ?: '').encodeAsJavaScript()}', '${(pt.mayyamType ?: 'OUTSOURCE').encodeAsJavaScript()}', '${(pt.latitude ?: '').encodeAsJavaScript()}', '${(pt.longitude ?: '').encodeAsJavaScript()}')">
                                        <i class="bi bi-pencil-square"></i>
                                    </button>
                                    <g:form controller="configuration" action="deleteParty" method="POST" style="display:inline;">
                                        <input type="hidden" name="id" value="${pt.id}"/>
                                        <button type="submit" class="btn-mini-action warn" onclick="return confirm('Delete this party?')">
                                            <i class="bi bi-trash"></i>
                                        </button>
                                    </g:form>
                                </div>
                            </div>
                        </g:each>
                    </g:if>
                    <g:else>
                        <div class="empty-state">No parties added yet.</div>
                    </g:else>
                </div>
            </div>

            <!-- Box 2: Mapping (Read-Only, empty until party selected) -->
            <div class="master-panel">
                <div class="master-panel-head">
                    <div class="master-panel-title">
                        <h2><i class="bi bi-diagram-3-fill"></i> 2. Mapping <span class="panel-count-pill" id="partyMapCount">0</span></h2>
                        <div class="master-panel-sub" id="partyMapSub">Select a party</div>
                    </div>
                </div>
                <div class="panel-search-box">
                    <div class="panel-search-wrap">
                        <i class="bi bi-search"></i>
                        <input type="text" id="partyMapSearch" class="panel-search-input" placeholder="Search mapping..."/>
                    </div>
                </div>
                <div class="master-list" id="partyMapList">
                    <div class="empty-state" id="partyMapEmpty">Select a party to view mapped jobs.</div>
                    <g:each in="${routingJobs}" var="rj">
                        <div class="master-row party-map-row" data-party="${(rj.partnerName ?: '').toLowerCase()}"
                             data-search="${rj.label?.toLowerCase()} ${(bizLabelsByJobId?.get(rj.id) ?: '').toLowerCase()} ${(rj.partnerName ?: '').toLowerCase()}"
                             data-job-id="${rj.id}"
                             data-biz-label="${bizLabelsByJobId?.get(rj.id) ?: 'Unmapped'}"
                             data-job-label="${rj.label}"
                             data-service-rate="${rj.serviceCharge != null ? rj.serviceCharge : (rj.defaultFee ?: 0)}"
                             data-gst-applied="${rj.gstApplied ? 'true' : 'false'}"
                             style="display:none; justify-content: space-between; padding: 10px 12px; cursor:pointer;"
                             onclick="selectPartyJobRow(this, '${rj.id}')">
                            <div style="min-width:0; flex:1;">
                                <div style="font-weight:700; font-size:13px; color:var(--slate-800); white-space:nowrap; overflow:hidden; text-overflow:ellipsis;">${rj.label}</div>
                                <div style="font-size:11px; color:var(--slate-500); margin-top:2px;">
                                    ${bizLabelsByJobId?.get(rj.id) ?: 'Unmapped'}
                                </div>
                            </div>
                            <span style="font-size:11px; font-weight:700; padding:3px 9px; border-radius:999px; white-space:nowrap; background:#eff6ff; color:#1d4ed8; border:1px solid #bfdbfe;">
                                ${rj.partnerName ?: 'Unassigned'}
                            </span>
                        </div>
                    </g:each>
                </div>
            </div>

            <!-- Box 3: Routing (empty until party selected) -->
            <div class="master-panel">
                <div class="master-panel-head">
                    <div class="master-panel-title">
                        <h2><i class="bi bi-signpost-split-fill"></i> 3. Routing <span class="panel-count-pill" id="partyRouteCount">0</span></h2>
                        <div class="master-panel-sub" id="partyRouteSub">Select a party</div>
                    </div>
                </div>
                <div class="panel-search-box">
                    <div class="panel-search-wrap">
                        <i class="bi bi-search"></i>
                        <input type="text" id="partyRouteSearch" class="panel-search-input" placeholder="Search routing..."/>
                    </div>
                </div>
                <div class="master-list" id="partyRouteList">
                    <div class="empty-state" id="partyRouteEmpty">Select a party to view routing.</div>
                    <g:each in="${routingJobs}" var="rj">
                        <g:set var="rMode" value="${(rj.routingType ?: 'INSOURCE').toUpperCase()}"/>
                        <div class="master-row party-route-row" data-party="${(rj.partnerName ?: '').toLowerCase()}"
                             data-search="${rj.label?.toLowerCase()} ${(rj.partnerName ?: '').toLowerCase()} ${rMode.toLowerCase()}"
                             data-job-id="${rj.id}"
                             data-biz-label="${bizLabelsByJobId?.get(rj.id) ?: 'Unmapped'}"
                             data-job-label="${rj.label}"
                             data-service-rate="${rj.serviceCharge != null ? rj.serviceCharge : (rj.defaultFee ?: 0)}"
                             data-gst-applied="${rj.gstApplied ? 'true' : 'false'}"
                             style="display:none; justify-content: space-between; padding: 10px 12px; cursor:pointer;"
                             onclick="selectPartyJobRow(this, '${rj.id}')">
                            <div style="min-width:0;">
                                <div style="font-weight:700; font-size:13px; color:var(--slate-800); white-space:nowrap; overflow:hidden; text-overflow:ellipsis;">${rj.label}</div>
                                <div style="font-size:11.5px; color:var(--slate-500); margin-top:2px;">
                                    <span class="mono">&#8377;${String.format('%.2f', (rj.defaultFee != null ? rj.defaultFee : 0.0G) as BigDecimal)}</span>
                                    <g:if test="${rMode == 'OUTSOURCE' && rj.partnerName}"> &middot; ${rj.partnerName}</g:if>
                                </div>
                            </div>
                            <span style="font-size:11px; font-weight:700; padding:3px 9px; border-radius:999px; white-space:nowrap; ${rMode == 'OUTSOURCE' ? 'background:#fff7ed; color:#c2410c; border:1px solid #fed7aa;' : 'background:#ecfdf5; color:#047857; border:1px solid #a7f3d0;'}">
                                ${rMode == 'OUTSOURCE' ? 'Outsource' : 'Insource'}
                            </span>
                        </div>
                    </g:each>
                </div>
            </div>
        </section>
        </div>

        <!-- View 5: Price Details (Per Business Type & Job Name, backed by price_details table) -->
        <div class="cfg-view-pane ${activeTab == 'price' ? 'active' : ''}" id="cfgViewPrice">
            <g:set var="pTotal" value="${priceDetails?.size() ?: 0}"/>
            <g:set var="pInsource" value="${priceDetails?.count { (it.routingType ?: 'INSOURCE').toUpperCase() == 'INSOURCE' } ?: 0}"/>
            <g:set var="pOutsource" value="${pTotal - pInsource}"/>
            <g:set var="pGst" value="${priceDetails?.count { it.gstApplied == true } ?: 0}"/>
            <div style="display:flex; flex-direction:column; flex:1; min-height:0;">
                <g:if test="${priceDetails}">
                    <div class="cfg-table-wrap" style="padding: 2px 4px;">
                        <table id="priceOverviewTable" style="width:100%; border-collapse:separate; border-spacing:0 8px; font-size:13px;">
                            <thead>
                                <tr>
                                    <th style="padding:6px 16px; font-size:11px; font-weight:700; text-transform:uppercase; letter-spacing:0.06em; color:var(--slate-500); text-align:left;">Job Name &amp; Business Type</th>
                                    <th style="padding:6px 14px; font-size:11px; font-weight:700; text-transform:uppercase; letter-spacing:0.06em; color:var(--slate-500); text-align:left;">Source Type</th>
                                    <th style="padding:6px 14px; font-size:11px; font-weight:700; text-transform:uppercase; letter-spacing:0.06em; color:var(--slate-500); text-align:left;">Party Name</th>
                                    <th style="padding:6px 14px; font-size:11px; font-weight:700; text-transform:uppercase; letter-spacing:0.06em; color:var(--slate-500); text-align:right;">Party Rate</th>
                                    <th style="padding:6px 14px; font-size:11px; font-weight:700; text-transform:uppercase; letter-spacing:0.06em; color:var(--slate-500); text-align:right;">Service Rate</th>
                                    <th style="padding:6px 14px; font-size:11px; font-weight:700; text-transform:uppercase; letter-spacing:0.06em; color:var(--slate-500); text-align:center;">Tax</th>
                                    <th style="padding:6px 14px; font-size:11px; font-weight:700; text-transform:uppercase; letter-spacing:0.06em; color:var(--slate-500); text-align:right;">Tax Amount</th>
                                    <th style="padding:6px 16px; font-size:11px; font-weight:700; text-transform:uppercase; letter-spacing:0.06em; color:var(--slate-500); text-align:right;">Total Price</th>
                                </tr>
                            </thead>
                            <tbody>
                                <g:each in="${priceDetails}" var="pd">
                                    <g:set var="rMode" value="${(pd.routingType ?: 'INSOURCE').toUpperCase()}"/>
                                    <g:set var="bizLabel" value="${pd.businessType?.label ?: 'Unmapped'}"/>
                                    <g:set var="bizIcon" value="${pd.businessType?.icon ?: 'bi-briefcase-fill'}"/>
                                    <g:set var="partyDisplay" value="${(pd.partyName && !(rMode == 'INSOURCE' && (pd.partyName in ['In-House Shop', 'In-House Store']))) ? pd.partyName : (pd.mayyam?.partyName ?: (rMode == 'OUTSOURCE' ? 'Unassigned' : storeName))}"/>
                                    <g:set var="partyVal" value="${(pd.partyRate != null ? pd.partyRate : 0.0G) as BigDecimal}"/>
                                    <g:set var="svcVal" value="${(pd.serviceRate != null ? pd.serviceRate : 0.0G) as BigDecimal}"/>
                                    <g:set var="taxPctVal" value="${(pd.taxPercent != null ? pd.taxPercent : 0.0G) as BigDecimal}"/>
                                    <g:set var="taxAmtVal" value="${(pd.taxAmount != null ? pd.taxAmount : 0.0G) as BigDecimal}"/>
                                    <g:set var="totalVal" value="${(pd.grandTotal != null ? pd.grandTotal : (svcVal + partyVal + taxAmtVal)) as BigDecimal}"/>
                                    <tr style="background:#ffffff; box-shadow:0 3px 10px -4px rgba(15,23,42,0.1); transition:transform 0.15s ease, box-shadow 0.15s ease;"
                                        onmouseover="this.style.transform='translateY(-1px)'; this.style.boxShadow='0 8px 18px -6px rgba(22,91,201,0.18)';"
                                        onmouseout="this.style.transform=''; this.style.boxShadow='0 3px 10px -4px rgba(15,23,42,0.1)';">
                                        <td style="padding:13px 16px; border-top:1px solid #e2e8f0; border-bottom:1px solid #e2e8f0; border-left:4px solid ${rMode == 'OUTSOURCE' ? '#f97316' : '#165bc9'}; border-radius:12px 0 0 12px;">
                                            <div style="display:flex; align-items:center; gap:11px;">
                                                <span style="width:34px; height:34px; border-radius:9px; background:linear-gradient(135deg,#eff6ff,#dbeafe); color:#165bc9; display:inline-flex; align-items:center; justify-content:center; font-size:15px; flex-shrink:0;">
                                                    <i class="bi ${bizIcon ?: 'bi-briefcase-fill'}"></i>
                                                </span>
                                                <div>
                                                    <div style="font-weight:700; color:var(--navy-900); font-size:13.5px;">${pd.jobName?.label}</div>
                                                    <div style="font-size:11.5px; color:var(--slate-500); margin-top:1px;">${bizLabel}</div>
                                                </div>
                                            </div>
                                        </td>
                                        <td style="padding:13px 14px; border-top:1px solid #e2e8f0; border-bottom:1px solid #e2e8f0;">
                                            <span style="display:inline-flex; align-items:center; gap:5px; font-size:11.5px; font-weight:700; padding:4px 11px; border-radius:999px; ${rMode == 'OUTSOURCE' ? 'background:#fff7ed; color:#c2410c; border:1px solid #fed7aa;' : 'background:#ecfdf5; color:#047857; border:1px solid #a7f3d0;'}">
                                                <i class="bi ${rMode == 'OUTSOURCE' ? 'bi-building' : 'bi-shop'}"></i>
                                                ${rMode == 'OUTSOURCE' ? 'Outsource' : 'Insource'}
                                            </span>
                                        </td>
                                        <td style="padding:13px 14px; border-top:1px solid #e2e8f0; border-bottom:1px solid #e2e8f0; color:var(--slate-700); font-weight:600;">
                                            <i class="bi ${rMode == 'OUTSOURCE' ? 'bi-person-badge' : 'bi-house-check'}" style="color:var(--slate-400); margin-right:6px;"></i>${partyDisplay}
                                        </td>
                                        <td class="mono" style="padding:13px 14px; border-top:1px solid #e2e8f0; border-bottom:1px solid #e2e8f0; text-align:right; font-weight:800; color:var(--navy-900); font-size:13.5px;">
                                            <span style="color:var(--slate-400); font-weight:500;">&#8377;</span>${String.format('%.2f', partyVal)}
                                        </td>
                                        <td class="mono" style="padding:13px 14px; border-top:1px solid #e2e8f0; border-bottom:1px solid #e2e8f0; text-align:right; font-weight:800; color:var(--navy-900); font-size:13.5px;">
                                            <span style="color:var(--slate-400); font-weight:500;">&#8377;</span>${String.format('%.2f', svcVal)}
                                        </td>
                                        <td style="padding:13px 14px; border-top:1px solid #e2e8f0; border-bottom:1px solid #e2e8f0; text-align:center;">
                                            <span style="display:inline-flex; align-items:center; gap:4px; font-size:11.5px; font-weight:700; padding:4px 11px; border-radius:999px; ${pd.gstApplied ? 'background:#ecfdf5; color:#047857; border:1px solid #a7f3d0;' : 'background:#fef2f2; color:#dc2626; border:1px solid #fecaca;'}">
                                                <i class="bi ${pd.gstApplied ? 'bi-check-circle-fill' : 'bi-x-circle-fill'}"></i>
                                                ${pd.gstApplied ? (taxPctVal > 0 ? (String.format('%.2f', taxPctVal).replaceAll(/\.00$/, '') + '%') : 'Yes') : 'No'}
                                            </span>
                                        </td>
                                        <td class="mono" style="padding:13px 14px; border-top:1px solid #e2e8f0; border-bottom:1px solid #e2e8f0; text-align:right; font-weight:800; color:var(--navy-900); font-size:13.5px;">
                                            <span style="color:var(--slate-400); font-weight:500;">&#8377;</span>${String.format('%.2f', taxAmtVal)}
                                        </td>
                                        <td class="mono" style="padding:13px 16px; border-top:1px solid #e2e8f0; border-bottom:1px solid #e2e8f0; border-right:1px solid #e2e8f0; border-radius:0 12px 12px 0; text-align:right; font-weight:800; color:#165bc9; font-size:13.5px;">
                                            <span style="color:var(--slate-400); font-weight:500;">&#8377;</span>${String.format('%.2f', totalVal)}
                                        </td>
                                    </tr>
                                </g:each>
                            </tbody>
                        </table>
                    </div>
                    <div style="margin-top:8px; padding:10px 16px; background:#ffffff; border:1px solid var(--slate-200); border-radius:12px; display:flex; align-items:center; justify-content:space-between; font-size:12px; color:var(--slate-500); font-weight:600; flex-shrink:0;">
                        <span>Total Services: <strong style="color:var(--navy-900);">${pTotal}</strong></span>
                        <span style="display:flex; gap:16px;">
                            <span>Insource: <strong style="color:#047857;">${pInsource}</strong></span>
                            <span>Outsource: <strong style="color:#c2410c;">${pOutsource}</strong></span>
                            <span>Tax Enabled: <strong style="color:#165bc9;">${pGst}</strong></span>
                        </span>
                    </div>
                </g:if>
                <g:else>
                    <div class="cfg-section-card"><div class="empty-state">No jobs mapped yet.</div></div>
                </g:else>
            </div>
        </div>

        <!-- View 6: Tax Details (3-Box Layout matching Job/Party Details) -->
        <div class="cfg-view-pane ${activeTab == 'gst' ? 'active' : ''}" id="cfgViewGst">
            <section class="master-grid">
                <!-- Box 1: Tax Master -->
                <div class="master-panel">
                    <div class="master-panel-head">
                        <div class="master-panel-title">
                            <h2><i class="bi bi-percent"></i> 1. Tax Master <span class="panel-count-pill">${taxTypeMasters?.size() ?: 0}</span></h2>
                            <div class="master-panel-sub">Select a tax type to view mapped tax names</div>
                        </div>
                    </div>
                    <div class="panel-search-box">
                        <div class="panel-search-wrap">
                            <i class="bi bi-search"></i>
                            <input type="text" id="taxListSearch" class="panel-search-input" placeholder="Search tax type..."/>
                        </div>
                    </div>
                    <div class="master-list" id="taxMasterList">
                        <g:if test="${taxTypeMasters}">
                            <g:each in="${taxTypeMasters}" var="tm">
                                <g:set var="mappedTaxNameCnt" value="${taxTypeMappings?.count { it.taxTypeId == tm.id } ?: 0}"/>
                                <div class="master-row tax-select-row" data-tax-id="${tm.id}" data-search="${tm.label?.toLowerCase()} ${tm.taxCategory?.toLowerCase()}"
                                     style="justify-content: space-between; padding: 10px 12px; cursor:pointer;"
                                     onclick="selectTaxMasterRow(this, '${tm.id}', '${tm.label?.encodeAsJavaScript()}')">
                                    <div style="display:flex; align-items:center; gap:9px; min-width:0; flex:1;">
                                        <span class="biz-icon-box"><i class="bi ${tm.taxCategory == 'NORMAL_TAX' ? 'bi-bank2' : 'bi-percent'}"></i></span>
                                        <div style="min-width:0;">
                                            <div style="font-weight:700; font-size:13px; color:var(--slate-800); white-space:nowrap; overflow:hidden; text-overflow:ellipsis;">${tm.label}</div>
                                            <div style="font-size:11.5px; color:var(--slate-500); white-space:nowrap; overflow:hidden; text-overflow:ellipsis;">
                                                ${tm.description ?: 'Tax Type'}
                                            </div>
                                        </div>
                                    </div>
                                    <div style="display:flex; align-items:center; gap:6px; flex-shrink:0;" onclick="event.stopPropagation();">
                                        <span class="mini-count-pill">${mappedTaxNameCnt} tax${mappedTaxNameCnt == 1 ? '' : 'es'}</span>
                                        <button type="button" class="btn-icon-edit" title="Edit ${tm.label}"
                                                data-id="${tm.id}"
                                                data-master-type="TAX_TYPE"
                                                data-category="${tm.taxCategory ?: 'GST'}"
                                                data-name="${tm.label}"
                                                data-description="${tm.description ?: ''}"
                                                onclick="openEditTaxMasterModal(this)">
                                            <i class="bi bi-pencil-square"></i>
                                        </button>
                                        <button type="button" class="btn-icon-del" title="Remove ${tm.label}"
                                                onclick="openRemoveModal('${createLink(controller: 'configuration', action: 'deleteTaxMaster', id: tm.id, params: [masterType: 'TAX_TYPE'])}', 'Tax Type', '${tm.label?.encodeAsJavaScript()}')">
                                            <i class="bi bi-trash3"></i>
                                        </button>
                                    </div>
                                </div>
                            </g:each>
                        </g:if>
                        <g:else>
                            <div class="empty-state">No Tax Type configured yet.</div>
                        </g:else>
                    </div>
                </div>

                <!-- Box 2: Mapping -->
                <div class="master-panel">
                    <div class="master-panel-head">
                        <div class="master-panel-title">
                            <h2><i class="bi bi-diagram-3-fill"></i> 2. Mapping <span class="panel-count-pill" id="taxMapCount">0</span></h2>
                            <div class="master-panel-sub" id="taxMapSub">Select a tax</div>
                        </div>
                    </div>
                    <div class="panel-search-box">
                        <div class="panel-search-wrap">
                            <i class="bi bi-search"></i>
                            <input type="text" id="taxMapSearch" class="panel-search-input" placeholder="Search mapping..."/>
                        </div>
                    </div>
                    <div class="master-list" id="taxMapList">
                        <div class="empty-state" id="taxMapEmpty">Select a tax to view mappings.</div>
                        <g:each in="${taxTypeMappings}" var="ttm">
                            <div class="master-row tax-map-row"
                                 data-tax-id="${ttm.taxTypeId}"
                                 data-tax-name-id="${ttm.taxNameId}"
                                 data-tax-name-label="${ttm.taxNameLabel}"
                                 data-search="${ttm.taxNameLabel?.toLowerCase()} ${(ttm.taxNameDesc ?: '').toLowerCase()} ${(ttm.taxTypeName ?: '').toLowerCase()}"
                                 style="display:none; justify-content: space-between; padding: 10px 12px; cursor:pointer;"
                                 onclick="selectTaxNameRow(this, '${ttm.taxNameId}', '${ttm.taxNameLabel?.encodeAsJavaScript()}')">
                                <div style="min-width:0; flex:1;">
                                    <div style="font-weight:700; font-size:13px; color:var(--slate-800); white-space:nowrap; overflow:hidden; text-overflow:ellipsis;">${ttm.taxNameLabel}</div>
                                    <div style="font-size:11px; color:var(--slate-500); margin-top:2px;">
                                        ${ttm.taxNameDesc ?: 'Tax Name'}
                                    </div>
                                </div>
                                <div style="display:flex; align-items:center; gap:6px; flex-shrink:0;" onclick="event.stopPropagation();">
                                    <span style="font-size:11px; font-weight:700; padding:3px 9px; border-radius:999px; white-space:nowrap; background:#eff6ff; color:#1d4ed8; border:1px solid #bfdbfe;">
                                        ${ttm.taxTypeName}
                                    </span>
                                    <button type="button" class="btn-icon-edit" title="Edit ${ttm.taxNameLabel} mapping"
                                            data-type-id="${ttm.taxTypeId ?: ''}"
                                            onclick="openEditTaxMapModal(this)">
                                        <i class="bi bi-pencil-square"></i>
                                    </button>
                                    <button type="button" class="btn-icon-del" title="Unmap ${ttm.taxNameLabel}"
                                            onclick="openRemoveModal('${createLink(controller: 'configuration', action: 'unmapTaxName', id: ttm.taxNameId, params: [typeId: ttm.taxTypeId])}', 'Tax Mapping', '${ttm.taxNameLabel?.encodeAsJavaScript()}')">
                                        <i class="bi bi-trash3"></i>
                                    </button>
                                </div>
                            </div>
                        </g:each>
                        <g:each in="${taxJobMappings}" var="tjm">
                            <g:set var="tjmMode" value="${(tjm.jobName?.routingType ?: 'INSOURCE').toUpperCase()}"/>
                            <g:set var="tjmParty" value="${tjm.jobName?.mayyam?.partyName ?: tjm.jobName?.partnerName ?: (tjmMode == 'OUTSOURCE' ? 'Unassigned' : (storeName ?: 'E-Sevai Store'))}"/>
                            <div class="master-row tax-map-row"
                                 data-tax-id="${tjm.taxName?.id}"
                                 data-tjm-id="${tjm.id}"
                                 data-search="${(tjm.jobName?.label ?: '').toLowerCase()} ${(tjm.businessType?.label ?: (bizLabelsByJobId?.get(tjm.jobName?.id) ?: '')).toLowerCase()} ${(tjm.taxName?.label ?: '').toLowerCase()}"
                                 data-tax-cat="${tjm.taxName?.taxCategory ?: 'GST'}"
                                 data-tax-name="${tjm.taxName?.label ?: ''}"
                                 data-biz-id="${tjm.businessType?.id ?: ''}"
                                 data-biz-name="${tjm.businessType?.label ?: (bizLabelsByJobId?.get(tjm.jobName?.id) ?: 'Unmapped')}"
                                 data-job-name="${tjm.jobName?.label ?: ''}"
                                 data-work-source="${tjmMode == 'OUTSOURCE' ? 'Outsource' : 'Insource'}"
                                 data-party-name="${tjmParty}"
                                 data-sgst="${tjm.sgstPercent != null ? tjm.sgstPercent : 0}"
                                 data-cgst="${tjm.cgstPercent != null ? tjm.cgstPercent : 0}"
                                 data-igst="${tjm.igstPercent != null ? tjm.igstPercent : 0}"
                                 data-tax-pct="${tjm.taxPercent != null ? tjm.taxPercent : 0}"
                                 style="display:none; justify-content: space-between; padding: 10px 12px; cursor:pointer;"
                                 onclick="selectTaxMappedJobRow(this)">
                                <div style="min-width:0; flex:1;">
                                    <div style="font-weight:700; font-size:13px; color:var(--slate-800); white-space:nowrap; overflow:hidden; text-overflow:ellipsis;">${tjm.jobName?.label}</div>
                                    <div style="font-size:11px; color:var(--slate-500); margin-top:2px;">
                                        ${tjm.businessType?.label ?: (bizLabelsByJobId?.get(tjm.jobName?.id) ?: 'Unmapped')}
                                    </div>
                                </div>
                                <div style="display:flex; align-items:center; gap:6px; flex-shrink:0;" onclick="event.stopPropagation();">
                                    <span style="font-size:11px; font-weight:700; padding:3px 9px; border-radius:999px; white-space:nowrap; background:#eff6ff; color:#1d4ed8; border:1px solid #bfdbfe;">
                                        ${tjm.taxName?.label}
                                    </span>
                                    <button type="button" class="btn-icon-edit" title="Edit ${tjm.jobName?.label} mapping"
                                            data-id="${tjm.taxName?.id ?: ''}"
                                            data-name="${tjm.taxName?.label ?: ''}"
                                            data-description="${tjm.taxName?.description ?: ''}"
                                            onclick="openEditTaxMapModal(this)">
                                        <i class="bi bi-pencil-square"></i>
                                    </button>
                                    <button type="button" class="btn-icon-del" title="Unmap ${tjm.jobName?.label}"
                                            onclick="openRemoveModal('${createLink(controller: 'configuration', action: 'deleteTaxMapping', id: tjm.id)}', 'Tax Mapping', '${tjm.jobName?.label?.encodeAsJavaScript()}')">
                                        <i class="bi bi-trash3"></i>
                                    </button>
                                </div>
                            </div>
                        </g:each>
                    </div>
                </div>

                <!-- Box 3: Routing -->
                <div class="master-panel">
                    <div class="master-panel-head">
                        <div class="master-panel-title">
                            <h2><i class="bi bi-signpost-split-fill"></i> 3. Routing <span class="panel-count-pill" id="taxRouteCount">0</span></h2>
                            <div class="master-panel-sub" id="taxRouteSub">Select a tax</div>
                        </div>
                    </div>
                    <div class="panel-search-box">
                        <div class="panel-search-wrap">
                            <i class="bi bi-search"></i>
                            <input type="text" id="taxRouteSearch" class="panel-search-input" placeholder="Search routing..."/>
                        </div>
                    </div>
                    <div class="master-list" id="taxRouteList">
                        <div class="empty-state" id="taxRouteEmpty">Select a tax to view routing.</div>
                        <g:each in="${taxJobMappings}" var="tjm">
                            <g:set var="effPct" value="${(tjm.taxPercent != null ? tjm.taxPercent : 0.0G) as BigDecimal}"/>
                            <g:set var="trParentTypeId" value="${primaryTypeIdByNameId?.get(tjm.taxName?.id) ?: tjm.taxName?.id}"/>
                            <div class="master-row tax-route-row" data-tax-id="${trParentTypeId}" data-tjm-id="${tjm.id}"
                                 data-search="${(tjm.jobName?.label ?: '').toLowerCase()} ${(tjm.taxName?.label ?: '').toLowerCase()} ${(tjm.businessType?.label ?: (bizLabelsByJobId?.get(tjm.jobName?.id) ?: '')).toLowerCase()}"
                                 style="display:none; justify-content: space-between; padding: 10px 12px;">
                                <div style="min-width:0; flex:1;">
                                    <div style="font-weight:700; font-size:13px; color:var(--slate-800); white-space:nowrap; overflow:hidden; text-overflow:ellipsis;">${tjm.jobName?.label}</div>
                                    <div style="font-size:11.5px; color:var(--slate-500); margin-top:2px;">
                                        ${tjm.taxName?.label} &middot; ${tjm.businessType?.label ?: (bizLabelsByJobId?.get(tjm.jobName?.id) ?: 'Unmapped')}
                                    </div>
                                </div>
                                <div style="display:flex; align-items:center; gap:6px; flex-shrink:0;">
                                    <span class="mono" style="font-size:11.5px; font-weight:800; padding:3px 9px; border-radius:999px; white-space:nowrap; background:#eff6ff; color:#1d4ed8; border:1px solid #bfdbfe;">
                                        ${String.format('%.2f', effPct).replaceAll(/\.00$/, '')}%
                                    </span>
                                    <button type="button" class="btn-icon-edit" title="Edit ${tjm.jobName?.label} tax routing"
                                            data-type-id="${trParentTypeId ?: ''}"
                                            data-tax-id="${tjm.taxName?.id ?: ''}"
                                            data-biz-id="${tjm.businessType?.id ?: ''}"
                                            data-job-id="${tjm.jobName?.id ?: ''}"
                                            data-pct="${effPct}"
                                            onclick="openEditTaxRoutingModal(this)">
                                        <i class="bi bi-pencil-square"></i>
                                    </button>
                                    <button type="button" class="btn-icon-del" title="Remove ${tjm.jobName?.label} tax routing"
                                            onclick="openRemoveModal('${createLink(controller: 'configuration', action: 'deleteTaxMapping', id: tjm.id)}', 'Tax Routing', '${tjm.jobName?.label?.encodeAsJavaScript()}')">
                                        <i class="bi bi-trash3"></i>
                                    </button>
                                </div>
                            </div>
                        </g:each>
                    </div>
                </div>
            </section>
        </div>
    </main>
</div>

<footer class="site-footer">
    <span>&copy; ${new java.text.SimpleDateFormat('yyyy').format(new Date())} EOS. All rights reserved.</span>
</footer>

<!-- Job Details Routing Popup Dialog -->
<div class="cfg-modal-overlay" id="businessRoutingModal" role="dialog" aria-modal="true" aria-labelledby="routingModalTitle">
    <section class="info-card cfg-modal-dialog route-modal-dialog" id="routeModalDialog">
        <div class="approval-card-header">
            <h2 id="routingModalTitle"><i class="bi bi-signpost-split-fill"></i> Job Details Routing</h2>
            <button type="button" class="flash-close" style="color: #ffffff; font-size: 20px;" onclick="toggleCfgModal('businessRoutingModal', false)" aria-label="Close">&times;</button>
        </div>
        <form action="${createLink(controller: 'configuration', action: 'saveRouting')}" method="POST" class="form-body" id="routingConfigForm">
            <input type="hidden" name="section" id="routeSectionInput" value="${activeSection ?: 'job'}"/>
            <div class="route-form-layout" id="routeFormLayout">
                <!-- Left 2-Column Configuration Fields -->
                <div class="route-fields-grid">
                    <div class="form-group">
                        <label class="form-label" for="routeBizSelect">Business Name</label>
                        <input type="hidden" name="businessTypeId" id="routeBizIdHidden" value=""/>
                        <select id="routeBizSelect" class="form-control eos-enhance-select" disabled>
                            <option value="">Select Business Type</option>
                            <g:each in="${businessTypes}" var="bt">
                                <option value="${bt.id}" data-icon="${bt.icon ?: 'bi-briefcase-fill'}">${bt.label}</option>
                            </g:each>
                        </select>
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="routeJobSelect">Job Name</label>
                        <input type="hidden" name="jobId" id="routeJobIdHidden" value=""/>
                        <select id="routeJobSelect" class="form-control eos-enhance-select" disabled>
                            <option value="">Select Job Name</option>
                            <g:each in="${routingJobs}" var="rj">
                                <option value="${rj.id}">${rj.label}</option>
                            </g:each>
                        </select>
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="routeWorkSource">Work Source</label>
                        <select id="routeWorkSource" name="routingType" class="form-control eos-enhance-select">
                            <option value="INSOURCE">Insource</option>
                            <option value="OUTSOURCE">Outsource</option>
                        </select>
                    </div>

                    <div class="form-group route-gst-inline-group">
                        <label class="form-label route-gst-inline-lbl" id="routeGstInlineLbl" for="routeGstApplicable">
                            <span>Tax Applicable</span>
                            <input type="checkbox" id="routeGstApplicable" name="gstApplied" value="true" class="route-gst-checkbox" aria-label="Tax Applicable"/>
                        </label>
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="routePartySelect">Party Name</label>
                        <select id="routePartySelect" name="partnerName" class="form-control eos-enhance-select">
                            <option value="">Select Party</option>
                            <g:each in="${partyDetails}" var="pt">
                                <option value="${pt.partyName}">${pt.partyName}</option>
                            </g:each>
                        </select>
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="routePartyRate">Party Price</label>
                        <div class="route-amt-wrap">
                            <span class="route-amt-sym">&#8377;</span>
                            <input type="number" id="routePartyRate" name="partyRate" class="form-control route-num-input"
                                   step="0.01" min="0" value="0.00" placeholder="0.00" tabindex="-1" readonly/>
                        </div>
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="routeServiceRate">Service Rate</label>
                        <div class="route-amt-wrap">
                            <span class="route-amt-sym">&#8377;</span>
                            <input type="number" id="routeServiceRate" name="serviceRate" class="form-control route-num-input"
                                   step="0.01" min="0" value="0.00" placeholder="0.00" required/>
                        </div>
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="routeTotalAmount">Total Amount</label>
                        <div class="route-amt-wrap">
                            <span class="route-amt-sym">&#8377;</span>
                            <input type="text" id="routeTotalAmount" class="form-control route-num-input route-total-input" value="0.00" tabindex="-1" readonly/>
                        </div>
                    </div>
                </div>

                <!-- Right Column: Static Tax Details + Grand Total -->
                <div class="route-right-col">
                    <div class="route-tax-card" id="routeTaxCard">
                        <input type="hidden" id="routeSgstPct" name="sgstPercent" value="0.00"/>
                        <input type="hidden" id="routeIgstPct" name="igstPercent" value="0.00"/>
                        <input type="hidden" id="routeCgstPct" name="cgstPercent" value="0.00"/>
                        <h3 class="route-tax-title">
                            <span><i class="bi bi-percent" style="color: var(--blue-600); margin-right: 4px;"></i><span id="routeTaxTitleText">Tax Details</span></span>
                        </h3>
                        <div class="route-tax-head" id="routeTaxTableHead">
                            <span>Tax Name</span>
                            <span style="text-align: center;">Tax %</span>
                            <span style="text-align: right;">Tax Amount</span>
                        </div>
                        <div id="routeTaxRowsWrap" style="display: flex; flex-direction: column; gap: 2px; max-height: 118px; overflow-y: auto;"></div>
                        <div class="route-total-tax-bar" id="routeTotalTaxBar">
                            <span>Total Tax</span>
                            <div class="route-total-tax-val" id="routeTotalTax">&#8377;0.00</div>
                        </div>
                    </div>
                    <div class="route-grand-total-wrap">
                        <div class="route-grand-pill">
                            <span class="lbl">Grand Total</span>
                            <span class="route-grand-val" id="routeGrandTotal">&#8377;0.00</span>
                        </div>
                    </div>
                </div>
            </div>

            <div class="route-bottom-bar">
                <div class="form-footer-actions" style="margin-top: 0;">
                    <button type="button" class="btn-cancel" onclick="toggleCfgModal('businessRoutingModal', false)">Cancel</button>
                    <button type="submit" id="routeSubmitBtn" class="btn-save-cfg">
                        <i class="bi bi-check-circle-fill"></i> Save
                    </button>
                </div>
            </div>
        </form>
    </section>
</div>

<!-- Business Mapping Popup (New / Exist toggle + Business Type cards + Job Name cards) -->
<div class="cfg-modal-overlay" id="businessMappingModal" role="dialog" aria-modal="true" aria-labelledby="bmapModalTitle">
    <section class="info-card cfg-modal-dialog" style="max-width: 720px;">
        <div class="approval-card-header">
            <h2 id="bmapModalTitle"><i class="bi bi-diagram-3-fill"></i> Business Mapping</h2>
            <div class="bmap-header-right">
                <div class="cfg-toggle-group" id="bmapToggleGroup" role="tablist" aria-label="Mapping mode">
                    <span class="cfg-toggle-thumb" aria-hidden="true"></span>
                    <button type="button" class="cfg-toggle-pill active" id="bmapTabNew" onclick="setBmapMode('new')">
                        New <span class="cfg-toggle-count" id="bmapTabNewCount">${unmappedJobs?.size() ?: 0}</span>
                    </button>
                    <button type="button" class="cfg-toggle-pill" id="bmapTabExist" onclick="setBmapMode('exist')">
                        Exist <span class="cfg-toggle-count" id="bmapTabExistCount">${mappedJobs?.size() ?: 0}</span>
                    </button>
                </div>
                <button type="button" class="flash-close" style="color: #ffffff; font-size: 20px;" onclick="toggleCfgModal('businessMappingModal', false)" aria-label="Close">&times;</button>
            </div>
        </div>
        <form action="${createLink(controller: 'configuration', action: 'saveMappingModal')}" method="POST" class="form-body" id="bmapForm">
            <input type="hidden" id="bmapModeInput" name="mode" value="new"/>
            <input type="hidden" id="bmapBizIdInput" name="businessTypeId" value="${selectedBiz?.id ?: (businessTypes ? businessTypes[0]?.id : '')}"/>
            <input type="hidden" id="bmapJobIdsInput" name="jobIds" value=""/>

            <div class="bmap-section">
                <div class="bmap-section-head">
                    <span class="form-label">Business Type</span>
                    <div class="bm-search-wrap bmap-search-wrap">
                        <i class="bi bi-search"></i>
                        <input type="text" id="bmapBizSearchInput" class="bm-search-input" placeholder="Search business type..." autocomplete="off"/>
                        <button type="button" id="bmapBizSearchClear" class="bm-search-clear" aria-label="Clear business type search">&times;</button>
                    </div>
                </div>
                <div class="bmap-carousel-wrap">
                    <button type="button" class="bmap-nav-btn" id="bmapBizPrevBtn" aria-label="Previous business types" title="Scroll left"><i class="bi bi-chevron-left"></i></button>
                    <div class="bmap-cards-grid" id="bmapBizCards">
                        <g:if test="${businessTypes}">
                            <g:each in="${businessTypes}" var="bt" status="bIdx">
                                <button type="button" class="bmap-card ${(selectedBiz ? selectedBiz.id == bt.id : bIdx == 0) ? 'active' : ''}"
                                        data-biz-id="${bt.id}" data-label="${bt.label}" onclick="selectBmapBiz('${bt.id}')">
                                    <span class="bmap-card-icon"><i class="bi ${bt.icon ?: 'bi-briefcase-fill'}"></i></span>
                                    <span>${bt.label}</span>
                                </button>
                            </g:each>
                            <span class="bmap-hint" id="bmapBizEmpty" style="display: none;">No matching business type</span>
                        </g:if>
                        <g:else>
                            <span class="bmap-hint">No Business Types available</span>
                        </g:else>
                    </div>
                    <button type="button" class="bmap-nav-btn" id="bmapBizNextBtn" aria-label="Next business types" title="Scroll right"><i class="bi bi-chevron-right"></i></button>
                </div>
            </div>

            <div class="bmap-section" style="margin-bottom: 6px;">
                <div class="bmap-section-head">
                    <span class="form-label">Job Name</span>
                    <div class="bm-search-wrap bmap-search-wrap">
                        <i class="bi bi-search"></i>
                        <input type="text" id="bmapJobSearchInput" class="bm-search-input" placeholder="Search job name..." autocomplete="off"/>
                        <button type="button" id="bmapJobSearchClear" class="bm-search-clear" aria-label="Clear job search">&times;</button>
                    </div>
                </div>
                <div class="bmap-job-grid" id="bmapJobCards"></div>
            </div>

            <div class="form-footer-actions">
                <button type="button" class="btn-cancel" onclick="toggleCfgModal('businessMappingModal', false)">Cancel</button>
                <button type="submit" id="bmapSubmitBtn" class="btn-save-cfg">
                    <i class="bi bi-check-circle-fill"></i> Save
                </button>
            </div>
        </form>
    </section>
</div>

<!-- Business Master Popup: Single-Page Form -->
<div class="cfg-modal-overlay" id="businessMasterModal" role="dialog" aria-modal="true" aria-labelledby="bmModalTitle">
    <section class="info-card cfg-modal-dialog" style="max-width: 600px;">
        <div class="approval-card-header">
            <h2 id="bmModalTitle"><i class="bi bi-briefcase-fill"></i> Business Master</h2>
            <button type="button" class="flash-close" style="color: #ffffff; font-size: 20px;" onclick="toggleCfgModal('businessMasterModal', false)" aria-label="Close">&times;</button>
        </div>
        <form action="${createLink(controller: 'configuration', action: 'saveMaster')}" method="POST" class="form-body" id="bmBizForm">
            <input type="hidden" id="bmMasterTypeInput" name="masterType" value="${businessMasterTypes ? businessMasterTypes[0].typeKey : ''}"/>
            <div class="bm-master-section">
                <div class="bm-master-top">
                    <span class="form-label">Master Name Type <span class="req">*</span></span>
                    <div class="bm-search-wrap">
                        <i class="bi bi-search"></i>
                        <input type="text" id="bmTypeSearchInput" class="bm-search-input" placeholder="Search" autocomplete="off"/>
                        <button type="button" id="bmTypeSearchClear" class="bm-search-clear" aria-label="Clear search">&times;</button>
                    </div>
                </div>
                <div class="bm-cards-row" id="bmMasterTypeCards">
                    <g:each in="${businessMasterTypes}" var="mnt" status="mIdx">
                        <button type="button" class="bm-type-card ${mIdx == 0 ? 'active' : ''}"
                                data-master-type="${mnt.typeKey}"
                                data-label="${mnt.label}"
                                data-placeholder="${mnt.placeholder ?: ('Enter ' + mnt.label + ' name')}"
                                onclick="selectBmMasterType('${mnt.typeKey}')">
                            <span class="bm-type-icon"><i class="bi ${mnt.icon ?: 'bi-tag-fill'}"></i></span>
                            <strong>${mnt.label}</strong>
                        </button>
                    </g:each>
                    <span class="bm-cards-empty" id="bmMasterTypeEmpty">No matching type</span>
                </div>
            </div>
            <div class="form-group">
                <label class="form-label" for="bmDescriptionInput">Description <span class="req">*</span></label>
                <input type="text" id="bmDescriptionInput" name="masterName" class="form-control"
                       placeholder="${businessMasterTypes ? (businessMasterTypes[0].placeholder ?: ('Enter ' + businessMasterTypes[0].label + ' name')) : 'Enter description'}"
                       required maxlength="160"/>
            </div>
            <div class="form-footer-actions">
                <button type="button" class="btn-cancel" onclick="toggleCfgModal('businessMasterModal', false)">Cancel</button>
                <button type="submit" class="btn-save-cfg">
                    <i class="bi bi-check-circle-fill"></i> Save
                </button>
            </div>
        </form>
    </section>
</div>

<!-- Tax Master Popup (matches Business Master aesthetics) -->
<div class="cfg-modal-overlay" id="taxMasterModal" role="dialog" aria-modal="true" aria-labelledby="tmModalTitle">
    <section class="info-card cfg-modal-dialog" style="max-width: 600px;">
        <div class="approval-card-header">
            <h2 id="tmModalTitle"><i class="bi bi-percent"></i> Tax Master</h2>
            <button type="button" class="flash-close" style="color: #ffffff; font-size: 20px;" onclick="toggleCfgModal('taxMasterModal', false)" aria-label="Close">&times;</button>
        </div>
        <form action="${createLink(controller: 'configuration', action: 'saveTaxMaster')}" method="POST" class="form-body" id="tmTaxForm">
            <input type="hidden" id="tmEditId" name="id" value=""/>
            <input type="hidden" id="tmMasterTypeInput" name="masterType" value="${taxMasterTypes ? taxMasterTypes[0].typeKey : ''}"/>
            <input type="hidden" id="tmTaxCategoryInput" name="taxCategory" value="GST"/>
            <input type="hidden" id="tmTaxNameHidden" name="taxName" value=""/>
            <input type="hidden" id="tmDescHidden" name="description" value=""/>
            <div class="bm-master-section">
                <div class="bm-master-top">
                    <span class="form-label">Master Name Type <span class="req">*</span></span>
                    <div class="bm-search-wrap">
                        <i class="bi bi-search"></i>
                        <input type="text" id="tmTypeSearchInput" class="bm-search-input" placeholder="Search" autocomplete="off"/>
                        <button type="button" id="tmTypeSearchClear" class="bm-search-clear" aria-label="Clear search">&times;</button>
                    </div>
                </div>
                <div class="bm-cards-row" id="tmMasterTypeCards">
                    <g:each in="${taxMasterTypes}" var="mnt" status="mIdx">
                        <button type="button" class="bm-type-card ${mIdx == 0 ? 'active' : ''}"
                                data-master-type="${mnt.typeKey}"
                                data-label="${mnt.label}"
                                data-placeholder="${mnt.placeholder ?: ('Enter ' + mnt.label + ' name')}"
                                onclick="selectTmMasterType('${mnt.typeKey}')">
                            <span class="bm-type-icon"><i class="bi ${mnt.icon ?: 'bi-tag-fill'}"></i></span>
                            <strong>${mnt.label}</strong>
                        </button>
                    </g:each>
                    <span class="bm-cards-empty" id="tmMasterTypeEmpty">No matching type</span>
                </div>
            </div>
            <div class="form-group" style="margin-bottom: 10px;">
                <label class="form-label" for="tmDescriptionInput">Description <span class="req">*</span></label>
                <input type="text" id="tmDescriptionInput" class="form-control"
                       placeholder="${taxMasterTypes ? (taxMasterTypes[0].placeholder ?: ('Enter ' + taxMasterTypes[0].label + ' name')) : 'Enter description'}"
                       required maxlength="160"/>
            </div>
            <div class="form-group" style="margin-bottom: 6px;">
                <label class="form-label" for="tmHintInput">Hint</label>
                <input type="text" id="tmHintInput" name="hint" class="form-control tm-hint-input" placeholder="e.g. State &amp; Central GST" maxlength="160"/>
            </div>
            <div class="form-footer-actions">
                <button type="button" class="btn-cancel" onclick="toggleCfgModal('taxMasterModal', false)">Cancel</button>
                <button type="submit" class="btn-save-cfg">
                    <i class="bi bi-check-circle-fill"></i> Save
                </button>
            </div>
        </form>
    </section>
</div>

<!-- Tax Mapping Popup (matches Business Mapping aesthetics) -->
<div class="cfg-modal-overlay" id="taxMappingModal" role="dialog" aria-modal="true" aria-labelledby="tmapModalTitle">
    <section class="info-card cfg-modal-dialog" style="max-width: 720px;">
        <div class="approval-card-header">
            <h2 id="tmapModalTitle"><i class="bi bi-diagram-3-fill"></i> Tax Mapping</h2>
            <div class="bmap-header-right">
                <div class="cfg-toggle-group" id="tmapToggleGroup" role="tablist" aria-label="Tax mapping mode">
                    <span class="cfg-toggle-thumb" aria-hidden="true"></span>
                    <button type="button" class="cfg-toggle-pill active" id="tmapTabNew" onclick="setTmapMode('new')">
                        New <span class="cfg-toggle-count" id="tmapTabNewCount">0</span>
                    </button>
                    <button type="button" class="cfg-toggle-pill" id="tmapTabExist" onclick="setTmapMode('exist')">
                        Exist <span class="cfg-toggle-count" id="tmapTabExistCount">0</span>
                    </button>
                </div>
                <button type="button" class="flash-close" style="color: #ffffff; font-size: 20px;" onclick="toggleCfgModal('taxMappingModal', false)" aria-label="Close">&times;</button>
            </div>
        </div>
        <form action="${createLink(controller: 'configuration', action: 'saveTaxMappingModal')}" method="POST" class="form-body" id="tmapForm">
            <input type="hidden" id="tmapModeInput" name="mode" value="new"/>
            <input type="hidden" id="tmapTypeIdInput" name="taxTypeId" value="${taxTypeMasters ? taxTypeMasters[0]?.id : ''}"/>
            <input type="hidden" id="tmapNameIdsInput" name="taxNameIds" value=""/>

            <div class="bmap-section">
                <div class="bmap-section-head">
                    <span class="form-label">Tax Type</span>
                    <div class="bm-search-wrap bmap-search-wrap">
                        <i class="bi bi-search"></i>
                        <input type="text" id="tmapTypeSearchInput" class="bm-search-input" placeholder="Search tax type..." autocomplete="off"/>
                        <button type="button" id="tmapTypeSearchClear" class="bm-search-clear" aria-label="Clear tax type search">&times;</button>
                    </div>
                </div>
                <div class="bmap-carousel-wrap">
                    <button type="button" class="bmap-nav-btn" id="tmapTypePrevBtn" aria-label="Previous tax types" title="Scroll left"><i class="bi bi-chevron-left"></i></button>
                    <div class="bmap-cards-grid" id="tmapTypeCards">
                        <g:if test="${taxTypeMasters}">
                            <g:each in="${taxTypeMasters}" var="tt" status="ttIdx">
                                <button type="button" class="bmap-card ${ttIdx == 0 ? 'active' : ''}"
                                        data-tax-type-id="${tt.id}" data-label="${tt.label}" onclick="selectTmapType('${tt.id}')">
                                    <span class="bmap-card-icon"><i class="bi ${tt.taxCategory == 'NORMAL_TAX' ? 'bi-bank2' : 'bi-percent'}"></i></span>
                                    <span>${tt.label}</span>
                                </button>
                            </g:each>
                            <span class="bmap-hint" id="tmapTypeEmpty" style="display: none;">No matching tax type</span>
                        </g:if>
                        <g:else>
                            <span class="bmap-hint">No Tax Types Available</span>
                        </g:else>
                    </div>
                    <button type="button" class="bmap-nav-btn" id="tmapTypeNextBtn" aria-label="Next tax types" title="Scroll right"><i class="bi bi-chevron-right"></i></button>
                </div>
            </div>

            <div class="bmap-section" style="margin-bottom: 6px;">
                <div class="bmap-section-head">
                    <span class="form-label">Tax Name</span>
                    <div class="bm-search-wrap bmap-search-wrap">
                        <i class="bi bi-search"></i>
                        <input type="text" id="tmapNameSearchInput" class="bm-search-input" placeholder="Search tax name..." autocomplete="off"/>
                        <button type="button" id="tmapNameSearchClear" class="bm-search-clear" aria-label="Clear tax name search">&times;</button>
                    </div>
                </div>
                <div class="bmap-job-grid" id="tmapNameCards"></div>
            </div>

            <div class="form-footer-actions">
                <button type="button" class="btn-cancel" onclick="toggleCfgModal('taxMappingModal', false)">Cancel</button>
                <button type="submit" id="tmapSubmitBtn" class="btn-save-cfg">
                    <i class="bi bi-check-circle-fill"></i> Save
                </button>
            </div>
        </form>
    </section>
</div>

<!-- Tax Routing Popup (Tax Type & Tax Name fetched read-only, Business Type below Tax Percentage) -->
<div class="cfg-modal-overlay" id="taxRoutingModal" role="dialog" aria-modal="true" aria-labelledby="trModalTitle">
    <section class="info-card cfg-modal-dialog" style="max-width: 740px;">
        <div class="approval-card-header">
            <h2 id="trModalTitle"><i class="bi bi-signpost-split-fill"></i> Routing</h2>
            <button type="button" class="flash-close" style="color: #ffffff; font-size: 20px;" onclick="toggleCfgModal('taxRoutingModal', false)" aria-label="Close">&times;</button>
        </div>
        <form action="${createLink(controller: 'configuration', action: 'saveTaxRouting')}" method="POST" class="form-body" id="taxRoutingForm">
            <input type="hidden" id="trTaxTypeIdHidden" name="taxTypeId" value=""/>
            <input type="hidden" id="trTaxNameIdHidden" name="taxMasterId" value=""/>
            <input type="hidden" id="trBizIdInput" name="businessTypeId" value="${selectedBiz?.id ?: (businessTypes ? businessTypes[0]?.id : '')}"/>
            <input type="hidden" id="trJobIdsInput" name="jobIds" value=""/>
            <input type="hidden" id="trRoutePairsInput" name="routePairs" value=""/>

            <div class="tr-fields-2col">
                <div class="form-group">
                    <label class="form-label" for="trTaxTypeDisplay">Tax Type</label>
                    <input type="text" id="trTaxTypeDisplay" class="form-control tr-ro-input" tabindex="-1" readonly/>
                </div>
                <div class="form-group">
                    <label class="form-label" for="trTaxNameDisplay">Tax Name</label>
                    <input type="text" id="trTaxNameDisplay" class="form-control tr-ro-input" tabindex="-1" readonly/>
                </div>
            </div>

            <div class="form-group tr-pct-row">
                <label class="form-label" for="trTaxPctInput">Tax Percentage <span class="req">*</span></label>
                <input type="number" id="trTaxPctInput" name="taxPercent" class="form-control" step="0.01" min="0" max="100" value="0" placeholder="Enter percentage" required/>
            </div>

            <div class="bmap-section">
                <div class="bmap-section-head">
                    <span class="form-label">Business Type <span class="req">*</span></span>
                    <div class="bm-search-wrap bmap-search-wrap">
                        <i class="bi bi-search"></i>
                        <input type="text" id="trBizSearchInput" class="bm-search-input" placeholder="Search business type..." autocomplete="off"/>
                        <button type="button" id="trBizSearchClear" class="bm-search-clear" aria-label="Clear search">&times;</button>
                    </div>
                </div>
                <div class="bmap-carousel-wrap">
                    <button type="button" class="bmap-nav-btn" id="trBizPrevBtn" aria-label="Previous business types" title="Scroll left"><i class="bi bi-chevron-left"></i></button>
                    <div class="bmap-cards-grid" id="trBizCards">
                        <g:if test="${businessTypes}">
                            <g:each in="${businessTypes}" var="bt" status="bIdx">
                                <button type="button" class="bmap-card ${(selectedBiz ? selectedBiz.id == bt.id : bIdx == 0) ? 'active' : ''}"
                                        data-biz-id="${bt.id}" data-label="${bt.label}" onclick="selectTrBiz('${bt.id}')">
                                    <span class="bmap-card-icon"><i class="bi ${bt.icon ?: 'bi-briefcase-fill'}"></i></span>
                                    <span>${bt.label}</span>
                                    <span class="tr-biz-cnt" style="display:none;"></span>
                                </button>
                            </g:each>
                            <span class="bmap-hint" id="trBizEmpty" style="display: none;">No matching business type</span>
                        </g:if>
                        <g:else>
                            <span class="bmap-hint">No Business Types</span>
                        </g:else>
                    </div>
                    <button type="button" class="bmap-nav-btn" id="trBizNextBtn" aria-label="Next business types" title="Scroll right"><i class="bi bi-chevron-right"></i></button>
                </div>
            </div>

            <div class="bmap-section" style="margin-bottom: 6px;">
                <div class="bmap-section-head">
                    <span class="form-label">Job Name <span class="req">*</span></span>
                    <span id="trJobSelCount" style="font-size:11.5px; color:var(--slate-500); font-weight:600;"></span>
                </div>
                <div class="tr-job-wrap">
                    <div class="bmap-job-grid" id="trJobCards"></div>
                </div>
            </div>

            <div class="form-footer-actions">
                <button type="button" class="btn-cancel" onclick="toggleCfgModal('taxRoutingModal', false)">Cancel</button>
                <button type="submit" id="trSubmitBtn" class="btn-save-cfg">
                    <i class="bi bi-check-circle-fill"></i> Save
                </button>
            </div>
        </form>
    </section>
</div>

<!-- Modal 1: Add / Edit Business Type -->
<div class="cfg-modal-overlay" id="addBizModal" role="dialog" aria-modal="true" aria-labelledby="addBizTitle">
    <section class="info-card cfg-modal-dialog" style="max-width: 600px;">
        <div class="approval-card-header">
            <h2 id="addBizTitle"><i class="bi bi-pencil-square"></i> Edit Business Type</h2>
            <button type="button" class="flash-close" style="color: #ffffff; font-size: 20px;" onclick="toggleCfgModal('addBizModal', false)" aria-label="Close">&times;</button>
        </div>
        <form action="${createLink(controller: 'configuration', action: 'save')}" method="POST" class="form-body" id="addBizForm">
            <input type="hidden" id="bizEditId" name="id" value=""/>
            <input type="hidden" id="editBmMasterTypeInput" name="masterType" value="${businessMasterTypes ? businessMasterTypes[0].typeKey : ''}"/>
            <div class="bm-master-section">
                <div class="bm-master-top">
                    <span class="form-label">Master Name Type <span class="req">*</span></span>
                    <div class="bm-search-wrap">
                        <i class="bi bi-search"></i>
                        <input type="text" id="editBmTypeSearchInput" class="bm-search-input" placeholder="Search" autocomplete="off"/>
                        <button type="button" id="editBmTypeSearchClear" class="bm-search-clear" aria-label="Clear search">&times;</button>
                    </div>
                </div>
                <div class="bm-cards-row" id="editBmMasterTypeCards">
                    <g:each in="${businessMasterTypes}" var="mnt" status="mIdx">
                        <button type="button" class="bm-type-card ${mIdx == 0 ? 'active' : ''}"
                                data-master-type="${mnt.typeKey}"
                                data-label="${mnt.label}"
                                data-placeholder="${mnt.placeholder ?: ('Enter ' + mnt.label + ' name')}"
                                onclick="selectEditBmMasterType('${mnt.typeKey}')">
                            <span class="bm-type-icon"><i class="bi ${mnt.icon ?: 'bi-tag-fill'}"></i></span>
                            <strong>${mnt.label}</strong>
                        </button>
                    </g:each>
                    <span class="bm-cards-empty" id="editBmMasterTypeEmpty">No matching type</span>
                </div>
            </div>
            <div class="form-group">
                <label class="form-label" for="bizLabel">Description <span class="req">*</span></label>
                <input type="text" id="bizLabel" name="label" class="form-control"
                       placeholder="${businessMasterTypes ? (businessMasterTypes[0].placeholder ?: ('Enter ' + businessMasterTypes[0].label + ' name')) : 'Enter description'}"
                       required maxlength="160"/>
            </div>
            <div class="form-footer-actions">
                <button type="button" class="btn-cancel" onclick="toggleCfgModal('addBizModal', false)">Cancel</button>
                <button type="submit" id="bizSubmitBtn" class="btn-save-cfg">
                    <i class="bi bi-check-circle-fill"></i> Save
                </button>
            </div>
        </form>
    </section>
</div>

<!-- Remove Confirmation Modal -->
<div class="confirm-backdrop" id="removeConfigModal" role="dialog" aria-modal="true" aria-labelledby="removeModalTitle">
    <div class="confirm-modal">
        <h3 id="removeModalTitle"><i class="bi bi-exclamation-triangle-fill" style="color: #dc2626;"></i> Confirm Removal</h3>
        <p id="removeModalMessage">Are you sure you want to remove this item?</p>
        <div class="confirm-actions">
            <button type="button" class="btn-cancel" onclick="closeRemoveModal()">Cancel</button>
            <form id="removeConfigForm" method="POST" style="margin: 0;">
                <button type="submit" class="btn-remove-confirm">
                    <i class="bi bi-trash3"></i> Yes, Remove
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
    function closeAllCfgModalsInstant() {
        var modalIds = ['businessMasterModal', 'taxMasterModal', 'businessMappingModal', 'taxMappingModal', 'taxRoutingModal', 'businessRoutingModal', 'addBizModal', 'partyMasterModal', 'partyMappingModal', 'partyRouterModal'];
        for (var i = 0; i < modalIds.length; i++) {
            var id = modalIds[i];
            if (cfgModalTimers[id]) {
                clearTimeout(cfgModalTimers[id]);
                cfgModalTimers[id] = null;
            }
            var m = document.getElementById(id);
            if (m) {
                m.classList.remove('open');
                m.style.display = '';
            }
        }
        var rm = document.getElementById('removeConfigModal');
        if (rm) rm.classList.remove('show');
        if (typeof closeAllEosSelects === 'function') closeAllEosSelects();
        document.documentElement.style.overflow = '';
        document.body.style.overflow = '';
    }

    function goBackPage() {
        closeAllCfgModalsInstant();
        if (window.history.length > 1) {
            window.history.back();
        } else {
            window.location.href = "${createLink(controller: 'home', action: 'dashboard')}";
        }
    }

    var cfgModalTimers = {};
    function toggleCfgModal(modalId, open, focusId) {
        var modal = document.getElementById(modalId);
        if (!modal) return;
        var willOpen = (typeof open === 'boolean') ? open : !modal.classList.contains('open');
        closeAllEosSelects();
        if (cfgModalTimers[modalId]) {
            clearTimeout(cfgModalTimers[modalId]);
            cfgModalTimers[modalId] = null;
        }
        if (willOpen) {
            modal.style.display = 'flex';
            modal.offsetHeight;
            modal.classList.add('open');
            document.documentElement.style.overflow = 'hidden';
            document.body.style.overflow = 'hidden';
            if (focusId) {
                var inp = document.getElementById(focusId);
                if (inp) inp.focus();
            }
        } else {
            modal.classList.remove('open');
            document.documentElement.style.overflow = '';
            document.body.style.overflow = '';
            cfgModalTimers[modalId] = setTimeout(function() {
                if (!modal.classList.contains('open')) modal.style.display = '';
            }, 260);
        }
    }

    ['businessMasterModal', 'taxMasterModal', 'businessMappingModal', 'taxMappingModal', 'taxRoutingModal', 'businessRoutingModal', 'addBizModal', 'partyMasterModal', 'partyMappingModal', 'partyRouterModal'].forEach(function(id) {
        var el = document.getElementById(id);
        if (el) {
            el.addEventListener('click', function(e) {
                if (e.target === el) toggleCfgModal(id, false);
            });
        }
    });

    function openRemoveModal(actionUrl, kindLabel, itemLabel) {
        var modal = document.getElementById('removeConfigModal');
        var form = document.getElementById('removeConfigForm');
        var title = document.getElementById('removeModalTitle');
        var msg = document.getElementById('removeModalMessage');
        var isUnmap = (actionUrl || '').indexOf('unmapJob') !== -1;
        if (form) form.action = actionUrl;
        if (title) {
            title.innerHTML = isUnmap
                ? '<i class="bi bi-exclamation-triangle-fill" style="color: #dc2626;"></i> Unmap Job Name?'
                : '<i class="bi bi-exclamation-triangle-fill" style="color: #dc2626;"></i> Remove ' + kindLabel + '?';
        }
        if (msg) {
            msg.textContent = isUnmap
                ? 'Unmap "' + (itemLabel || 'this job') + '" from this Business Type? It will move back to Mapping (New).'
                : 'Remove "' + (itemLabel || kindLabel) + '" from Master Configuration?';
        }
        if (modal) modal.classList.add('show');
    }

    function closeRemoveModal() {
        var modal = document.getElementById('removeConfigModal');
        if (modal) modal.classList.remove('show');
    }

    var removeModalEl = document.getElementById('removeConfigModal');
    if (removeModalEl) {
        removeModalEl.addEventListener('click', function(e) {
            if (e.target === removeModalEl) closeRemoveModal();
        });
    }

    var eosSelectInstances = [];
    function closeAllEosSelects(exceptWrap) {
        var closed = false;
        for (var i = 0; i < eosSelectInstances.length; i++) {
            var inst = eosSelectInstances[i];
            if (inst !== exceptWrap && inst.classList.contains('open')) {
                inst.classList.remove('open');
                closed = true;
            }
        }
        return closed;
    }

    function initEosSelect(selectEl) {
        if (!selectEl || selectEl.dataset.eosEnhanced) return;
        selectEl.dataset.eosEnhanced = 'true';

        var wrap = document.createElement('div');
        wrap.className = 'eos-select' + (selectEl.classList.contains('route-drop-up') ? ' route-drop-up' : '');
        selectEl.parentNode.insertBefore(wrap, selectEl);
        wrap.appendChild(selectEl);
        selectEl.classList.add('eos-native-select');

        var trigger = document.createElement('button');
        trigger.type = 'button';
        trigger.className = 'eos-select-trigger';
        var labelSpan = document.createElement('span');
        labelSpan.className = 'eos-select-label';
        var triggerIconWrap = document.createElement('span');
        triggerIconWrap.className = 'eos-opt-icon';
        triggerIconWrap.style.display = 'none';
        var triggerIcon = document.createElement('i');
        triggerIconWrap.appendChild(triggerIcon);
        var textSpan = document.createElement('span');
        textSpan.className = 'eos-select-text';
        labelSpan.appendChild(triggerIconWrap);
        labelSpan.appendChild(textSpan);
        var caret = document.createElement('i');
        caret.className = 'bi bi-chevron-down eos-select-caret';
        trigger.appendChild(labelSpan);
        trigger.appendChild(caret);

        var menu = document.createElement('div');
        menu.className = 'eos-select-menu';
        var searchPlaceholder = selectEl.getAttribute('data-eos-search') || '';
        var searchInput = null;
        var emptyNotice = null;
        var optButtons = [];

        function filterMenuOptions() {
            if (!searchInput) return;
            var q = searchInput.value.trim().toLowerCase();
            var visible = 0;
            for (var i = 0; i < optButtons.length; i++) {
                var optBtn = optButtons[i];
                var txt = (optBtn.getAttribute('data-search-text') || '').toLowerCase();
                var isPlaceholder = optBtn.getAttribute('data-is-placeholder') === 'true';
                var show = !q || (!isPlaceholder && txt.indexOf(q) !== -1);
                optBtn.style.display = show ? 'flex' : 'none';
                if (show && (!isPlaceholder || !q)) visible++;
            }
            if (emptyNotice) {
                emptyNotice.style.display = (q && visible === 0) ? 'block' : 'none';
            }
        }

        function renderOptions() {
            menu.innerHTML = '';
            optButtons = [];
            var isDisabled = !!selectEl.disabled;
            wrap.classList.toggle('is-disabled', isDisabled);
            trigger.disabled = isDisabled;
            if (isDisabled) wrap.classList.remove('open');

            if (searchPlaceholder) {
                var sWrap = document.createElement('div');
                sWrap.className = 'eos-select-search-wrap';
                var sIcon = document.createElement('i');
                sIcon.className = 'bi bi-search';
                searchInput = document.createElement('input');
                searchInput.type = 'text';
                searchInput.className = 'eos-select-search';
                searchInput.placeholder = searchPlaceholder;
                searchInput.autocomplete = 'off';
                searchInput.addEventListener('click', function(e) { e.stopPropagation(); });
                searchInput.addEventListener('input', filterMenuOptions);
                sWrap.appendChild(sIcon);
                sWrap.appendChild(searchInput);
                menu.appendChild(sWrap);
            } else {
                searchInput = null;
            }

            var selectedOpt = selectEl.options[selectEl.selectedIndex];
            for (var i = 0; i < selectEl.options.length; i++) {
                (function(opt) {
                    var btn = document.createElement('button');
                    btn.type = 'button';
                    btn.className = 'eos-select-option' + (opt.selected ? ' is-selected' : '');
                    btn.setAttribute('data-search-text', opt.textContent || '');
                    btn.setAttribute('data-is-placeholder', opt.value === '' ? 'true' : 'false');
                    var mainSpan = document.createElement('span');
                    mainSpan.className = 'eos-opt-main';
                    var iconCls = opt.getAttribute('data-icon');
                    if (iconCls) {
                        var iconBox = document.createElement('span');
                        iconBox.className = 'eos-opt-icon';
                        var ic = document.createElement('i');
                        ic.className = 'bi ' + iconCls;
                        iconBox.appendChild(ic);
                        mainSpan.appendChild(iconBox);
                    }
                    var txt = document.createElement('span');
                    txt.textContent = opt.textContent;
                    mainSpan.appendChild(txt);
                    var chk = document.createElement('i');
                    chk.className = 'bi bi-check2 eos-select-check';
                    btn.appendChild(mainSpan);
                    btn.appendChild(chk);
                    btn.addEventListener('click', function(e) {
                        e.stopPropagation();
                        if (selectEl.disabled) return;
                        selectEl.value = opt.value;
                        selectEl.dispatchEvent(new Event('change', { bubbles: true }));
                        closeAllEosSelects();
                    });
                    optButtons.push(btn);
                    menu.appendChild(btn);
                })(selectEl.options[i]);
            }

            if (searchPlaceholder) {
                emptyNotice = document.createElement('div');
                emptyNotice.className = 'eos-select-empty';
                emptyNotice.textContent = 'No matches found';
                menu.appendChild(emptyNotice);
            } else {
                emptyNotice = null;
            }

            if (selectedOpt) {
                var selIcon = selectedOpt.getAttribute('data-icon');
                if (selIcon) {
                    triggerIcon.className = 'bi ' + selIcon;
                    triggerIconWrap.style.display = 'inline-flex';
                } else {
                    triggerIconWrap.style.display = 'none';
                }
                textSpan.textContent = selectedOpt.textContent;
            }
        }

        trigger.addEventListener('click', function(e) {
            e.stopPropagation();
            if (selectEl.disabled) return;
            var willOpen = !wrap.classList.contains('open');
            closeAllEosSelects(wrap);
            wrap.classList.toggle('open', willOpen);
            if (willOpen && searchInput) {
                searchInput.value = '';
                filterMenuOptions();
                setTimeout(function() { if (searchInput) searchInput.focus(); }, 15);
            }
        });
        selectEl.addEventListener('change', renderOptions);
        selectEl._refreshEosSelect = renderOptions;

        wrap.appendChild(trigger);
        wrap.appendChild(menu);
        eosSelectInstances.push(wrap);
        renderOptions();
    }

    function refreshEosSelect(selectEl) {
        if (selectEl && typeof selectEl._refreshEosSelect === 'function') {
            selectEl._refreshEosSelect();
        }
    }

    var enhanceTargets = document.querySelectorAll('.eos-enhance-select');
    for (var s = 0; s < enhanceTargets.length; s++) {
        initEosSelect(enhanceTargets[s]);
    }

    function setEosSelectValue(selectId, value) {
        var el = document.getElementById(selectId);
        if (!el) return;
        if (value !== undefined && value !== null && value !== '') {
            el.value = value;
        } else if (el.options.length > 0) {
            el.selectedIndex = 0;
        }
        el.dispatchEvent(new Event('change', { bubbles: true }));
    }

    function applyMasterTypeCardSelection(cardsId, hiddenId, inputId, typeKey) {
        var inpType = document.getElementById(hiddenId);
        if (inpType) inpType.value = typeKey || '';
        var cards = document.querySelectorAll('#' + cardsId + ' .bm-type-card');
        var chosenCard = null;
        for (var i = 0; i < cards.length; i++) {
            var isActive = cards[i].getAttribute('data-master-type') === typeKey;
            cards[i].classList.toggle('active', isActive);
            if (isActive) chosenCard = cards[i];
        }
        var descInp = document.getElementById(inputId);
        if (descInp) {
            if (chosenCard) {
                var ph = chosenCard.getAttribute('data-placeholder') || ('Enter ' + (chosenCard.getAttribute('data-label') || 'description') + ' name');
                descInp.placeholder = ph;
            }
            descInp.focus();
        }
        return chosenCard;
    }

    function selectEditBmMasterType(typeKey) {
        applyMasterTypeCardSelection('editBmMasterTypeCards', 'editBmMasterTypeInput', 'bizLabel', typeKey);
    }

    function filterEditBmMasterTypes() {
        var searchEl = document.getElementById('editBmTypeSearchInput');
        var clearEl = document.getElementById('editBmTypeSearchClear');
        var emptyEl = document.getElementById('editBmMasterTypeEmpty');
        var cards = document.querySelectorAll('#editBmMasterTypeCards .bm-type-card');
        var q = searchEl ? searchEl.value.trim().toLowerCase() : '';
        if (clearEl) clearEl.classList.toggle('show', q.length > 0);
        var visible = 0;
        for (var i = 0; i < cards.length; i++) {
            var lbl = (cards[i].getAttribute('data-label') || '').toLowerCase();
            var match = !q || lbl.indexOf(q) === 0;
            cards[i].style.display = match ? '' : 'none';
            if (match) visible++;
        }
        if (emptyEl) emptyEl.style.display = visible === 0 ? 'inline-block' : 'none';
    }

    var editBmSearchEl = document.getElementById('editBmTypeSearchInput');
    var editBmClearEl = document.getElementById('editBmTypeSearchClear');
    if (editBmSearchEl) editBmSearchEl.addEventListener('input', filterEditBmMasterTypes);
    if (editBmClearEl) {
        editBmClearEl.addEventListener('click', function() {
            if (editBmSearchEl) editBmSearchEl.value = '';
            filterEditBmMasterTypes();
            if (editBmSearchEl) editBmSearchEl.focus();
        });
    }

    var addBizFormEl = document.getElementById('addBizForm');
    if (addBizFormEl) {
        addBizFormEl.addEventListener('submit', function(e) {
            var descInp = document.getElementById('bizLabel');
            var descVal = (descInp ? descInp.value : '').trim();
            if (!descVal) {
                e.preventDefault();
                return;
            }
        });
    }

    function openEditBizModal(btnEl) {
        if (!btnEl) return;
        if (editBmSearchEl) editBmSearchEl.value = '';
        filterEditBmMasterTypes();
        var idInp = document.getElementById('bizEditId');
        var descInp = document.getElementById('bizLabel');
        if (idInp) idInp.value = btnEl.dataset.id || '';
        if (descInp) descInp.value = btnEl.dataset.label || '';
        var firstEditCard = document.querySelector('#editBmMasterTypeCards .bm-type-card');
        selectEditBmMasterType(firstEditCard ? firstEditCard.getAttribute('data-master-type') : '');
        document.getElementById('addBizTitle').innerHTML = '<i class="bi bi-pencil-square"></i> Edit Business Type';
        var btn = document.getElementById('bizSubmitBtn');
        btn.innerHTML = '<i class="bi bi-check-circle-fill"></i> Save';
        btn.dataset.origHtml = btn.innerHTML;
        toggleCfgModal('addBizModal', true, 'bizLabel');
    }

    function openEditJobModal(btnEl) {
        if (!btnEl) return;
        var bizId = btnEl.dataset.bizId || selectedRoutingBizId || '';
        openBusinessMappingModal(bizId, 'exist');
    }

    function matchesSearchQuery(rawText, q) {
        if (!q) return true;
        var text = (rawText || '').toLowerCase().trim();
        if (!text) return false;
        if (text.indexOf(q) === 0) return true;
        var words = text.split(/[\s,.\-_/()]+/);
        for (var w = 0; w < words.length; w++) {
            if (words[w].indexOf(q) === 0) return true;
        }
        return false;
    }

    function wirePanelSearch(inputId, listId) {
        var inp = document.getElementById(inputId);
        var list = document.getElementById(listId);
        if (!inp || !list) return;
        inp.addEventListener('input', function() {
            var q = inp.value.trim().toLowerCase();
            var rows = list.querySelectorAll('.master-row');
            for (var i = 0; i < rows.length; i++) {
                var txt = rows[i].getAttribute('data-search') || rows[i].textContent.toLowerCase();
                rows[i].style.display = matchesSearchQuery(txt, q) ? '' : 'none';
            }
        });
    }
    wirePanelSearch('bizListSearch', 'bizMasterList');
    wirePanelSearch('jobListSearch', 'jobMasterList');
    wirePanelSearch('jobRouteSearch', 'jobRouteList');
    wirePanelSearch('partyListSearch', 'partyMasterList');
    wirePanelSearch('taxListSearch', 'taxMasterList');

    function applyTaxChildFilters() {
        var tKey = selectedTaxMasterId;
        var mapQ = ((document.getElementById('taxMapSearch') || {}).value || '').trim().toLowerCase();
        var mapRows = document.querySelectorAll('#taxMapList .tax-map-row');
        var mapCount = 0;
        for (var j = 0; j < mapRows.length; j++) {
            var match = tKey && (mapRows[j].getAttribute('data-tax-id') || '') === tKey;
            if (match && mapQ) {
                var mTxt = mapRows[j].getAttribute('data-search') || mapRows[j].textContent.toLowerCase();
                match = matchesSearchQuery(mTxt, mapQ);
            }
            mapRows[j].style.display = match ? 'flex' : 'none';
            if (match) mapCount++;
        }
        var mapEmpty = document.getElementById('taxMapEmpty');
        if (mapEmpty) {
            mapEmpty.style.display = mapCount === 0 ? '' : 'none';
            if (!tKey) {
                mapEmpty.textContent = 'Select a tax to view mappings.';
            } else {
                mapEmpty.textContent = mapQ
                    ? ('No matching mappings for "' + mapQ + '".')
                    : ('No jobs mapped to ' + selectedTaxMasterName + '.');
            }
        }
        var mapCntEl = document.getElementById('taxMapCount');
        if (mapCntEl) mapCntEl.textContent = mapCount;

        var routeQ = ((document.getElementById('taxRouteSearch') || {}).value || '').trim().toLowerCase();
        var routeRows = document.querySelectorAll('#taxRouteList .tax-route-row');
        var routeCount = 0;
        for (var k = 0; k < routeRows.length; k++) {
            var rMatch = tKey && (routeRows[k].getAttribute('data-tax-id') || '') === tKey;
            if (rMatch && routeQ) {
                var rTxt = routeRows[k].getAttribute('data-search') || routeRows[k].textContent.toLowerCase();
                rMatch = matchesSearchQuery(rTxt, routeQ);
            }
            routeRows[k].style.display = rMatch ? 'flex' : 'none';
            if (rMatch) routeCount++;
        }
        var routeEmpty = document.getElementById('taxRouteEmpty');
        if (routeEmpty) {
            routeEmpty.style.display = routeCount === 0 ? '' : 'none';
            if (!tKey) {
                routeEmpty.textContent = 'Select a tax to view routing.';
            } else {
                routeEmpty.textContent = routeQ
                    ? ('No matching routing entries for "' + routeQ + '".')
                    : ('No routing entries for ' + selectedTaxMasterName + '.');
            }
        }
        var routeCntEl = document.getElementById('taxRouteCount');
        if (routeCntEl) routeCntEl.textContent = routeCount;
    }

    var taxMapSearchEl = document.getElementById('taxMapSearch');
    if (taxMapSearchEl) taxMapSearchEl.addEventListener('input', applyTaxChildFilters);
    var taxRouteSearchEl = document.getElementById('taxRouteSearch');
    if (taxRouteSearchEl) taxRouteSearchEl.addEventListener('input', applyTaxChildFilters);

    var selectedTaxMasterId = '';
    var selectedTaxMasterName = '';
    var selectedTaxNameId = '';
    var selectedTaxNameLabel = '';

    function selectTaxMasterRow(rowEl, taxId, taxName) {
        var all = document.querySelectorAll('#taxMasterList .tax-select-row');
        for (var i = 0; i < all.length; i++) all[i].classList.remove('active');
        if (rowEl) rowEl.classList.add('active');
        selectedTaxMasterId = String(taxId || '');
        selectedTaxMasterName = String(taxName || '');
        selectedTaxNameId = '';
        selectedTaxNameLabel = '';

        var mapRows = document.querySelectorAll('#taxMapList .tax-map-row');
        for (var j = 0; j < mapRows.length; j++) mapRows[j].classList.remove('active');
        var mapSubEl = document.getElementById('taxMapSub');
        if (mapSubEl) mapSubEl.textContent = taxName;
        var routeSubEl = document.getElementById('taxRouteSub');
        if (routeSubEl) routeSubEl.textContent = taxName;
        applyTaxChildFilters();
    }

    function selectTaxNameRow(rowEl, nameId, nameLabel) {
        if (!rowEl) return;
        var all = document.querySelectorAll('#taxMapList .tax-map-row');
        for (var i = 0; i < all.length; i++) all[i].classList.remove('active');
        rowEl.classList.add('active');
        selectedTaxNameId = String(nameId || '');
        selectedTaxNameLabel = String(nameLabel || '');
    }

    function selectTaxMappedJobRow(rowEl) {
        if (!rowEl) return;
        var all = document.querySelectorAll('#taxMapList .tax-map-row');
        for (var i = 0; i < all.length; i++) all[i].classList.remove('active');
        rowEl.classList.add('active');
    }

    (function initSelectedTaxRow() {
        var preferredTaxId = '${params.taxId ?: ""}';
        var rows = document.querySelectorAll('#taxMasterList .tax-select-row');
        if (!rows || rows.length === 0) return;
        var targetRow = rows[0];
        if (preferredTaxId) {
            for (var i = 0; i < rows.length; i++) {
                if ((rows[i].getAttribute('data-tax-id') || '') === preferredTaxId) {
                    targetRow = rows[i];
                    break;
                }
            }
        }
        targetRow.click();
    })();

    document.addEventListener('click', function(e) {
        if (!e.target.closest('.eos-select')) closeAllEosSelects();
        var wrap = document.getElementById('profileMenuWrap');
        if (wrap && !wrap.contains(e.target)) closeProfileMenu();
    });

    document.addEventListener('keydown', function(e) {
        if (e.key === 'Escape') {
            if (closeAllEosSelects()) return;
            closeRemoveModal();
            toggleCfgModal('businessMasterModal', false);
            toggleCfgModal('taxMasterModal', false);
            toggleCfgModal('taxMappingModal', false);
            toggleCfgModal('taxRoutingModal', false);
            toggleCfgModal('businessMappingModal', false);
            toggleCfgModal('businessRoutingModal', false);
            toggleCfgModal('addBizModal', false);
        }
    });

    var sidebarToggleBtn = document.getElementById('sidebarToggleBtn');
    var appSidebar = document.getElementById('appSidebar');
    if (sidebarToggleBtn && appSidebar) {
        sidebarToggleBtn.addEventListener('click', function() {
            appSidebar.classList.toggle('open');
        });
    }

    function selectBmMasterType(typeKey) {
        applyMasterTypeCardSelection('bmMasterTypeCards', 'bmMasterTypeInput', 'bmDescriptionInput', typeKey);
    }

    function filterBmMasterTypes() {
        var searchEl = document.getElementById('bmTypeSearchInput');
        var clearEl = document.getElementById('bmTypeSearchClear');
        var emptyEl = document.getElementById('bmMasterTypeEmpty');
        var cards = document.querySelectorAll('#bmMasterTypeCards .bm-type-card');
        var q = searchEl ? searchEl.value.trim().toLowerCase() : '';
        if (clearEl) clearEl.classList.toggle('show', q.length > 0);
        var visible = 0;
        for (var i = 0; i < cards.length; i++) {
            var lbl = (cards[i].getAttribute('data-label') || '').toLowerCase();
            var match = !q || lbl.indexOf(q) === 0;
            cards[i].style.display = match ? '' : 'none';
            if (match) visible++;
        }
        if (emptyEl) emptyEl.style.display = visible === 0 ? 'inline-block' : 'none';
    }

    var bmSearchEl = document.getElementById('bmTypeSearchInput');
    var bmClearEl = document.getElementById('bmTypeSearchClear');
    if (bmSearchEl) bmSearchEl.addEventListener('input', filterBmMasterTypes);
    if (bmClearEl) {
        bmClearEl.addEventListener('click', function() {
            if (bmSearchEl) bmSearchEl.value = '';
            filterBmMasterTypes();
            if (bmSearchEl) bmSearchEl.focus();
        });
    }

    var bmFormEl = document.getElementById('bmBizForm');
    if (bmFormEl) {
        bmFormEl.addEventListener('submit', function(e) {
            var typeVal = ((document.getElementById('bmMasterTypeInput') || {}).value || '').trim();
            var descVal = ((document.getElementById('bmDescriptionInput') || {}).value || '').trim();
            if (!typeVal || !descVal) {
                e.preventDefault();
                var descEl = document.getElementById('bmDescriptionInput');
                if (descEl && !descVal) descEl.focus();
                return;
            }
        });
    }

    function openBusinessMasterModal() {
        if (bmSearchEl) bmSearchEl.value = '';
        filterBmMasterTypes();
        var descInp = document.getElementById('bmDescriptionInput');
        if (descInp) descInp.value = '';
        var firstCard = document.querySelector('#bmMasterTypeCards .bm-type-card');
        selectBmMasterType(firstCard ? firstCard.getAttribute('data-master-type') : '');
        toggleCfgModal('businessMasterModal', true, 'bmDescriptionInput');
    }

    function selectTmMasterType(typeKey) {
        applyMasterTypeCardSelection('tmMasterTypeCards', 'tmMasterTypeInput', 'tmDescriptionInput', typeKey);
        var hintInp = document.getElementById('tmHintInput');
        if (hintInp) {
            hintInp.placeholder = (typeKey === 'TAX_NAME')
                ? 'Enter Hint (e.g. SGST + CGST, Service Tax)'
                : 'Enter Hint (e.g. GST, Normal Tax)';
        }
    }

    function filterTmMasterTypes() {
        var searchEl = document.getElementById('tmTypeSearchInput');
        var clearEl = document.getElementById('tmTypeSearchClear');
        var emptyEl = document.getElementById('tmMasterTypeEmpty');
        var cards = document.querySelectorAll('#tmMasterTypeCards .bm-type-card');
        var q = searchEl ? searchEl.value.trim().toLowerCase() : '';
        if (clearEl) clearEl.classList.toggle('show', q.length > 0);
        var visible = 0;
        for (var i = 0; i < cards.length; i++) {
            var lbl = (cards[i].getAttribute('data-label') || '').toLowerCase();
            var match = !q || lbl.indexOf(q) === 0;
            cards[i].style.display = match ? '' : 'none';
            if (match) visible++;
        }
        if (emptyEl) emptyEl.style.display = visible === 0 ? 'inline-block' : 'none';
    }

    var tmSearchEl = document.getElementById('tmTypeSearchInput');
    var tmClearEl = document.getElementById('tmTypeSearchClear');
    if (tmSearchEl) tmSearchEl.addEventListener('input', filterTmMasterTypes);
    if (tmClearEl) {
        tmClearEl.addEventListener('click', function() {
            if (tmSearchEl) tmSearchEl.value = '';
            filterTmMasterTypes();
            if (tmSearchEl) tmSearchEl.focus();
        });
    }

    var TAX_HINT_FULL_FORMS = {
        gst: 'Goods and Services Tax',
        igst: 'Integrated Goods and Services Tax',
        sgst: 'State Goods and Services Tax',
        cgst: 'Central Goods and Services Tax'
    };

    function expandTaxHint(raw) {
        var trimmed = (raw || '').trim();
        if (!trimmed) return '';
        return TAX_HINT_FULL_FORMS[trimmed.toLowerCase()] || trimmed;
    }

    var tmHintInputEl = document.getElementById('tmHintInput');
    if (tmHintInputEl) {
        tmHintInputEl.addEventListener('blur', function() {
            var expanded = expandTaxHint(tmHintInputEl.value);
            if (expanded) tmHintInputEl.value = expanded;
        });
    }

    var tmFormEl = document.getElementById('tmTaxForm');
    if (tmFormEl) {
        tmFormEl.addEventListener('submit', function(e) {
            var typeVal = (document.getElementById('tmMasterTypeInput') || {}).value || 'TAX_TYPE';
            var descVal = ((document.getElementById('tmDescriptionInput') || {}).value || '').trim();
            if (!descVal) {
                e.preventDefault();
                var dEl = document.getElementById('tmDescriptionInput');
                if (dEl) dEl.focus();
                return;
            }
            var upVal = descVal.toUpperCase();
            var inferredCat = (upVal.indexOf('GST') !== -1 || upVal.indexOf('SGST') !== -1 || upVal.indexOf('CGST') !== -1 || upVal.indexOf('IGST') !== -1)
                ? 'GST'
                : 'NORMAL_TAX';
            var catHidden = document.getElementById('tmTaxCategoryInput');
            var nameHidden = document.getElementById('tmTaxNameHidden');
            var descHidden = document.getElementById('tmDescHidden');
            var hintEl = document.getElementById('tmHintInput');
            var hintVal = expandTaxHint(hintEl ? hintEl.value : '');
            if (hintEl && hintVal) hintEl.value = hintVal;
            if (catHidden) catHidden.value = inferredCat;
            if (nameHidden) nameHidden.value = descVal;
            if (descHidden) descHidden.value = hintVal || ((typeVal === 'TAX_TYPE') ? 'Tax Type' : (inferredCat === 'GST' ? 'GST' : 'Normal Tax'));
        });
    }

    function openTaxMasterModal() {
        if (tmSearchEl) tmSearchEl.value = '';
        filterTmMasterTypes();
        var idInp = document.getElementById('tmEditId');
        if (idInp) idInp.value = '';
        var titleEl = document.getElementById('tmModalTitle');
        if (titleEl) titleEl.innerHTML = '<i class="bi bi-percent"></i> Tax Master';
        var descInp = document.getElementById('tmDescriptionInput');
        var hintInp = document.getElementById('tmHintInput');
        if (descInp) descInp.value = '';
        if (hintInp) hintInp.value = '';
        var firstTmCard = document.querySelector('#tmMasterTypeCards .bm-type-card');
        selectTmMasterType(firstTmCard ? firstTmCard.getAttribute('data-master-type') : '');
        toggleCfgModal('taxMasterModal', true, 'tmDescriptionInput');
    }

    function openEditTaxMasterModal(btnEl) {
        if (!btnEl) return;
        if (tmSearchEl) tmSearchEl.value = '';
        filterTmMasterTypes();
        var idInp = document.getElementById('tmEditId');
        if (idInp) idInp.value = btnEl.dataset.id || '';
        var titleEl = document.getElementById('tmModalTitle');
        if (titleEl) titleEl.innerHTML = '<i class="bi bi-pencil-square"></i> Edit Tax Master';
        var name = btnEl.dataset.name || '';
        var storedDesc = btnEl.dataset.description || '';
        var descInp = document.getElementById('tmDescriptionInput');
        var hintInp = document.getElementById('tmHintInput');
        if (descInp) descInp.value = name;
        if (hintInp) hintInp.value = storedDesc;
        var masterType = (btnEl.dataset.masterType === 'TAX_TYPE' || storedDesc.toLowerCase() === 'tax type' || name.toUpperCase() === 'GST' || name.toUpperCase() === 'NORMAL TAX')
            ? 'TAX_TYPE'
            : 'TAX_NAME';
        var matchedCard = document.querySelector('#tmMasterTypeCards .bm-type-card[data-master-type="' + masterType + '"]');
        var fallbackCard = document.querySelector('#tmMasterTypeCards .bm-type-card');
        selectTmMasterType(matchedCard ? masterType : (fallbackCard ? fallbackCard.getAttribute('data-master-type') : ''));
        toggleCfgModal('taxMasterModal', true, 'tmDescriptionInput');
    }

    function positionToggleThumb(groupEl, instant) {
        if (!groupEl) return;
        var thumb = groupEl.querySelector('.cfg-toggle-thumb');
        var activeBtn = groupEl.querySelector('.cfg-toggle-pill.active');
        if (!thumb || !activeBtn || groupEl.offsetParent === null) return;
        if (instant) {
            var prevTrans = thumb.style.transition;
            thumb.style.transition = 'none';
            thumb.style.width = activeBtn.offsetWidth + 'px';
            thumb.style.transform = 'translateX(' + activeBtn.offsetLeft + 'px)';
            thumb.style.opacity = '1';
            thumb.offsetWidth;
            thumb.style.transition = prevTrans || '';
        } else {
            thumb.style.width = activeBtn.offsetWidth + 'px';
            thumb.style.transform = 'translateX(' + activeBtn.offsetLeft + 'px)';
            thumb.style.opacity = '1';
        }
    }

    function syncAllToggleThumbs(instant) {
        positionToggleThumb(document.getElementById('mappingToggleGroup'), instant);
        positionToggleThumb(document.getElementById('bmapToggleGroup'), instant);
        positionToggleThumb(document.getElementById('tmapToggleGroup'), instant);
    }

    function switchCfgView(viewKey) {
        var views = {
            master: document.getElementById('cfgViewMaster'),
            mapping: document.getElementById('cfgViewMapping'),
            party: document.getElementById('cfgViewParty'),
            price: document.getElementById('cfgViewPrice'),
            gst: document.getElementById('cfgViewGst')
        };
        for (var k in views) {
            if (views[k]) views[k].classList.toggle('active', k === viewKey);
        }
        if (typeof requestAnimationFrame === 'function') {
            requestAnimationFrame(function() { syncAllToggleThumbs(true); });
        } else {
            syncAllToggleThumbs(true);
        }
    }

    var mapSwitchTimer = null;
    function switchMapToggle(mode) {
        var isExisting = (mode === 'existing');
        var tabNew = document.getElementById('mapTabNew');
        var tabExisting = document.getElementById('mapTabExisting');
        var paneNew = document.getElementById('mapPaneNew');
        var paneExisting = document.getElementById('mapPaneExisting');
        if (tabNew) tabNew.classList.toggle('active', !isExisting);
        if (tabExisting) tabExisting.classList.toggle('active', isExisting);
        positionToggleThumb(document.getElementById('mappingToggleGroup'), false);

        var outPane = isExisting ? paneNew : paneExisting;
        var inPane = isExisting ? paneExisting : paneNew;
        if (!outPane || !inPane || inPane.style.display !== 'none') return;

        if (mapSwitchTimer) clearTimeout(mapSwitchTimer);
        outPane.classList.add('is-leaving');
        mapSwitchTimer = setTimeout(function() {
            outPane.style.display = 'none';
            outPane.classList.remove('is-leaving');
            inPane.classList.add('is-leaving');
            inPane.style.display = '';
            inPane.offsetHeight;
            inPane.classList.remove('is-leaving');
        }, 120);
    }

    var routeStoreName = '${(storeName ?: "Our Store")?.encodeAsJavaScript()}';
    var routeFetchEndpoint = '${createLink(controller: "configuration", action: "fetchJobRoutingDetails").encodeAsJavaScript()}';
    var _routeFetchSeq = 0;

    var routeAllParties = [
        <g:each in="${partyDetails}" var="pt" status="pIdx">
        { id: '${pt.id}', name: '${pt.partyName?.encodeAsJavaScript()}' }${pIdx < (partyDetails.size() - 1) ? ',' : ''}
        </g:each>
    ];

    var routeJobsData = [
        <g:each in="${routingPayloads}" var="rp" status="rpIdx">
        {
            id: '${rp.id}',
            label: '${(rp.label ?: "")?.encodeAsJavaScript()}',
            bizId: '${rp.bizId ?: ""}',
            bizLabel: '${(rp.bizLabel ?: "")?.encodeAsJavaScript()}',
            routingType: '${rp.routingType ?: "INSOURCE"}',
            partnerName: '${(rp.partnerName ?: "")?.encodeAsJavaScript()}',
            serviceRate: ${rp.serviceRate ?: 0.00},
            partyRate: ${rp.partyRate ?: 0.00},
            gstApplied: ${rp.gstApplied ? 'true' : 'false'},
            sgstPercent: ${rp.sgstPercent ?: 0.00},
            igstPercent: ${rp.igstPercent ?: 0.00},
            cgstPercent: ${rp.cgstPercent ?: 0.00},
            pmSgst: ${rp.pmSgst ?: 0.00},
            pmIgst: ${rp.pmIgst ?: 0.00},
            pmCgst: ${rp.pmCgst ?: 0.00},
            mappedParties: [<g:each in="${rp.mappedParties}" var="mpName" status="mpIdx">'${mpName?.encodeAsJavaScript()}'${mpIdx < (rp.mappedParties.size() - 1) ? ',' : ''}</g:each>],
            taxMappings: [<g:each in="${rp.taxMappings}" var="tmItem" status="tmIdx">{ bizId: '${tmItem.bizId ?: ""}', taxCategory: '${tmItem.taxCategory}', taxName: '${(tmItem.taxName ?: "")?.encodeAsJavaScript()}', sgstPercent: ${tmItem.sgstPercent ?: 0.00}, cgstPercent: ${tmItem.cgstPercent ?: 0.00}, igstPercent: ${tmItem.igstPercent ?: 0.00}, taxPercent: ${tmItem.taxPercent ?: 0.00} }${tmIdx < (rp.taxMappings.size() - 1) ? ',' : ''}</g:each>]
        }${rpIdx < (routingPayloads.size() - 1) ? ',' : ''}
        </g:each>
    ];

    function findRouteJobById(jobId, bizId) {
        if (!jobId) return null;
        if (bizId) {
            for (var i = 0; i < routeJobsData.length; i++) {
                if (String(routeJobsData[i].id) === String(jobId) && String(routeJobsData[i].bizId) === String(bizId)) {
                    return routeJobsData[i];
                }
            }
        }
        for (var j = 0; j < routeJobsData.length; j++) {
            if (String(routeJobsData[j].id) === String(jobId)) return routeJobsData[j];
        }
        return null;
    }

    function upsertRouteJobInCache(freshData) {
        if (!freshData || !freshData.id) return null;
        for (var i = 0; i < routeJobsData.length; i++) {
            if (String(routeJobsData[i].id) === String(freshData.id) &&
                (!freshData.bizId || String(routeJobsData[i].bizId) === String(freshData.bizId))) {
                routeJobsData[i] = freshData;
                return routeJobsData[i];
            }
        }
        routeJobsData.push(freshData);
        return freshData;
    }

    function populateRouteJobOptions(bizId, preferredJobId) {
        var jobSel = document.getElementById('routeJobSelect');
        if (!jobSel) return;
        jobSel.innerHTML = '';
        var ph = document.createElement('option');
        ph.value = '';
        ph.textContent = 'Select Job Name';
        jobSel.appendChild(ph);

        var count = 0;
        for (var i = 0; i < routeJobsData.length; i++) {
            var j = routeJobsData[i];
            if (bizId && String(j.bizId) !== String(bizId)) continue;
            var opt = document.createElement('option');
            opt.value = j.id;
            opt.textContent = (!bizId && j.bizLabel) ? (j.label + ' - ' + j.bizLabel) : j.label;
            if (preferredJobId && String(j.id) === String(preferredJobId)) opt.selected = true;
            jobSel.appendChild(opt);
            count++;
        }
        if (count === 0 && bizId) {
            ph.textContent = 'No jobs mapped to this Business Name';
        }
        refreshEosSelect(jobSel);
    }

    function populateRoutePartyOptions(jobObj, preferredPartyName) {
        var partySel = document.getElementById('routePartySelect');
        if (!partySel) return;
        partySel.innerHTML = '';
        var workSel = document.getElementById('routeWorkSource');
        var isOut = workSel && workSel.value === 'OUTSOURCE';

        if (!isOut) {
            var storeOpt = document.createElement('option');
            storeOpt.value = '';
            storeOpt.textContent = routeStoreName || 'Our Store';
            storeOpt.selected = true;
            partySel.appendChild(storeOpt);
            partySel.disabled = true;
            refreshEosSelect(partySel);
            return;
        }

        var ph = document.createElement('option');
        ph.value = '';
        ph.textContent = 'Select Party';
        partySel.appendChild(ph);

        var mappedSet = {};
        var mappedList = (jobObj && jobObj.mappedParties) ? jobObj.mappedParties : [];
        for (var m = 0; m < mappedList.length; m++) {
            mappedSet[mappedList[m]] = true;
            var optM = document.createElement('option');
            optM.value = mappedList[m];
            optM.textContent = mappedList[m];
            if (preferredPartyName && mappedList[m] === preferredPartyName) optM.selected = true;
            partySel.appendChild(optM);
        }

        for (var p = 0; p < routeAllParties.length; p++) {
            var pName = routeAllParties[p].name;
            if (!pName || mappedSet[pName]) continue;
            var optP = document.createElement('option');
            optP.value = pName;
            optP.textContent = pName;
            if (preferredPartyName && pName === preferredPartyName) optP.selected = true;
            partySel.appendChild(optP);
        }

        if (preferredPartyName && !partySel.value) {
            var extraOpt = document.createElement('option');
            extraOpt.value = preferredPartyName;
            extraOpt.textContent = preferredPartyName;
            extraOpt.selected = true;
            partySel.appendChild(extraOpt);
        }

        partySel.disabled = false;
        refreshEosSelect(partySel);
    }

    function buildDynamicTaxRowEl(taxName, pctVal, amtVal) {
        var row = document.createElement('div');
        row.className = 'route-tax-row';

        var lbl = document.createElement('span');
        lbl.className = 'route-tax-name';
        lbl.textContent = taxName;
        row.appendChild(lbl);

        var pctSpan = document.createElement('span');
        pctSpan.className = 'route-tax-pct';
        pctSpan.textContent = Number(pctVal || 0).toFixed(2) + '%';
        row.appendChild(pctSpan);

        var amtSpan = document.createElement('span');
        amtSpan.className = 'route-tax-amt-text';
        amtSpan.textContent = '\u20B9' + Number(amtVal || 0).toFixed(2);
        row.appendChild(amtSpan);

        return row;
    }

    var currentRouteJobTaxMappings = [];

    function syncRouteGstUi() {
        var gstChk = document.getElementById('routeGstApplicable');
        var gstLbl = document.getElementById('routeGstInlineLbl');
        var taxCard = document.getElementById('routeTaxCard');
        var hasMappedTax = Array.isArray(currentRouteJobTaxMappings) && currentRouteJobTaxMappings.length > 0;
        if (gstChk) {
            gstChk.disabled = !hasMappedTax;
            if (!hasMappedTax) gstChk.checked = false;
        }
        var checked = !!(hasMappedTax && gstChk && gstChk.checked);
        if (gstLbl) {
            gstLbl.classList.toggle('is-checked', checked);
            gstLbl.classList.toggle('is-disabled', !hasMappedTax);
            gstLbl.title = hasMappedTax ? '' : 'No tax mapped for this job under the selected business type';
        }
        if (taxCard) taxCard.classList.toggle('show', checked);
    }

    function recalcRoutingTotals() {
        var svcInp = document.getElementById('routeServiceRate');
        var pRateInp = document.getElementById('routePartyRate');
        var workSel = document.getElementById('routeWorkSource');
        var isOut = workSel && workSel.value === 'OUTSOURCE';

        var svcRate = Math.max(0, parseFloat(svcInp ? svcInp.value : '0') || 0);
        var partyRate = isOut ? Math.max(0, parseFloat(pRateInp ? pRateInp.value : '0') || 0) : 0;
        var baseTotal = svcRate + partyRate;

        var totalAmtInp = document.getElementById('routeTotalAmount');
        if (totalAmtInp) totalAmtInp.value = baseTotal.toFixed(2);

        var gstChk = document.getElementById('routeGstApplicable');
        var gstOn = !!(gstChk && gstChk.checked);
        var sgstPct = gstOn ? Math.max(0, parseFloat((document.getElementById('routeSgstPct') || {}).value || '0') || 0) : 0;
        var igstPct = gstOn ? Math.max(0, parseFloat((document.getElementById('routeIgstPct') || {}).value || '0') || 0) : 0;
        var cgstPct = gstOn ? Math.max(0, parseFloat((document.getElementById('routeCgstPct') || {}).value || '0') || 0) : 0;

        var gstMapped = [];
        var normalMapped = [];
        for (var m = 0; m < currentRouteJobTaxMappings.length; m++) {
            var tmEntry = currentRouteJobTaxMappings[m];
            if ((tmEntry.taxCategory || '').toUpperCase() === 'NORMAL_TAX') {
                normalMapped.push(tmEntry);
            } else {
                gstMapped.push(tmEntry);
            }
        }
        var showGstRows = (gstMapped.length > 0 || normalMapped.length === 0);
        var showNormalRows = (normalMapped.length > 0);

        var titleTextEl = document.getElementById('routeTaxTitleText');
        if (titleTextEl) {
            if (!showGstRows && showNormalRows) {
                titleTextEl.textContent = 'Normal Tax Details';
            } else if (showGstRows && !showNormalRows) {
                titleTextEl.textContent = 'GST Details';
            } else {
                titleTextEl.textContent = 'Tax Details';
            }
        }

        var taxHead = document.getElementById('routeTaxTableHead');
        var rowsWrap = document.getElementById('routeTaxRowsWrap');
        var totalTaxBar = document.getElementById('routeTotalTaxBar');

        var totalTax = 0;
        if (rowsWrap) {
            rowsWrap.innerHTML = '';
            if (taxHead) taxHead.style.display = 'grid';
            if (totalTaxBar) totalTaxBar.style.display = 'flex';
            if (showGstRows) {
                var sgstAmt = Math.round((baseTotal * sgstPct / 100) * 100) / 100;
                var cgstAmt = Math.round((baseTotal * cgstPct / 100) * 100) / 100;
                var igstAmt = Math.round((baseTotal * igstPct / 100) * 100) / 100;
                var staticTaxes = [
                    { name: 'SGST', pct: gstOn ? sgstPct : 0, amt: gstOn ? sgstAmt : 0 },
                    { name: 'CGST', pct: gstOn ? cgstPct : 0, amt: gstOn ? cgstAmt : 0 },
                    { name: 'IGST', pct: gstOn ? igstPct : 0, amt: gstOn ? igstAmt : 0 }
                ];
                for (var t = 0; t < staticTaxes.length; t++) {
                    rowsWrap.appendChild(buildDynamicTaxRowEl(staticTaxes[t].name, staticTaxes[t].pct, staticTaxes[t].amt));
                    if (gstOn) totalTax += staticTaxes[t].amt;
                }
            }
            if (showNormalRows) {
                for (var n = 0; n < normalMapped.length; n++) {
                    var nm = normalMapped[n];
                    var nPct = gstOn ? Math.max(0, Number(nm.taxPercent || 0)) : 0;
                    var nAmt = Math.round((baseTotal * nPct / 100) * 100) / 100;
                    rowsWrap.appendChild(buildDynamicTaxRowEl(nm.taxName || 'Normal Tax', nPct, nAmt));
                    if (gstOn) totalTax += nAmt;
                }
            }
        }

        totalTax = gstOn ? Math.round(totalTax * 100) / 100 : 0;
        var grandTotal = Math.round((baseTotal + totalTax) * 100) / 100;

        var totalTaxEl = document.getElementById('routeTotalTax');
        var grandEl = document.getElementById('routeGrandTotal');
        if (totalTaxEl) totalTaxEl.textContent = '\u20B9' + totalTax.toFixed(2);
        if (grandEl) grandEl.textContent = '\u20B9' + grandTotal.toFixed(2);
    }

    function applyWorkSourceUi(jobObj) {
        var workSel = document.getElementById('routeWorkSource');
        var pRateInp = document.getElementById('routePartyRate');
        var isOut = workSel && workSel.value === 'OUTSOURCE';

        var partySel = document.getElementById('routePartySelect');
        var curParty = partySel ? partySel.value : '';
        var preferredParty = isOut ? (curParty || (jobObj ? jobObj.partnerName : '') || (jobObj && jobObj.mappedParties && jobObj.mappedParties[0]) || '') : '';
        populateRoutePartyOptions(jobObj, preferredParty);

        if (pRateInp) {
            pRateInp.readOnly = true;
            if (!isOut) {
                pRateInp.value = '0.00';
            } else {
                var prVal = (jobObj && jobObj.partyRate > 0) ? Number(jobObj.partyRate) : 0;
                pRateInp.value = prVal.toFixed(2);
            }
        }
        recalcRoutingTotals();
    }

    function fetchLiveRoutingForJob(jobId, bizId) {
        if (!jobId || !routeFetchEndpoint) return;
        var seq = ++_routeFetchSeq;
        var url = routeFetchEndpoint + '?jobId=' + encodeURIComponent(jobId);
        if (bizId) url += '&businessTypeId=' + encodeURIComponent(bizId);
        fetch(url, {
            cache: 'no-store',
            headers: { 'X-Requested-With': 'XMLHttpRequest' }
        })
            .then(function(res) { return res.ok ? res.json() : null; })
            .then(function(payload) {
                if (seq !== _routeFetchSeq || !payload || !payload.success || !payload.data) return;
                var fresh = upsertRouteJobInCache(payload.data);
                var jobSel = document.getElementById('routeJobSelect');
                if (jobSel && String(jobSel.value) === String(fresh.id)) {
                    applyJobRatesToRoutingForm(fresh, true, bizId || fresh.bizId);
                }
            })
            .catch(function() { /* fallback to initial cached data */ });
    }

    function scopeTaxMappingsByBiz(rawList, bizId) {
        var list = Array.isArray(rawList) ? rawList : [];
        if (!bizId) return list;
        var scoped = [];
        for (var i = 0; i < list.length; i++) {
            if (!list[i].bizId || String(list[i].bizId) === String(bizId)) {
                scoped.push(list[i]);
            }
        }
        return scoped;
    }

    function applyJobRatesToRoutingForm(jobObj, skipRemoteFetch, activeBizId) {
        var svcInp = document.getElementById('routeServiceRate');
        var pRateInp = document.getElementById('routePartyRate');
        var workSel = document.getElementById('routeWorkSource');
        var gstChk = document.getElementById('routeGstApplicable');
        var sgstInp = document.getElementById('routeSgstPct');
        var igstInp = document.getElementById('routeIgstPct');
        var cgstInp = document.getElementById('routeCgstPct');

        if (!jobObj) {
            currentRouteJobTaxMappings = [];
            if (svcInp) svcInp.value = '0.00';
            if (pRateInp) { pRateInp.value = '0.00'; pRateInp.readOnly = true; }
            if (workSel) { workSel.value = 'INSOURCE'; refreshEosSelect(workSel); }
            if (gstChk) gstChk.checked = false;
            if (sgstInp) sgstInp.value = '0.00';
            if (igstInp) igstInp.value = '0.00';
            if (cgstInp) cgstInp.value = '0.00';
            populateRoutePartyOptions(null, '');
            syncRouteGstUi();
            recalcRoutingTotals();
            return;
        }

        var targetBizId = String(activeBizId || jobObj.bizId || '');
        var allMappings = Array.isArray(jobObj.taxMappings) ? jobObj.taxMappings : [];
        var scopedMappings = scopeTaxMappingsByBiz(allMappings, targetBizId);
        currentRouteJobTaxMappings = scopedMappings;

        var bizSel = document.getElementById('routeBizSelect');
        if (bizSel && targetBizId && String(bizSel.value) !== targetBizId) {
            bizSel.value = targetBizId;
            refreshEosSelect(bizSel);
            populateRouteJobOptions(targetBizId, jobObj.id);
        }

        if (workSel) {
            workSel.value = jobObj.routingType || 'INSOURCE';
            refreshEosSelect(workSel);
        }

        if (svcInp) {
            svcInp.value = Number(jobObj.serviceRate || 0).toFixed(2);
        }

        var isOut = (workSel && workSel.value === 'OUTSOURCE');
        if (pRateInp) {
            pRateInp.readOnly = true;
            var prVal = isOut ? Number(jobObj.partyRate || 0) : 0;
            pRateInp.value = prVal.toFixed(2);
        }

        var sgstVal = Number(jobObj.sgstPercent || 0);
        var igstVal = Number(jobObj.igstPercent || 0);
        var cgstVal = Number(jobObj.cgstPercent || 0);
        if (!skipRemoteFetch && allMappings.length > 0) {
            if (scopedMappings.length > 0) {
                var sumS = 0, sumC = 0, sumI = 0;
                for (var sm = 0; sm < scopedMappings.length; sm++) {
                    sumS += Number(scopedMappings[sm].sgstPercent || 0);
                    sumC += Number(scopedMappings[sm].cgstPercent || 0);
                    sumI += Number(scopedMappings[sm].igstPercent || 0);
                }
                sgstVal = Math.min(100, sumS);
                cgstVal = Math.min(100, sumC);
                igstVal = Math.min(100, sumI);
            } else {
                sgstVal = 0;
                cgstVal = 0;
                igstVal = 0;
            }
        }

        if (gstChk) gstChk.checked = !!jobObj.gstApplied;
        if (sgstInp) sgstInp.value = sgstVal.toFixed(2);
        if (igstInp) igstInp.value = igstVal.toFixed(2);
        if (cgstInp) cgstInp.value = cgstVal.toFixed(2);

        syncRouteGstUi();
        populateRoutePartyOptions(jobObj, isOut ? (jobObj.partnerName || '') : '');
        recalcRoutingTotals();

        if (!skipRemoteFetch) {
            fetchLiveRoutingForJob(jobObj.id, targetBizId);
        }
    }

    (function wireRoutingModalEvents() {
        var bizSel = document.getElementById('routeBizSelect');
        var jobSel = document.getElementById('routeJobSelect');
        var workSel = document.getElementById('routeWorkSource');
        var partySel = document.getElementById('routePartySelect');
        var gstChk = document.getElementById('routeGstApplicable');
        var formEl = document.getElementById('routingConfigForm');

        if (bizSel) {
            bizSel.addEventListener('change', function() {
                populateRouteJobOptions(bizSel.value, '');
                applyJobRatesToRoutingForm(null);
            });
        }
        if (jobSel) {
            jobSel.addEventListener('change', function() {
                var currentBizId = bizSel ? bizSel.value : '';
                var jobObj = findRouteJobById(jobSel.value, currentBizId);
                applyJobRatesToRoutingForm(jobObj, false, currentBizId);
            });
        }
        var svcInp = document.getElementById('routeServiceRate');
        if (svcInp) {
            svcInp.addEventListener('input', function() {
                recalcRoutingTotals();
            });
        }
        if (workSel) {
            workSel.addEventListener('change', function() {
                var jobObj = findRouteJobById(jobSel ? jobSel.value : '', bizSel ? bizSel.value : '');
                applyWorkSourceUi(jobObj);
            });
        }
        if (partySel) {
            partySel.addEventListener('change', function() {
                recalcRoutingTotals();
            });
        }
        if (gstChk) {
            gstChk.addEventListener('change', function() {
                var hasMappedTax = Array.isArray(currentRouteJobTaxMappings) && currentRouteJobTaxMappings.length > 0;
                if (!hasMappedTax) {
                    gstChk.checked = false;
                    if (typeof showCfgErrorToast === 'function') {
                        showCfgErrorToast('No tax mapped for this job under the selected business type.');
                    }
                    syncRouteGstUi();
                    recalcRoutingTotals();
                    return;
                }
                if (gstChk.checked) {
                    var jobObj = findRouteJobById(jobSel ? jobSel.value : '', bizSel ? bizSel.value : '');
                    var sgstInp = document.getElementById('routeSgstPct');
                    var igstInp = document.getElementById('routeIgstPct');
                    var cgstInp = document.getElementById('routeCgstPct');
                    var allZero = ((parseFloat(sgstInp ? sgstInp.value : '0') || 0) === 0) &&
                                  ((parseFloat(igstInp ? igstInp.value : '0') || 0) === 0) &&
                                  ((parseFloat(cgstInp ? cgstInp.value : '0') || 0) === 0);
                    if (allZero && jobObj) {
                        if (sgstInp) sgstInp.value = Number(jobObj.pmSgst || 0).toFixed(2);
                        if (igstInp) igstInp.value = Number(jobObj.pmIgst || 0).toFixed(2);
                        if (cgstInp) cgstInp.value = Number(jobObj.pmCgst || 0).toFixed(2);
                    }
                }
                syncRouteGstUi();
                recalcRoutingTotals();
            });
        }

        if (formEl) {
            formEl.addEventListener('submit', function(e) {
                var hidJob = document.getElementById('routeJobIdHidden');
                var jobVal = (hidJob && hidJob.value) || (jobSel && jobSel.value);
                if (!jobVal) {
                    e.preventDefault();
                    if (typeof showCfgErrorToast === 'function') {
                        showCfgErrorToast('Please choose a Job Name first.');
                    }
                }
            });
        }
    })();

    function showCfgErrorToast(msg) {
        var el = document.getElementById('errorToast');
        if (!el) {
            el = document.createElement('div');
            el.className = 'error-toast';
            el.id = 'errorToast';
            el.setAttribute('role', 'alert');
            el.innerHTML = '<i class="bi bi-exclamation-triangle-fill"></i><span></span><button type="button" class="toast-close" onclick="dismissErrorToast()" aria-label="Dismiss">&times;</button>';
            document.body.appendChild(el);
        }
        var sp = el.querySelector('span');
        if (sp) sp.textContent = msg;
        el.classList.remove('hide');
        if (window._cfgErrToastTimer) clearTimeout(window._cfgErrToastTimer);
        window._cfgErrToastTimer = setTimeout(dismissErrorToast, 4000);
    }

    window.addEventListener('resize', function() { syncAllToggleThumbs(true); });
    syncAllToggleThumbs(true);

    function pushCfgHistory(sectionKey, tabKey, targetUrl) {
        if (!window.history || !window.history.pushState) return;
        var nextUrl = targetUrl;
        if (!nextUrl) {
            try {
                var u = new URL(window.location.href);
                if (sectionKey) u.searchParams.set('section', sectionKey);
                if (tabKey) u.searchParams.set('tab', tabKey);
                nextUrl = u.pathname + u.search;
            } catch (ignored) {
                nextUrl = window.location.pathname + '?section=' + encodeURIComponent(sectionKey || 'job') + '&tab=' + encodeURIComponent(tabKey || 'master');
            }
        }
        var curFull = window.location.pathname + window.location.search;
        if (nextUrl === curFull && window.history.state && window.history.state.cfgTab === tabKey && window.history.state.cfgSection === sectionKey) {
            return;
        }
        window.history.pushState({ cfgSection: sectionKey, cfgTab: tabKey, url: nextUrl }, '', nextUrl);
    }

    var bmapUnmappedJobs = [
        <g:each in="${unmappedJobs}" var="uj" status="uIdx">
        { id: '${uj.id}', code: '${(uj.code ?: uj.label)?.encodeAsJavaScript()}', label: '${uj.label?.encodeAsJavaScript()}', isGlobalUnmapped: true, deleteUrl: '${createLink(controller: "configuration", action: "deleteJobName", id: uj.id, params: [section: "job", tab: "master"]).encodeAsJavaScript()}' }${uIdx < (unmappedJobs.size() - 1) ? ',' : ''}
        </g:each>
    ];
    var bmapMappedJobs = [
        <g:each in="${mappedJobs}" var="mj" status="mIdx">
        { id: '${mj.jobName?.id}', bizId: '${mj.businessType?.id ?: ""}', bizLabel: '${(mj.businessType?.label ?: "").encodeAsJavaScript()}', code: '${(mj.jobName?.code ?: mj.jobName?.label)?.encodeAsJavaScript()}', label: '${mj.jobName?.label?.encodeAsJavaScript()}', isGlobalUnmapped: false }${mIdx < (mappedJobs.size() - 1) ? ',' : ''}
        </g:each>
    ];
    var bmapMode = 'new';
    var bmapSelectedBizId = '${selectedBiz?.id ?: (businessTypes ? businessTypes[0]?.id : "")}';
    var bmapSelectedJobIds = {};
    var bmapUnmapJobIds = {};
    var bmapRenderTimer = null;

    function getBmapExistList(bizId) {
        return bmapMappedJobs.filter(function(j) { return String(j.bizId) === String(bizId); });
    }

    function getBmapNewList(bizId) {
        var existList = getBmapExistList(bizId);
        var existCodes = {};
        for (var i = 0; i < existList.length; i++) {
            existCodes[(existList[i].code || existList[i].label || '').toUpperCase()] = true;
        }
        var seen = {};
        var res = [];
        var addIfEligible = function(item) {
            var key = (item.code || item.label || '').toUpperCase();
            if (!key || existCodes[key] || seen[key]) return;
            seen[key] = true;
            res.push(item);
        };
        for (var u = 0; u < bmapUnmappedJobs.length; u++) addIfEligible(bmapUnmappedJobs[u]);
        for (var m = 0; m < bmapMappedJobs.length; m++) addIfEligible(bmapMappedJobs[m]);
        return res;
    }

    function updateBmapCounts() {
        var newCntEl = document.getElementById('bmapTabNewCount');
        var existCntEl = document.getElementById('bmapTabExistCount');
        if (newCntEl) newCntEl.textContent = String(getBmapNewList(bmapSelectedBizId).length);
        if (existCntEl) existCntEl.textContent = String(getBmapExistList(bmapSelectedBizId).length);
        positionToggleThumb(document.getElementById('bmapToggleGroup'), true);
    }

    function syncBmapHiddenJobs() {
        var ids = [];
        var src = (bmapMode === 'exist') ? bmapUnmapJobIds : bmapSelectedJobIds;
        for (var k in src) {
            if (src[k]) ids.push(k);
        }
        var inp = document.getElementById('bmapJobIdsInput');
        if (inp) inp.value = ids.join(',');
    }

    function filterBmapBizCards() {
        var searchEl = document.getElementById('bmapBizSearchInput');
        var clearEl = document.getElementById('bmapBizSearchClear');
        var emptyEl = document.getElementById('bmapBizEmpty');
        var cards = document.querySelectorAll('#bmapBizCards .bmap-card');
        var q = searchEl ? searchEl.value.trim().toLowerCase() : '';
        if (clearEl) clearEl.classList.toggle('show', q.length > 0);
        var visible = 0;
        for (var i = 0; i < cards.length; i++) {
            var lbl = (cards[i].getAttribute('data-label') || '').toLowerCase();
            var match = !q || lbl.indexOf(q) === 0;
            cards[i].style.display = match ? '' : 'none';
            if (match) visible++;
        }
        if (emptyEl) emptyEl.style.display = (cards.length > 0 && visible === 0) ? 'inline-block' : 'none';
        var bizGrid = document.getElementById('bmapBizCards');
        if (bizGrid) bizGrid.scrollLeft = 0;
        refreshBmapNavArrows();
    }

    var bmapBizSearchEl = document.getElementById('bmapBizSearchInput');
    var bmapBizClearEl = document.getElementById('bmapBizSearchClear');
    var bmapJobSearchEl = document.getElementById('bmapJobSearchInput');
    var bmapJobClearEl = document.getElementById('bmapJobSearchClear');
    if (bmapBizSearchEl) bmapBizSearchEl.addEventListener('input', filterBmapBizCards);
    if (bmapBizClearEl) {
        bmapBizClearEl.addEventListener('click', function() {
            if (bmapBizSearchEl) bmapBizSearchEl.value = '';
            filterBmapBizCards();
            if (bmapBizSearchEl) bmapBizSearchEl.focus();
        });
    }
    if (bmapJobSearchEl) {
        bmapJobSearchEl.addEventListener('input', function() {
            renderBmapJobCards(false);
        });
    }
    if (bmapJobClearEl) {
        bmapJobClearEl.addEventListener('click', function() {
            if (bmapJobSearchEl) bmapJobSearchEl.value = '';
            renderBmapJobCards(false);
            if (bmapJobSearchEl) bmapJobSearchEl.focus();
        });
    }

    function renderBmapJobCards(animate) {
        var wrap = document.getElementById('bmapJobCards');
        if (!wrap) return;

        var doRender = function() {
            wrap.innerHTML = '';
            var baseList = (bmapMode === 'exist')
                ? getBmapExistList(bmapSelectedBizId)
                : getBmapNewList(bmapSelectedBizId);

            var q = bmapJobSearchEl ? bmapJobSearchEl.value.trim().toLowerCase() : '';
            if (bmapJobClearEl) bmapJobClearEl.classList.toggle('show', q.length > 0);

            var list = q
                ? baseList.filter(function(j) { return (j.label || '').toLowerCase().indexOf(q) === 0; })
                : baseList;

            if (!list.length) {
                var emptySpan = document.createElement('span');
                emptySpan.className = 'bmap-hint';
                emptySpan.textContent = q ? 'No matching job name' : 'No job names available';
                wrap.appendChild(emptySpan);
                syncBmapHiddenJobs();
                wrap.scrollTop = 0;
                refreshBmapNavArrows();
                return;
            }

            for (var i = 0; i < list.length; i++) {
                (function(item, idx) {
                    var btn = document.createElement('button');
                    btn.type = 'button';
                    btn.title = item.label || '';
                    var isActive = (bmapMode === 'exist') ? !bmapUnmapJobIds[item.id] : !!bmapSelectedJobIds[item.id];
                    var isUnmap = (bmapMode === 'exist') && !!bmapUnmapJobIds[item.id];
                    btn.className = 'bmap-card' + (isActive ? ' active' : '') + (isUnmap ? ' is-unmap' : '');
                    btn.style.animationDelay = Math.min(idx * 22, 160) + 'ms';

                    var iconWrap = document.createElement('span');
                    iconWrap.className = 'bmap-card-icon';
                    var ic = document.createElement('i');
                    ic.className = isUnmap ? 'bi bi-x-circle' : (isActive ? 'bi bi-check-lg' : 'bi bi-card-checklist');
                    iconWrap.appendChild(ic);
                    btn.appendChild(iconWrap);

                    var textWrap = document.createElement('span');
                    textWrap.className = 'tmap-card-text';
                    var titleSp = document.createElement('span');
                    titleSp.className = 'tmap-card-title';
                    titleSp.textContent = item.label;
                    textWrap.appendChild(titleSp);
                    if (item.hint) {
                        var subSp = document.createElement('span');
                        subSp.className = 'tmap-card-sub';
                        subSp.textContent = item.hint;
                        textWrap.appendChild(subSp);
                    }
                    btn.appendChild(textWrap);


                    btn.addEventListener('click', function() {
                        var nowActive, nowUnmap;
                        if (bmapMode === 'exist') {
                            bmapUnmapJobIds[item.id] = !bmapUnmapJobIds[item.id];
                            nowUnmap = !!bmapUnmapJobIds[item.id];
                            nowActive = !nowUnmap;
                        } else {
                            bmapSelectedJobIds[item.id] = !bmapSelectedJobIds[item.id];
                            nowActive = !!bmapSelectedJobIds[item.id];
                            nowUnmap = false;
                        }
                        btn.classList.toggle('active', nowActive);
                        btn.classList.toggle('is-unmap', nowUnmap);
                        ic.className = nowUnmap ? 'bi bi-x-circle' : (nowActive ? 'bi bi-check-lg' : 'bi bi-card-checklist');
                        syncBmapHiddenJobs();
                    });

                    wrap.appendChild(btn);
                })(list[i], i);
            }
            syncBmapHiddenJobs();
            wrap.scrollTop = 0;
            refreshBmapNavArrows();
        };

        if (animate) {
            if (bmapRenderTimer) clearTimeout(bmapRenderTimer);
            wrap.classList.remove('is-entering');
            wrap.classList.add('is-leaving');
            bmapRenderTimer = setTimeout(function() {
                doRender();
                wrap.classList.add('is-entering');
                wrap.offsetHeight;
                wrap.classList.remove('is-leaving');
            }, 125);
        } else {
            wrap.classList.remove('is-entering');
            doRender();
        }
    }

    function setBmapMode(mode) {
        bmapMode = (mode === 'exist') ? 'exist' : 'new';
        var inpMode = document.getElementById('bmapModeInput');
        if (inpMode) inpMode.value = bmapMode;
        var tabNew = document.getElementById('bmapTabNew');
        var tabExist = document.getElementById('bmapTabExist');
        var isExist = (bmapMode === 'exist');
        if (tabNew) tabNew.classList.toggle('active', !isExist);
        if (tabExist) tabExist.classList.toggle('active', isExist);
        positionToggleThumb(document.getElementById('bmapToggleGroup'), false);
        bmapSelectedJobIds = {};
        bmapUnmapJobIds = {};
        renderBmapJobCards(true);
    }

    function selectBmapBiz(bizId) {
        bmapSelectedBizId = bizId;
        var inp = document.getElementById('bmapBizIdInput');
        if (inp) inp.value = bizId;
        var cards = document.querySelectorAll('#bmapBizCards .bmap-card');
        for (var i = 0; i < cards.length; i++) {
            cards[i].classList.toggle('active', cards[i].getAttribute('data-biz-id') === String(bizId));
        }
        bmapSelectedJobIds = {};
        bmapUnmapJobIds = {};
        updateBmapCounts();
        renderBmapJobCards(false);
    }

    function updateBmapCarouselState(gridId, prevBtnId, nextBtnId) {
        var grid = document.getElementById(gridId);
        var prevBtn = document.getElementById(prevBtnId);
        var nextBtn = document.getElementById(nextBtnId);
        if (!grid) return;
        if (grid.clientWidth <= 0) {
            if (prevBtn) prevBtn.disabled = true;
            if (nextBtn) nextBtn.disabled = false;
            return;
        }
        var maxScroll = Math.max(0, grid.scrollWidth - grid.clientWidth);
        if (prevBtn) prevBtn.disabled = grid.scrollLeft <= 2;
        if (nextBtn) nextBtn.disabled = (maxScroll <= 2) || (grid.scrollLeft >= maxScroll - 2);
    }

    function wireBmapCarousel(gridId, prevBtnId, nextBtnId) {
        var grid = document.getElementById(gridId);
        var prevBtn = document.getElementById(prevBtnId);
        var nextBtn = document.getElementById(nextBtnId);
        if (!grid || !prevBtn || !nextBtn) return;
        var sync = function() { updateBmapCarouselState(gridId, prevBtnId, nextBtnId); };
        var stepScroll = function(dir) {
            var maxScroll = Math.max(0, grid.scrollWidth - grid.clientWidth);
            var step = Math.max(220, Math.round(grid.clientWidth * 0.65));
            var targetLeft = Math.max(0, Math.min(maxScroll, grid.scrollLeft + (dir * step)));
            if (typeof grid.scrollTo === 'function') {
                grid.scrollTo({ left: targetLeft, behavior: 'smooth' });
            } else {
                grid.scrollLeft = targetLeft;
            }
            setTimeout(sync, 340);
        };
        prevBtn.addEventListener('click', function(e) {
            e.preventDefault();
            e.stopPropagation();
            stepScroll(-1);
        });
        nextBtn.addEventListener('click', function(e) {
            e.preventDefault();
            e.stopPropagation();
            stepScroll(1);
        });
        grid.addEventListener('scroll', sync, { passive: true });
    }

    function refreshBmapNavArrows() {
        var runSync = function() {
            updateBmapCarouselState('bmapBizCards', 'bmapBizPrevBtn', 'bmapBizNextBtn');
        };
        if (typeof requestAnimationFrame === 'function') {
            requestAnimationFrame(runSync);
        } else {
            runSync();
        }
    }

    wireBmapCarousel('bmapBizCards', 'bmapBizPrevBtn', 'bmapBizNextBtn');

    function openBusinessMappingModal(preBizId, preMode) {
        bmapSelectedJobIds = {};
        bmapUnmapJobIds = {};
        if (bmapBizSearchEl) bmapBizSearchEl.value = '';
        if (bmapJobSearchEl) bmapJobSearchEl.value = '';
        filterBmapBizCards();
        if (preBizId) {
            bmapSelectedBizId = String(preBizId);
        }
        bmapMode = (preMode === 'exist') ? 'exist' : 'new';
        var inpMode = document.getElementById('bmapModeInput');
        if (inpMode) inpMode.value = bmapMode;
        var tabNew = document.getElementById('bmapTabNew');
        var tabExist = document.getElementById('bmapTabExist');
        var isExist = (bmapMode === 'exist');
        if (tabNew) tabNew.classList.toggle('active', !isExist);
        if (tabExist) tabExist.classList.toggle('active', isExist);
        if (bmapSelectedBizId) {
            var inpBiz = document.getElementById('bmapBizIdInput');
            if (inpBiz) inpBiz.value = bmapSelectedBizId;
            var cards = document.querySelectorAll('#bmapBizCards .bmap-card');
            for (var i = 0; i < cards.length; i++) {
                var isMatch = cards[i].getAttribute('data-biz-id') === String(bmapSelectedBizId);
                cards[i].classList.toggle('active', isMatch);
                if (isMatch && typeof cards[i].scrollIntoView === 'function') {
                    cards[i].scrollIntoView({ behavior: 'auto', inline: 'nearest', block: 'nearest' });
                }
            }
        }
        updateBmapCounts();
        renderBmapJobCards(false);
        toggleCfgModal('businessMappingModal', true);
        if (typeof requestAnimationFrame === 'function') {
            requestAnimationFrame(function() {
                positionToggleThumb(document.getElementById('bmapToggleGroup'), true);
                refreshBmapNavArrows();
            });
        } else {
            positionToggleThumb(document.getElementById('bmapToggleGroup'), true);
            refreshBmapNavArrows();
        }
        setTimeout(refreshBmapNavArrows, 280);
    }

    var tmapAllTaxNames = [
        <g:each in="${taxNameMasters}" var="tn" status="tnIdx">
        { id: '${tn.id}', label: '${tn.label?.encodeAsJavaScript()}', hint: '${(tn.description ?: "").encodeAsJavaScript()}', mappedTypeId: '${primaryTypeIdByNameId?.get(tn.id) ?: ""}', taxCategory: '${tn.taxCategory ?: "GST"}' }${tnIdx < (taxNameMasters.size() - 1) ? ',' : ''}
        </g:each>
    ];
    var tmapMappedItems = [
        <g:each in="${taxTypeMappings}" var="ttm" status="ttmIdx">
        { id: '${ttm.taxNameId}', typeId: '${ttm.taxTypeId ?: ""}', label: '${ttm.taxNameLabel?.encodeAsJavaScript()}', hint: '${(ttm.taxNameDesc ?: "").encodeAsJavaScript()}', taxCategory: '${ttm.taxCategory ?: "GST"}' }${ttmIdx < (taxTypeMappings.size() - 1) ? ',' : ''}
        </g:each>
    ];
    var tmapMode = 'new';
    var tmapSelectedTypeId = '${taxTypeMasters ? taxTypeMasters[0]?.id : ""}';
    var tmapSelectedNameIds = {};
    var tmapUnmapNameIds = {};
    var tmapRenderTimer = null;

    function getTmapExistList(typeId) {
        if (!typeId) return [];
        return tmapMappedItems.filter(function(n) { return String(n.typeId) === String(typeId); });
    }

    function getTmapNewList(typeId) {
        if (!typeId) return tmapAllTaxNames;
        var existList = getTmapExistList(typeId);
        var existIds = {};
        for (var i = 0; i < existList.length; i++) {
            existIds[String(existList[i].id)] = true;
        }
        return tmapAllTaxNames.filter(function(n) { return !existIds[String(n.id)]; });
    }

    function updateTmapCounts() {
        var newCntEl = document.getElementById('tmapTabNewCount');
        var existCntEl = document.getElementById('tmapTabExistCount');
        var newLen = getTmapNewList(tmapSelectedTypeId).length;
        var existLen = getTmapExistList(tmapSelectedTypeId).length;
        if (newCntEl) newCntEl.textContent = String(newLen);
        if (existCntEl) existCntEl.textContent = String(existLen);
        positionToggleThumb(document.getElementById('tmapToggleGroup'), true);
    }

    function syncTmapHiddenNames() {
        var ids = [];
        var src = (tmapMode === 'exist') ? tmapUnmapNameIds : tmapSelectedNameIds;
        for (var k in src) {
            if (src[k]) ids.push(k);
        }
        var inp = document.getElementById('tmapNameIdsInput');
        if (inp) inp.value = ids.join(',');
    }

    var tmapTypeSearchEl = document.getElementById('tmapTypeSearchInput');
    var tmapTypeClearEl = document.getElementById('tmapTypeSearchClear');
    var tmapNameSearchEl = document.getElementById('tmapNameSearchInput');
    var tmapNameClearEl = document.getElementById('tmapNameSearchClear');

    function filterTmapTypeCards() {
        var emptyEl = document.getElementById('tmapTypeEmpty');
        var cards = document.querySelectorAll('#tmapTypeCards .bmap-card');
        var q = tmapTypeSearchEl ? tmapTypeSearchEl.value.trim().toLowerCase() : '';
        if (tmapTypeClearEl) tmapTypeClearEl.classList.toggle('show', q.length > 0);
        var visible = 0;
        for (var i = 0; i < cards.length; i++) {
            var lbl = (cards[i].getAttribute('data-label') || '').toLowerCase();
            var match = matchesSearchQuery(lbl, q);
            cards[i].style.display = match ? '' : 'none';
            if (match) visible++;
        }
        if (emptyEl) emptyEl.style.display = (cards.length > 0 && visible === 0) ? 'inline-block' : 'none';
        var grid = document.getElementById('tmapTypeCards');
        if (grid) grid.scrollLeft = 0;
        refreshTmapNavArrows();
    }

    if (tmapTypeSearchEl) tmapTypeSearchEl.addEventListener('input', filterTmapTypeCards);
    if (tmapTypeClearEl) {
        tmapTypeClearEl.addEventListener('click', function() {
            if (tmapTypeSearchEl) tmapTypeSearchEl.value = '';
            filterTmapTypeCards();
            if (tmapTypeSearchEl) tmapTypeSearchEl.focus();
        });
    }
    if (tmapNameSearchEl) {
        tmapNameSearchEl.addEventListener('input', function() { renderTmapNameCards(false); });
    }
    if (tmapNameClearEl) {
        tmapNameClearEl.addEventListener('click', function() {
            if (tmapNameSearchEl) tmapNameSearchEl.value = '';
            renderTmapNameCards(false);
            if (tmapNameSearchEl) tmapNameSearchEl.focus();
        });
    }

    function renderTmapNameCards(animate) {
        var wrap = document.getElementById('tmapNameCards');
        if (!wrap) return;
        var doRender = function() {
            wrap.innerHTML = '';
            var baseList = (tmapMode === 'exist')
                ? getTmapExistList(tmapSelectedTypeId)
                : getTmapNewList(tmapSelectedTypeId);

            var q = tmapNameSearchEl ? tmapNameSearchEl.value.trim().toLowerCase() : '';
            if (tmapNameClearEl) tmapNameClearEl.classList.toggle('show', q.length > 0);

            var list = q
                ? baseList.filter(function(n) { return matchesSearchQuery(n.label || '', q); })
                : baseList;

            if (!list.length) {
                var emptySpan = document.createElement('span');
                emptySpan.className = 'bmap-hint';
                emptySpan.textContent = !tmapSelectedTypeId
                    ? 'No Tax Types Available'
                    : (q ? 'No matching tax name' : (tmapMode === 'exist' ? 'No Tax Names mapped to this Tax Type yet' : 'No unmapped Tax Names available'));
                wrap.appendChild(emptySpan);
                syncTmapHiddenNames();
                wrap.scrollTop = 0;
                refreshTmapNavArrows();
                return;
            }

            for (var i = 0; i < list.length; i++) {
                (function(item, idx) {
                    var btn = document.createElement('button');
                    btn.type = 'button';
                    btn.title = item.label || '';
                    var isActive = (tmapMode === 'exist') ? !tmapUnmapNameIds[item.id] : !!tmapSelectedNameIds[item.id];
                    var isUnmap = (tmapMode === 'exist') && !!tmapUnmapNameIds[item.id];
                    btn.className = 'bmap-card' + (isActive ? ' active' : '') + (isUnmap ? ' is-unmap' : '');
                    btn.style.animationDelay = Math.min(idx * 22, 160) + 'ms';

                    var iconWrap = document.createElement('span');
                    iconWrap.className = 'bmap-card-icon';
                    var ic = document.createElement('i');
                    ic.className = isUnmap ? 'bi bi-x-circle' : (isActive ? 'bi bi-check-lg' : 'bi bi-receipt');
                    iconWrap.appendChild(ic);
                    btn.appendChild(iconWrap);

                    var textWrap = document.createElement('span');
                    textWrap.className = 'tmap-card-text';
                    var titleSp = document.createElement('span');
                    titleSp.className = 'tmap-card-title';
                    titleSp.textContent = item.label;
                    textWrap.appendChild(titleSp);
                    if (item.hint) {
                        var subSp = document.createElement('span');
                        subSp.className = 'tmap-card-sub';
                        subSp.textContent = item.hint;
                        textWrap.appendChild(subSp);
                    }
                    btn.appendChild(textWrap);

                    btn.addEventListener('click', function() {
                        var nowActive, nowUnmap;
                        if (tmapMode === 'exist') {
                            tmapUnmapNameIds[item.id] = !tmapUnmapNameIds[item.id];
                            nowUnmap = !!tmapUnmapNameIds[item.id];
                            nowActive = !nowUnmap;
                        } else {
                            tmapSelectedNameIds[item.id] = !tmapSelectedNameIds[item.id];
                            nowActive = !!tmapSelectedNameIds[item.id];
                            nowUnmap = false;
                        }
                        btn.classList.toggle('active', nowActive);
                        btn.classList.toggle('is-unmap', nowUnmap);
                        ic.className = nowUnmap ? 'bi bi-x-circle' : (nowActive ? 'bi bi-check-lg' : 'bi bi-receipt');
                        syncTmapHiddenNames();
                    });

                    wrap.appendChild(btn);
                })(list[i], i);
            }
            syncTmapHiddenNames();
            wrap.scrollTop = 0;
            refreshTmapNavArrows();
        };

        if (animate) {
            if (tmapRenderTimer) clearTimeout(tmapRenderTimer);
            wrap.classList.remove('is-entering');
            wrap.classList.add('is-leaving');
            tmapRenderTimer = setTimeout(function() {
                doRender();
                wrap.classList.add('is-entering');
                wrap.offsetHeight;
                wrap.classList.remove('is-leaving');
            }, 125);
        } else {
            wrap.classList.remove('is-entering');
            doRender();
        }
    }

    function setTmapMode(mode) {
        tmapMode = (mode === 'exist') ? 'exist' : 'new';
        var inpMode = document.getElementById('tmapModeInput');
        if (inpMode) inpMode.value = tmapMode;
        var tabNew = document.getElementById('tmapTabNew');
        var tabExist = document.getElementById('tmapTabExist');
        var isExist = (tmapMode === 'exist');
        if (tabNew) tabNew.classList.toggle('active', !isExist);
        if (tabExist) tabExist.classList.toggle('active', isExist);
        positionToggleThumb(document.getElementById('tmapToggleGroup'), false);
        tmapSelectedNameIds = {};
        tmapUnmapNameIds = {};
        renderTmapNameCards(true);
    }

    function selectTmapType(typeId) {
        tmapSelectedTypeId = typeId;
        var inp = document.getElementById('tmapTypeIdInput');
        if (inp) inp.value = typeId;
        var cards = document.querySelectorAll('#tmapTypeCards .bmap-card');
        for (var i = 0; i < cards.length; i++) {
            cards[i].classList.toggle('active', cards[i].getAttribute('data-tax-type-id') === String(typeId));
        }
        tmapSelectedNameIds = {};
        tmapUnmapNameIds = {};
        updateTmapCounts();
        renderTmapNameCards(false);
    }

    function refreshTmapNavArrows() {
        var runSync = function() {
            updateBmapCarouselState('tmapTypeCards', 'tmapTypePrevBtn', 'tmapTypeNextBtn');
        };
        if (typeof requestAnimationFrame === 'function') {
            requestAnimationFrame(runSync);
        } else {
            runSync();
        }
    }

    wireBmapCarousel('tmapTypeCards', 'tmapTypePrevBtn', 'tmapTypeNextBtn');

    var tmapFormEl = document.getElementById('tmapForm');
    if (tmapFormEl) {
        tmapFormEl.addEventListener('submit', function(e) {
            syncTmapHiddenNames();
            var typeVal = ((document.getElementById('tmapTypeIdInput') || {}).value || '').trim();
            var namesVal = ((document.getElementById('tmapNameIdsInput') || {}).value || '').trim();
            if (!typeVal) {
                e.preventDefault();
                if (typeof showCfgErrorToast === 'function') showCfgErrorToast('Please select a Tax Type.');
                return;
            }
            if (!namesVal) {
                e.preventDefault();
                if (typeof showCfgErrorToast === 'function') {
                    showCfgErrorToast(tmapMode === 'exist' ? 'Select at least one Tax Name to unmap.' : 'Select at least one Tax Name.');
                }
            }
        });
    }

    function openEditTaxMapModal(btnEl) {
        if (!btnEl) return;
        var typeId = btnEl.dataset.typeId || btnEl.dataset.taxId || '';
        openTaxMappingModal(typeId, 'exist');
    }

    function openTaxMappingModal(preTypeId, preMode) {
        tmapSelectedNameIds = {};
        tmapUnmapNameIds = {};
        if (tmapTypeSearchEl) tmapTypeSearchEl.value = '';
        if (tmapNameSearchEl) tmapNameSearchEl.value = '';
        filterTmapTypeCards();
        if (preTypeId) {
            tmapSelectedTypeId = String(preTypeId);
        } else if (!tmapSelectedTypeId) {
            var firstType = document.querySelector('#tmapTypeCards .bmap-card[data-tax-type-id]');
            if (firstType) tmapSelectedTypeId = firstType.getAttribute('data-tax-type-id') || '';
        }
        tmapMode = (preMode === 'exist') ? 'exist' : 'new';
        var inpMode = document.getElementById('tmapModeInput');
        if (inpMode) inpMode.value = tmapMode;
        var tabNew = document.getElementById('tmapTabNew');
        var tabExist = document.getElementById('tmapTabExist');
        var isExist = (tmapMode === 'exist');
        if (tabNew) tabNew.classList.toggle('active', !isExist);
        if (tabExist) tabExist.classList.toggle('active', isExist);
        if (tmapSelectedTypeId) {
            var inpType = document.getElementById('tmapTypeIdInput');
            if (inpType) inpType.value = tmapSelectedTypeId;
            var typeCards = document.querySelectorAll('#tmapTypeCards .bmap-card');
            for (var i = 0; i < typeCards.length; i++) {
                var isMatch = typeCards[i].getAttribute('data-tax-type-id') === String(tmapSelectedTypeId);
                typeCards[i].classList.toggle('active', isMatch);
                if (isMatch && typeof typeCards[i].scrollIntoView === 'function') {
                    typeCards[i].scrollIntoView({ behavior: 'auto', inline: 'nearest', block: 'nearest' });
                }
            }
        }
        updateTmapCounts();
        renderTmapNameCards(false);
        toggleCfgModal('taxMappingModal', true);
        if (typeof requestAnimationFrame === 'function') {
            requestAnimationFrame(function() {
                positionToggleThumb(document.getElementById('tmapToggleGroup'), true);
                refreshTmapNavArrows();
            });
        } else {
            positionToggleThumb(document.getElementById('tmapToggleGroup'), true);
            refreshTmapNavArrows();
        }
        setTimeout(refreshTmapNavArrows, 280);
    }

    function openEditJobRoutingModal(btnEl) {
        if (!btnEl) return;
        var bId = btnEl.dataset.bizId || selectedRoutingBizId || '';
        var jId = btnEl.dataset.jobId || selectedRoutingJobId || '';
        if (bId) selectedRoutingBizId = String(bId);
        if (jId) selectedRoutingJobId = String(jId);
        openBusinessRoutingModal(bId, jId);
    }

    function openBusinessRoutingModal(overrideBizId, overrideJobId) {
        var activeSec = (typeof currentCfgSection !== 'undefined' && currentCfgSection) ? currentCfgSection : '${activeSection}';
        if (activeSec !== 'job') return false;

        var hasOverride = !!(overrideBizId && overrideJobId);
        var selBizId = overrideBizId ? String(overrideBizId) : ((typeof selectedRoutingBizId !== 'undefined') ? String(selectedRoutingBizId || '') : '${selectedBiz?.id ?: ""}');
        var selJobId = overrideJobId ? String(overrideJobId) : ((typeof selectedRoutingJobId !== 'undefined') ? String(selectedRoutingJobId || '') : '${selectedJob?.id ?: ""}');
        var preJob = findRouteJobById(selJobId, selBizId);
        var isJobMappedToBiz = hasOverride || (typeof bmapMappedJobs !== 'undefined' && bmapMappedJobs.some(function(m) {
            return String(m.id) === selJobId && String(m.bizId) === selBizId;
        })) || (preJob && preJob.bizId && String(preJob.bizId) === selBizId);
        if (!selBizId || !selJobId || !preJob || !isJobMappedToBiz) {
            if (typeof showCfgErrorToast === 'function') {
                showCfgErrorToast('Please select the Job Name');
            }
            return false;
        }

        var bizSel = document.getElementById('routeBizSelect');
        var jobSel = document.getElementById('routeJobSelect');
        var bizHid = document.getElementById('routeBizIdHidden');
        var jobHid = document.getElementById('routeJobIdHidden');
        var secInp = document.getElementById('routeSectionInput');
        if (secInp) secInp.value = activeSec;

        var preBizId = selBizId;
        if (bizHid) bizHid.value = preBizId;
        if (jobHid) jobHid.value = String(preJob.id);

        if (bizSel) {
            bizSel.value = preBizId;
            bizSel.disabled = true;
            refreshEosSelect(bizSel);
        }
        populateRouteJobOptions(preBizId, preJob.id);
        if (jobSel) {
            if (!jobSel.value || String(jobSel.value) !== String(preJob.id)) {
                var extraOpt = document.createElement('option');
                extraOpt.value = preJob.id;
                extraOpt.textContent = preJob.label || '';
                extraOpt.selected = true;
                jobSel.appendChild(extraOpt);
            }
            jobSel.disabled = true;
            refreshEosSelect(jobSel);
        }
        applyJobRatesToRoutingForm(preJob, false, preBizId);
        toggleCfgModal('businessRoutingModal', true);
        return true;
    }

    if (${((params.openRouting == 'true' || activeTab == 'routing') && activeSection == 'job') ? 'true' : 'false'}) {
        openBusinessRoutingModal();
        if (window.history && typeof window.history.replaceState === 'function' && window.location.search.indexOf('openRouting=true') !== -1) {
            try {
                var cleanUrl = new URL(window.location.href);
                cleanUrl.searchParams.delete('openRouting');
                window.history.replaceState(window.history.state, '', cleanUrl.pathname + cleanUrl.search);
            } catch (ignored) {}
        }
    }

    var trExistingRoutes = [
        <g:each in="${taxJobMappings}" var="tjm" status="rIdx">
        { id: '${tjm.id}', taxId: '${tjm.taxName?.id ?: ""}', typeId: '${primaryTypeIdByNameId?.get(tjm.taxName?.id) ?: tjm.taxName?.id ?: ""}', bizId: '${tjm.businessType?.id ?: ""}', jobId: '${tjm.jobName?.id ?: ""}', pct: ${tjm.taxPercent != null ? tjm.taxPercent : 0} }${rIdx < (taxJobMappings.size() - 1) ? ',' : ''}
        </g:each>
    ];
    var trDefaultBizId = '${selectedBiz?.id ?: (businessTypes ? businessTypes[0]?.id : "")}';
    var trSelectedBizId = trDefaultBizId;
    var trSelectedPairKeys = {};
    var trBizSearchEl = document.getElementById('trBizSearchInput');
    var trBizClearEl = document.getElementById('trBizSearchClear');

    function findTrTaxLabel(taxId) {
        for (var i = 0; i < tmapAllTaxNames.length; i++) {
            if (String(tmapAllTaxNames[i].id) === String(taxId)) return tmapAllTaxNames[i].label || '';
        }
        return '';
    }

    function findTrTaxTypeLabel(typeId) {
        var row = document.querySelector('#taxMasterList .tax-select-row[data-tax-id="' + typeId + '"]');
        if (row) {
            var lblEl = row.querySelector('div > div > div');
            if (lblEl) return (lblEl.textContent || '').trim();
        }
        return selectedTaxMasterName || '';
    }

    function findExistingTrPct(taxId, bizId, jobId) {
        if (!taxId || !bizId || !jobId) return null;
        for (var i = 0; i < trExistingRoutes.length; i++) {
            var er = trExistingRoutes[i];
            if (String(er.taxId) === String(taxId) && String(er.bizId) === String(bizId) && String(er.jobId) === String(jobId)) {
                return er.pct;
            }
        }
        return null;
    }

    function countSelectedJobsByBiz() {
        var counts = {};
        for (var k in trSelectedPairKeys) {
            if (!trSelectedPairKeys[k]) continue;
            var idx = k.indexOf(':');
            if (idx > 0) {
                var bId = k.substring(0, idx);
                counts[bId] = (counts[bId] || 0) + 1;
            }
        }
        return counts;
    }

    function syncTrBizCardStates() {
        var counts = countSelectedJobsByBiz();
        var cards = document.querySelectorAll('#trBizCards .bmap-card');
        var bizIds = [];
        for (var i = 0; i < cards.length; i++) {
            var bId = cards[i].getAttribute('data-biz-id') || '';
            cards[i].classList.toggle('active', bId === String(trSelectedBizId));
            var cnt = counts[bId] || 0;
            var badge = cards[i].querySelector('.tr-biz-cnt');
            if (badge) {
                badge.textContent = cnt > 0 ? String(cnt) : '';
                badge.style.display = cnt > 0 ? 'inline-block' : 'none';
            }
            if (cnt > 0 && bId) bizIds.push(bId);
        }
        if (!bizIds.length && trSelectedBizId) bizIds.push(String(trSelectedBizId));
        var bizInp = document.getElementById('trBizIdInput');
        if (bizInp) bizInp.value = bizIds.join(',');
    }

    function filterTrBizCards() {
        var emptyEl = document.getElementById('trBizEmpty');
        var cards = document.querySelectorAll('#trBizCards .bmap-card');
        var q = trBizSearchEl ? trBizSearchEl.value.trim().toLowerCase() : '';
        if (trBizClearEl) trBizClearEl.classList.toggle('show', q.length > 0);
        var visible = 0;
        for (var i = 0; i < cards.length; i++) {
            var lbl = (cards[i].getAttribute('data-label') || '').toLowerCase();
            var match = matchesSearchQuery(lbl, q);
            cards[i].style.display = match ? '' : 'none';
            if (match) visible++;
        }
        if (emptyEl) emptyEl.style.display = (cards.length > 0 && visible === 0) ? 'inline-block' : 'none';
        var grid = document.getElementById('trBizCards');
        if (grid) grid.scrollLeft = 0;
        updateBmapCarouselState('trBizCards', 'trBizPrevBtn', 'trBizNextBtn');
    }

    if (trBizSearchEl) trBizSearchEl.addEventListener('input', filterTrBizCards);
    if (trBizClearEl) {
        trBizClearEl.addEventListener('click', function() {
            if (trBizSearchEl) trBizSearchEl.value = '';
            filterTrBizCards();
            if (trBizSearchEl) trBizSearchEl.focus();
        });
    }
    wireBmapCarousel('trBizCards', 'trBizPrevBtn', 'trBizNextBtn');

    function syncTrHiddenJobs() {
        var pairList = [];
        var jobIds = [];
        var seenJob = {};
        for (var k in trSelectedPairKeys) {
            if (!trSelectedPairKeys[k]) continue;
            var parts = k.split(':');
            if (parts.length !== 2) continue;
            pairList.push(k);
            if (!seenJob[parts[1]]) {
                seenJob[parts[1]] = true;
                jobIds.push(parts[1]);
            }
        }
        var pairsInp = document.getElementById('trRoutePairsInput');
        var jobsInp = document.getElementById('trJobIdsInput');
        var cntEl = document.getElementById('trJobSelCount');
        if (pairsInp) pairsInp.value = pairList.join(',');
        if (jobsInp) jobsInp.value = jobIds.join(',');
        if (cntEl) cntEl.textContent = pairList.length > 0 ? (pairList.length + ' selected') : '';
        syncTrBizCardStates();
    }

    function selectTrBiz(bizId) {
        var bKey = String(bizId || '');
        if (!bKey) return;
        trSelectedBizId = bKey;
        syncTrBizCardStates();
        renderTrJobCards();
    }

    function renderTrJobCards() {
        var wrap = document.getElementById('trJobCards');
        if (!wrap) return;
        wrap.innerHTML = '';
        var jobs = trSelectedBizId
            ? bmapMappedJobs.filter(function(j) { return String(j.bizId) === String(trSelectedBizId); })
            : [];
        if (!jobs.length) {
            var emptySpan = document.createElement('span');
            emptySpan.className = 'bmap-hint';
            emptySpan.textContent = trSelectedBizId ? 'No job names mapped to this Business Type' : 'Select a Business Type first';
            wrap.appendChild(emptySpan);
            syncTrHiddenJobs();
            return;
        }
        var curTaxId = ((document.getElementById('trTaxNameIdHidden') || {}).value || '').trim();
        for (var i = 0; i < jobs.length; i++) {
            (function(item) {
                var pairKey = String(item.bizId) + ':' + String(item.id);
                var btn = document.createElement('button');
                btn.type = 'button';
                var isActive = !!trSelectedPairKeys[pairKey];
                btn.className = 'bmap-card' + (isActive ? ' active' : '');
                var iconWrap = document.createElement('span');
                iconWrap.className = 'bmap-card-icon';
                var ic = document.createElement('i');
                ic.className = isActive ? 'bi bi-check-lg' : 'bi bi-card-checklist';
                iconWrap.appendChild(ic);
                btn.appendChild(iconWrap);
                var sp = document.createElement('span');
                sp.textContent = item.label;
                btn.appendChild(sp);
                var existingPct = findExistingTrPct(curTaxId, item.bizId, item.id);
                if (existingPct !== null && existingPct !== undefined) {
                    var pctChip = document.createElement('span');
                    pctChip.className = 'tr-job-existing';
                    pctChip.textContent = String(existingPct).replace(/\.00$/, '') + '%';
                    btn.appendChild(pctChip);
                }
                btn.addEventListener('click', function() {
                    trSelectedPairKeys[pairKey] = !trSelectedPairKeys[pairKey];
                    var nowActive = !!trSelectedPairKeys[pairKey];
                    btn.classList.toggle('active', nowActive);
                    ic.className = nowActive ? 'bi bi-check-lg' : 'bi bi-card-checklist';
                    syncTrHiddenJobs();
                });
                wrap.appendChild(btn);
            })(jobs[i]);
        }
        syncTrHiddenJobs();
    }

    var trFormEl = document.getElementById('taxRoutingForm');
    if (trFormEl) {
        trFormEl.addEventListener('submit', function(e) {
            syncTrHiddenJobs();
            var taxId = ((document.getElementById('trTaxNameIdHidden') || {}).value || '').trim();
            var bizIds = ((document.getElementById('trBizIdInput') || {}).value || '').trim();
            var pairIds = ((document.getElementById('trRoutePairsInput') || {}).value || '').trim();
            if (!taxId) {
                e.preventDefault();
                if (typeof showCfgErrorToast === 'function') showCfgErrorToast('Please select the Tax Name');
                return;
            }
            if (!bizIds) {
                e.preventDefault();
                if (typeof showCfgErrorToast === 'function') showCfgErrorToast('Please select a Business Type.');
                return;
            }
            if (!pairIds) {
                e.preventDefault();
                if (typeof showCfgErrorToast === 'function') showCfgErrorToast('Select at least one Job Name.');
            }
        });
    }

    function openEditTaxRoutingModal(btnEl) {
        if (!btnEl) return;
        openTaxRoutingModal(btnEl.dataset.typeId, btnEl.dataset.taxId, btnEl.dataset.bizId, btnEl.dataset.jobId, btnEl.dataset.pct);
    }

    function openTaxRoutingModal(preTypeId, preTaxId, preBizId, preJobId, prePct) {
        var tTypeId = String(preTypeId || selectedTaxMasterId || '');
        var tTaxId = String(preTaxId || selectedTaxNameId || '');
        if (!tTypeId || !tTaxId) {
            if (typeof showCfgErrorToast === 'function') {
                showCfgErrorToast('Please select the Tax Name');
            }
            return false;
        }
        selectedTaxMasterId = tTypeId;
        selectedTaxNameId = tTaxId;

        var typeLbl = findTrTaxTypeLabel(tTypeId);
        var nameLbl = findTrTaxLabel(tTaxId) || selectedTaxNameLabel || '';
        var typeHid = document.getElementById('trTaxTypeIdHidden');
        var nameHid = document.getElementById('trTaxNameIdHidden');
        var typeDisp = document.getElementById('trTaxTypeDisplay');
        var nameDisp = document.getElementById('trTaxNameDisplay');
        if (typeHid) typeHid.value = tTypeId;
        if (nameHid) nameHid.value = tTaxId;
        if (typeDisp) typeDisp.value = typeLbl;
        if (nameDisp) nameDisp.value = nameLbl;

        if (trBizSearchEl) trBizSearchEl.value = '';
        filterTrBizCards();

        trSelectedPairKeys = {};
        var initialPct = null;

        if (preBizId) {
            trSelectedBizId = String(preBizId);
            if (preJobId) {
                trSelectedPairKeys[trSelectedBizId + ':' + String(preJobId)] = true;
            }
            if (prePct !== undefined && prePct !== '') initialPct = prePct;
        } else {
            if (trDefaultBizId) {
                trSelectedBizId = String(trDefaultBizId);
            } else {
                var firstBizCard = document.querySelector('#trBizCards .bmap-card[data-biz-id]');
                trSelectedBizId = firstBizCard ? (firstBizCard.getAttribute('data-biz-id') || '') : '';
            }
        }

        syncTrBizCardStates();
        var bizCards = document.querySelectorAll('#trBizCards .bmap-card');
        for (var i = 0; i < bizCards.length; i++) {
            var bId = bizCards[i].getAttribute('data-biz-id') || '';
            if (bId === String(trSelectedBizId) && typeof bizCards[i].scrollIntoView === 'function') {
                bizCards[i].scrollIntoView({ behavior: 'auto', inline: 'nearest', block: 'nearest' });
                break;
            }
        }
        var pctInp = document.getElementById('trTaxPctInput');
        if (pctInp) pctInp.value = (initialPct !== null && initialPct !== undefined) ? initialPct : '0';
        renderTrJobCards();
        toggleCfgModal('taxRoutingModal', true, 'trTaxPctInput');
        if (typeof requestAnimationFrame === 'function') {
            requestAnimationFrame(function() {
                updateBmapCarouselState('trBizCards', 'trBizPrevBtn', 'trBizNextBtn');
            });
        }
        return true;
    }

    function selectCfgTopTab(btnEl, label) {
        if (label === 'Routing' && currentCfgSection !== 'job' && currentCfgSection !== 'party' && currentCfgSection !== 'gst') {
            return;
        }
        if (currentCfgSection === 'gst') {
            if (label === 'Business Master') {
                openTaxMasterModal();
            } else if (label === 'Mapping') {
                openTaxMappingModal();
            } else if (label === 'Routing') {
                openTaxRoutingModal();
            }
            return;
        }
        if (label === 'Routing' && currentCfgSection === 'job') {
            if (!openBusinessRoutingModal()) {
                return;
            }
            var rBtns = document.querySelectorAll('.cfg-top-btn');
            for (var r = 0; r < rBtns.length; r++) rBtns[r].classList.remove('active');
            if (btnEl) btnEl.classList.add('active');
            return;
        }
        if (label === 'Routing' && currentCfgSection === 'party') {
            if (!openPartyRouterModal()) {
                return;
            }
            var prBtns = document.querySelectorAll('.cfg-top-btn');
            for (var pr = 0; pr < prBtns.length; pr++) prBtns[pr].classList.remove('active');
            if (btnEl) btnEl.classList.add('active');
            return;
        }
        var btns = document.querySelectorAll('.cfg-top-btn');
        for (var i = 0; i < btns.length; i++) {
            btns[i].classList.remove('active');
        }
        if (btnEl) btnEl.classList.add('active');
        if (label === 'Business Master') {
            var targetPrimary = currentPrimaryTab || 'master';
            var masterPane = document.getElementById('cfgViewMaster');
            var wasOnOtherView = (targetPrimary === 'master' && masterPane && !masterPane.classList.contains('active'));
            switchCfgView(targetPrimary);
            if (wasOnOtherView) pushCfgHistory(currentCfgSection, targetPrimary);
            if (currentCfgSection === 'job') openBusinessMasterModal();
            else if (currentCfgSection === 'party') { resetPartyForm(); openPartyMasterModal(); }
        } else if (label === 'Mapping') {
            if (currentCfgSection === 'party') {
                openPartyMappingModal();
            } else {
                openBusinessMappingModal();
            }
        } else if (label === 'Routing') {
            if (currentCfgSection === 'party') {
                openPartyRouterModal();
            }
        } else if (label === 'Party') {
            switchCfgView('party');
            pushCfgHistory(currentCfgSection, 'party');
        } else if (label === 'Price') {
            switchCfgView('price');
            pushCfgHistory(currentCfgSection, 'price');
        }
    }

    function openPartyMappingModal() {
        selectedPmapBizName = '';
        var firstBiz = document.querySelector('.pmap-biz-pill');
        if (firstBiz) selectPmapBiz(firstBiz, '');
        toggleCfgModal('partyMappingModal', true);
        refreshPmapJobs();
        if (typeof positionToggleThumb === 'function') {
            requestAnimationFrame(function() {
                positionToggleThumb(document.getElementById('pmapToggleGroup'), true);
            });
        }
    }

    function closePartyMappingModal() {
        toggleCfgModal('partyMappingModal', false);
    }

    function filterPmapPills(selector, query) {
        var q = (query || '').toLowerCase().trim();
        var items = document.querySelectorAll(selector);
        for (var i = 0; i < items.length; i++) {
            var lbl = items[i].getAttribute('data-label') || '';
            items[i].style.display = matchesSearchQuery(lbl, q) ? '' : 'none';
        }
    }

    var selectedPmapBizName = '';

    function selectPmapBiz(btn, bizName) {
        selectedPmapBizName = (bizName || '').toLowerCase();
        var pills = document.querySelectorAll('.pmap-biz-pill');
        for (var i = 0; i < pills.length; i++) {
            pills[i].style.background = '#ffffff';
            pills[i].style.color = 'var(--slate-800)';
            pills[i].style.borderColor = '#cbd5e1';
            var ic = pills[i].querySelector('i');
            if (ic) ic.style.color = '#165bc9';
        }
        if (btn) {
            btn.style.background = '#165bc9';
            btn.style.color = '#ffffff';
            btn.style.borderColor = '#165bc9';
            var bic = btn.querySelector('i');
            if (bic) bic.style.color = '#ffffff';
        }
        refreshPmapJobs();
    }

    function selectPmapParty(btn, partyId) {
        var pills = document.querySelectorAll('.pmap-party-pill');
        for (var i = 0; i < pills.length; i++) {
            pills[i].style.background = '#ffffff';
            pills[i].style.color = 'var(--slate-800)';
            pills[i].style.borderColor = '#cbd5e1';
        }
        if (btn) {
            btn.style.background = '#165bc9';
            btn.style.color = '#ffffff';
            btn.style.borderColor = '#165bc9';
        }
        document.getElementById('pmapPartyId').value = partyId;
        refreshPmapJobs();
    }

    function setPmapMode(mode, pillEl) {
        document.getElementById('pmapModeInput').value = mode;
        var pills = document.querySelectorAll('#pmapToggleGroup .cfg-toggle-pill');
        for (var i = 0; i < pills.length; i++) pills[i].classList.remove('active');
        if (pillEl) pillEl.classList.add('active');
        if (typeof positionToggleThumb === 'function') {
            positionToggleThumb(document.getElementById('pmapToggleGroup'), false);
        }
        refreshPmapJobs();
    }

    function refreshPmapJobs() {
        var partyId = document.getElementById('pmapPartyId').value;
        var isExist = document.getElementById('pmapModeInput').value === 'exist';
        var emptyEl = document.getElementById('pmapJobEmpty');
        var listEl = document.getElementById('pmapJobPills');
        if (emptyEl) emptyEl.style.display = 'none';
        if (listEl) listEl.style.display = 'grid';

        var jobs = document.querySelectorAll('.pmap-job-pill');
        var newCnt = 0, existCnt = 0;
        for (var i = 0; i < jobs.length; i++) {
            var mappedAttr = jobs[i].getAttribute('data-mapped-parties') || '';
            var mapped = mappedAttr ? mappedAttr.split(',') : [];
            var bizAttr = (jobs[i].getAttribute('data-biz-labels') || '').split(',').map(function(s) { return s.trim(); });
            var matchBiz = !selectedPmapBizName || (bizAttr.indexOf(selectedPmapBizName) !== -1);
            var cb = jobs[i].querySelector('input[type="checkbox"]');
            if (!partyId) {
                if (mapped.length > 0) existCnt++; else newCnt++;
                if (isExist) {
                    jobs[i].style.display = (mapped.length > 0 && matchBiz) ? 'inline-flex' : 'none';
                } else {
                    jobs[i].style.display = matchBiz ? 'inline-flex' : 'none';
                }
                if (cb) cb.checked = false;
            } else {
                var isMapped = mapped.indexOf(String(partyId)) !== -1;
                if (isMapped) existCnt++; else newCnt++;
                if (isExist) {
                    jobs[i].style.display = (isMapped && matchBiz) ? 'inline-flex' : 'none';
                    if (cb) cb.checked = isMapped;
                } else {
                    jobs[i].style.display = (!isMapped && matchBiz) ? 'inline-flex' : 'none';
                    if (cb) cb.checked = false;
                }
            }
            if (cb) stylePmapJobPill(cb);
        }
        var cNew = document.getElementById('pmapCountNew');
        var cExist = document.getElementById('pmapCountExist');
        if (cNew) cNew.textContent = newCnt;
        if (cExist) cExist.textContent = existCnt;
    }

    function stylePmapJobPill(cb) {
        var lbl = cb.closest('.pmap-job-pill');
        if (!lbl) return;
        var iconBox = lbl.querySelector('.pmap-job-icon');
        var origIcon = iconBox ? (iconBox.getAttribute('data-icon') || 'bi-card-list') : 'bi-card-list';
        if (cb.checked) {
            lbl.style.background = '#eff6ff';
            lbl.style.borderColor = '#165bc9';
            lbl.style.color = '#1e3a8a';
            if (iconBox) {
                iconBox.style.background = '#165bc9';
                iconBox.style.color = '#ffffff';
                iconBox.innerHTML = '<i class="bi bi-check-lg"></i>';
            }
        } else {
            lbl.style.background = '#ffffff';
            lbl.style.borderColor = '#cbd5e1';
            lbl.style.color = 'var(--slate-800)';
            if (iconBox) {
                iconBox.style.background = '#eff6ff';
                iconBox.style.color = '#165bc9';
                iconBox.innerHTML = '<i class="bi ' + origIcon + '"></i>';
            }
        }
    }

    function togglePartyMsMenu(btn) {
        var wrap = btn.closest('.party-ms-wrap');
        var menu = wrap ? wrap.querySelector('.party-ms-menu') : null;
        if (!menu) return;
        var isOpen = menu.style.display === 'block';
        var allMenus = document.querySelectorAll('.party-ms-menu');
        for (var i = 0; i < allMenus.length; i++) allMenus[i].style.display = 'none';
        menu.style.display = isOpen ? 'none' : 'block';
    }

    function filterPartyMsOptions(inp) {
        var q = (inp.value || '').toLowerCase().trim();
        var menu = inp.closest('.party-ms-menu');
        if (!menu) return;
        var opts = menu.querySelectorAll('.party-ms-opt');
        for (var i = 0; i < opts.length; i++) {
            var nm = opts[i].getAttribute('data-name') || '';
            opts[i].style.display = matchesSearchQuery(nm, q) ? 'flex' : 'none';
        }
    }

    function updatePartyMsLabel(cb) {
        var wrap = cb.closest('.party-ms-wrap');
        if (!wrap) return;
        var cbs = wrap.querySelectorAll('input[type="checkbox"]:checked');
        var names = [];
        for (var i = 0; i < cbs.length; i++) names.push(cbs[i].getAttribute('data-label'));
        var lbl = wrap.querySelector('.party-ms-label');
        if (lbl) lbl.textContent = names.length ? names.join(', ') : '-- Select Parties --';
    }

    document.addEventListener('click', function(e) {
        if (!e.target.closest('.party-ms-wrap')) {
            var allMenus = document.querySelectorAll('.party-ms-menu');
            for (var i = 0; i < allMenus.length; i++) allMenus[i].style.display = 'none';
        }
    });

    var selectedPartyDisplayName = '';

    function applyPartyChildFilters() {
        var pKey = selectedRoutingPartyName || '';
        var pLabel = selectedPartyDisplayName || pKey;
        var mapQ = ((document.getElementById('partyMapSearch') || {}).value || '').trim().toLowerCase();
        var mapRows = document.querySelectorAll('.party-map-row');
        var mapCount = 0;
        for (var j = 0; j < mapRows.length; j++) {
            var pAttr = mapRows[j].getAttribute('data-party') || '';
            var pList = pAttr.split(',').map(function(s) { return s.trim(); });
            var match = !!pKey && pList.indexOf(pKey) !== -1;
            if (match && mapQ) {
                var mTxt = mapRows[j].getAttribute('data-search') || mapRows[j].textContent.toLowerCase();
                match = matchesSearchQuery(mTxt, mapQ);
            }
            mapRows[j].style.display = match ? 'flex' : 'none';
            if (match) mapCount++;
        }
        var mapEmpty = document.getElementById('partyMapEmpty');
        if (mapEmpty) {
            mapEmpty.style.display = mapCount === 0 ? '' : 'none';
            if (!pKey) {
                mapEmpty.textContent = 'Select a party to view mapped jobs.';
            } else {
                mapEmpty.textContent = mapQ
                    ? ('No matching mapped jobs for "' + mapQ + '".')
                    : ('No jobs mapped to ' + pLabel + '.');
            }
        }
        var mapCntEl = document.getElementById('partyMapCount');
        if (mapCntEl) mapCntEl.textContent = mapCount;

        var routeQ = ((document.getElementById('partyRouteSearch') || {}).value || '').trim().toLowerCase();
        var routeRows = document.querySelectorAll('.party-route-row');
        var routeCount = 0;
        for (var k = 0; k < routeRows.length; k++) {
            var rAttr = routeRows[k].getAttribute('data-party') || '';
            var rList = rAttr.split(',').map(function(s) { return s.trim(); });
            var rMatch = !!pKey && rList.indexOf(pKey) !== -1;
            if (rMatch && routeQ) {
                var rTxt = routeRows[k].getAttribute('data-search') || routeRows[k].textContent.toLowerCase();
                rMatch = matchesSearchQuery(rTxt, routeQ);
            }
            routeRows[k].style.display = rMatch ? 'flex' : 'none';
            if (rMatch) routeCount++;
        }
        var routeEmpty = document.getElementById('partyRouteEmpty');
        if (routeEmpty) {
            routeEmpty.style.display = routeCount === 0 ? '' : 'none';
            if (!pKey) {
                routeEmpty.textContent = 'Select a party to view routing.';
            } else {
                routeEmpty.textContent = routeQ
                    ? ('No matching routing entries for "' + routeQ + '".')
                    : ('No routing entries for ' + pLabel + '.');
            }
        }
        var routeCntEl = document.getElementById('partyRouteCount');
        if (routeCntEl) routeCntEl.textContent = routeCount;
    }

    var partyMapSearchEl = document.getElementById('partyMapSearch');
    if (partyMapSearchEl) partyMapSearchEl.addEventListener('input', applyPartyChildFilters);
    var partyRouteSearchEl = document.getElementById('partyRouteSearch');
    if (partyRouteSearchEl) partyRouteSearchEl.addEventListener('input', applyPartyChildFilters);

    function selectPartyRow(rowEl, partyName) {
        var all = document.querySelectorAll('.party-select-row');
        for (var i = 0; i < all.length; i++) all[i].style.borderColor = '';
        if (rowEl) rowEl.style.borderColor = '#165bc9';

        selectedPartyDisplayName = partyName || '';
        selectedRoutingPartyName = (partyName || '').toLowerCase();
        selectedRoutingJobId = '';
        selectedPartyJobData = null;

        var mapRows = document.querySelectorAll('.party-map-row');
        for (var j = 0; j < mapRows.length; j++) mapRows[j].style.borderColor = '';
        var routeRows = document.querySelectorAll('.party-route-row');
        for (var k = 0; k < routeRows.length; k++) routeRows[k].style.borderColor = '';
        var mapSubEl = document.getElementById('partyMapSub');
        if (mapSubEl) mapSubEl.textContent = partyName;
        var routeSubEl = document.getElementById('partyRouteSub');
        if (routeSubEl) routeSubEl.textContent = partyName;
        applyPartyChildFilters();
    }

    var selectedPartyJobData = null;

    function selectPartyJobRow(rowEl, jobId) {
        var all = document.querySelectorAll('.party-map-row, .party-route-row');
        for (var i = 0; i < all.length; i++) all[i].style.borderColor = '';
        if (rowEl) rowEl.style.borderColor = '#165bc9';
        selectedRoutingJobId = jobId ? String(jobId) : '';
        selectedPartyJobData = rowEl ? {
            jobId: jobId,
            bizLabel: rowEl.getAttribute('data-biz-label') || '',
            jobLabel: rowEl.getAttribute('data-job-label') || '',
            serviceRate: rowEl.getAttribute('data-service-rate') || '0',
            gstApplied: rowEl.getAttribute('data-gst-applied') === 'true'
        } : null;
    }

    function openPartyRouterModal() {
        if (!selectedPartyJobData || !selectedPartyJobData.jobId) {
            if (typeof showCfgErrorToast === 'function') {
                showCfgErrorToast('Please select the Job Name');
            }
            return false;
        }
        var data = selectedPartyJobData;
        document.getElementById('prJobId').value = data.jobId || '';
        document.getElementById('prPartyName').value = selectedPartyDisplayName || '';
        document.getElementById('prBizType').value = data.bizLabel || '';
        document.getElementById('prJobName').value = data.jobLabel || '';
        document.getElementById('prServiceRate').value = data.serviceRate || '0';
        document.getElementById('prGstApplied').checked = !!data.gstApplied;
        toggleCfgModal('partyRouterModal', true, 'prServiceRate');
        return true;
    }

    function closePartyRouterModal() {
        toggleCfgModal('partyRouterModal', false);
    }

    function openPartyMasterModal() {
        toggleCfgModal('partyMasterModal', true, 'partyName');
    }

    function closePartyMasterModal() {
        toggleCfgModal('partyMasterModal', false);
    }

    function editParty(id, name, contact, mobile, email, gstin, address, mayyamType, lat, lng) {
        selectedRoutingJobId = '';
        selectedRoutingPartyName = (name || '').toLowerCase();
        document.getElementById('partyId').value = id || '';
        document.getElementById('partyType').value = mayyamType || 'OUTSOURCE';
        document.getElementById('partyName').value = name || '';
        document.getElementById('partyContact').value = contact || '';
        document.getElementById('partyMobile').value = mobile || '';
        document.getElementById('partyEmail').value = email || '';
        document.getElementById('partyGstin').value = gstin || '';
        document.getElementById('partyLat').value = lat || '';
        document.getElementById('partyLng').value = lng || '';
        document.getElementById('partyAddress').value = address || '';
        document.getElementById('partySubmitLabel').textContent = 'Update Party';
        openPartyMasterModal();
    }

    function resetPartyForm() {
        document.getElementById('partyId').value = '';
        document.getElementById('partyType').value = 'OUTSOURCE';
        document.getElementById('partyName').value = '';
        document.getElementById('partyContact').value = '';
        document.getElementById('partyMobile').value = '';
        document.getElementById('partyEmail').value = '';
        document.getElementById('partyGstin').value = '';
        document.getElementById('partyLat').value = '';
        document.getElementById('partyLng').value = '';
        document.getElementById('partyAddress').value = '';
        document.getElementById('partySubmitLabel').textContent = 'Save Party';
    }

    var priceOverviewFilter = 'all';
    function setPriceOverviewFilter(flt, btnEl) {
        priceOverviewFilter = flt || 'all';
        var btns = document.querySelectorAll('.price-flt-btn');
        for (var i = 0; i < btns.length; i++) {
            btns[i].classList.remove('primary');
            btns[i].style.background = '#ffffff';
            btns[i].style.color = 'var(--slate-600)';
            btns[i].style.border = '1px solid var(--slate-200)';
        }
        if (btnEl) {
            btnEl.classList.add('primary');
            btnEl.style.background = '';
            btnEl.style.color = '';
            btnEl.style.border = '';
        }
        filterPriceOverview();
    }

    function filterPriceOverview() {
        var inp = document.getElementById('priceOverviewSearch');
        var q = inp ? (inp.value || '').toLowerCase().trim() : '';
        var rows = document.querySelectorAll('#priceOverviewTable tbody tr.price-overview-row');
        var visible = 0;
        for (var i = 0; i < rows.length; i++) {
            var r = rows[i];
            var mode = r.getAttribute('data-mode');
            var gst = r.getAttribute('data-gst');
            var text = r.getAttribute('data-search') || '';
            var matchFlt = (priceOverviewFilter === 'all') ||
                           (priceOverviewFilter === 'insource' && mode === 'insource') ||
                           (priceOverviewFilter === 'outsource' && mode === 'outsource') ||
                           (priceOverviewFilter === 'gst' && gst === 'true');
            var matchSearch = matchesSearchQuery(text, q);
            var show = matchFlt && matchSearch;
            r.style.display = show ? '' : 'none';
            if (show) visible++;
        }
        var emptyEl = document.getElementById('priceOverviewEmptyFilter');
        if (emptyEl) emptyEl.style.display = visible === 0 ? '' : 'none';
    }

    var selectedRoutingJobId = '${selectedJob?.id ?: ''}';
    var selectedRoutingBizId = '${selectedBiz?.id ?: ''}';
    var selectedRoutingPartyName = '';

    var currentCfgSection = '${activeSection}';
    var currentPrimaryTab = '${activeSection == "party" ? "party" : (activeSection == "price" ? "price" : (activeSection == "gst" ? "gst" : "master"))}';

    if (window.history && window.history.replaceState) {
        window.history.replaceState(
            { cfgSection: currentCfgSection, cfgTab: '${activeTab}', url: window.location.pathname + window.location.search },
            '',
            window.location.href
        );
    }

    function applyCfgSectionUi(sectionKey, tabKey, linkEl) {
        currentCfgSection = sectionKey;
        currentPrimaryTab = (sectionKey === 'party') ? 'party' : (sectionKey === 'price' ? 'price' : (sectionKey === 'gst' ? 'gst' : 'master'));
        var resolvedTab = (sectionKey === 'gst') ? 'gst' : tabKey;
        var titleMap = { job: 'Job Details', party: 'Party Details', price: 'Price Details', gst: 'Tax Details' };
        var btnMap = {
            job: '<i class="bi bi-briefcase-fill"></i> Business Master',
            party: '<i class="bi bi-people-fill"></i> Party Master',
            price: '<i class="bi bi-currency-rupee"></i> Price Master',
            gst: '<i class="bi bi-percent"></i> Tax Master'
        };
        var pageTitle = document.getElementById('cfgPageTitle');
        if (pageTitle) pageTitle.textContent = titleMap[sectionKey] || 'Job Details';
        var topBtns = document.getElementById('cfgTopActionsBtns');
        var priceCnt = document.getElementById('cfgPriceRecordCount');
        if (topBtns) topBtns.style.display = (sectionKey === 'price') ? 'none' : '';
        if (priceCnt) priceCnt.style.display = (sectionKey === 'price') ? '' : 'none';
        var primaryBtn = document.getElementById('cfgBtnBusinessMaster');
        if (primaryBtn) primaryBtn.innerHTML = btnMap[sectionKey] || btnMap.job;
        var links = document.querySelectorAll('#cfgSubMenu a');
        for (var i = 0; i < links.length; i++) {
            var isTarget = linkEl ? (links[i] === linkEl) : (links[i].getAttribute('href') || '').indexOf('section=' + sectionKey) !== -1;
            links[i].classList.toggle('active', isTarget);
            links[i].style.color = '';
            links[i].style.fontWeight = '';
        }
        var priceHeading = document.querySelector('#cfgViewPrice .master-panel:nth-child(2) h2');
        if (priceHeading) {
            priceHeading.innerHTML = sectionKey === 'gst'
                ? '<i class="bi bi-percent"></i> 2. Tax Details'
                : '<i class="bi bi-currency-rupee"></i> 2. Price Details';
        }
        var btns = document.querySelectorAll('.cfg-top-btn');
        var activeBtnId = (resolvedTab === 'mapping' || resolvedTab === 'partyMapping')
            ? 'cfgBtnMapping'
            : (resolvedTab === 'routing' ? 'cfgBtnRouting' : 'cfgBtnBusinessMaster');
        for (var j = 0; j < btns.length; j++) {
            btns[j].classList.toggle('active', btns[j].id === activeBtnId);
        }
        switchCfgView(resolvedTab);
    }

    function switchCfgSection(sectionKey, tabKey, linkEl) {
        if (typeof closePartyMasterModal === 'function') closePartyMasterModal();
        if (typeof closePartyMappingModal === 'function') closePartyMappingModal();
        applyCfgSectionUi(sectionKey, tabKey, linkEl);
        if (linkEl) {
            pushCfgHistory(sectionKey, tabKey, linkEl.getAttribute('href'));
        }
        return false;
    }

    window.addEventListener('popstate', function(e) {
        if (typeof closeAllCfgModalsInstant === 'function') closeAllCfgModalsInstant();
        var st = e.state;
        if (st && st.cfgTab) {
            applyCfgSectionUi(st.cfgSection || currentCfgSection || 'job', st.cfgTab, null);
        } else {
            try {
                var sp = new URLSearchParams(window.location.search);
                var sKey = sp.get('section') || currentCfgSection || 'job';
                var tKey = sp.get('tab') || (sKey === 'party' ? 'party' : (sKey === 'price' ? 'price' : (sKey === 'gst' ? 'gst' : 'master')));
                applyCfgSectionUi(sKey, tKey, null);
            } catch (ignored) {}
        }
    });

    document.addEventListener('click', function(e) {
        var link = e.target.closest('#bizMasterList a[href], #jobMasterList a[href]');
        if (!link) return;
        var url = link.getAttribute('href');
        if (!url || url.indexOf('javascript:') === 0) return;
        e.preventDefault();
        var prevBizList = document.getElementById('bizMasterList');
        var prevJobList = document.getElementById('jobMasterList');
        var prevBizScrollTop = prevBizList ? prevBizList.scrollTop : 0;
        var prevJobScrollTop = prevJobList ? prevJobList.scrollTop : 0;
        var prevBizSearchEl = document.getElementById('bizListSearch');
        var prevBizSearch = prevBizSearchEl ? prevBizSearchEl.value : '';
        var isJobClick = !!link.closest('#jobMasterList');
        fetch(url, { cache: 'no-store', headers: { 'X-Requested-With': 'XMLHttpRequest' } })
            .then(function(res) { return res.text(); })
            .then(function(html) {
                var doc = new DOMParser().parseFromString(html, 'text/html');
                var newMaster = doc.getElementById('cfgViewMaster');
                var curMaster = document.getElementById('cfgViewMaster');
                if (newMaster && curMaster) {
                    curMaster.innerHTML = newMaster.innerHTML;
                    wirePanelSearch('bizListSearch', 'bizMasterList');
                    wirePanelSearch('jobListSearch', 'jobMasterList');
                    wirePanelSearch('jobRouteSearch', 'jobRouteList');
                    var newBizSearchEl = document.getElementById('bizListSearch');
                    if (newBizSearchEl && prevBizSearch) {
                        newBizSearchEl.value = prevBizSearch;
                        newBizSearchEl.dispatchEvent(new Event('input', { bubbles: true }));
                    }
                    var newBizList = document.getElementById('bizMasterList');
                    if (newBizList) {
                        newBizList.scrollTop = prevBizScrollTop;
                    }
                    if (isJobClick) {
                        var newJobList = document.getElementById('jobMasterList');
                        if (newJobList) {
                            newJobList.scrollTop = prevJobScrollTop;
                        }
                    }
                }
                var m = url.match(/jobId=(\d+)/);
                var bm = url.match(/bizId=(\d+)/);
                selectedRoutingJobId = m ? m[1] : '';
                if (bm) selectedRoutingBizId = bm[1];
                selectedRoutingPartyName = '';
                pushCfgHistory(currentCfgSection || 'job', 'master', url);
            })
            .catch(function() {
                window.location.href = url;
            });
    });

    var toastTimer = null;
    function showPreviewToast(label) {
        var toast = document.getElementById('previewToast');
        var text = document.getElementById('previewToastText');
        if (!toast || !text) return;
        text.textContent = label + ' \u2014 module coming soon';
        toast.classList.add('show');
        clearTimeout(toastTimer);
        toastTimer = setTimeout(function() { toast.classList.remove('show'); }, 2200);
    }

    function dismissSuccessToast() {
        var el = document.getElementById('successToast');
        if (el) el.classList.add('hide');
    }
    if (document.getElementById('successToast')) {
        setTimeout(dismissSuccessToast, 3500);
    }
    function dismissErrorToast() {
        var el = document.getElementById('errorToast');
        if (el) el.classList.add('hide');
    }
    if (document.getElementById('errorToast')) {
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

    (function protectConfigFormMultiTap() {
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
                        if (!submitBtn.dataset.origHtml) submitBtn.dataset.origHtml = submitBtn.innerHTML;
                        submitBtn.disabled = true;
                        submitBtn.classList.add('is-submitting');
                        submitBtn.innerHTML = '<i class="bi bi-arrow-repeat btn-spin"></i> Saving...';
                    }
                });
            })(postForms[i]);
        }
        window.addEventListener('pagehide', function() {
            closeAllCfgModalsInstant();
        });
        window.addEventListener('pageshow', function() {
            closeAllCfgModalsInstant();
            for (var i = 0; i < postForms.length; i++) {
                var f = postForms[i];
                f.dataset.submitting = '';
                var btn = f.querySelector('button[type="submit"], input[type="submit"]');
                if (btn) {
                    btn.disabled = false;
                    btn.classList.remove('is-submitting');
                    if (btn.dataset.origHtml) btn.innerHTML = btn.dataset.origHtml;
                }
            }
        });
    })();
</script>

<!-- Party Master Modal -->
<div class="cfg-modal-overlay" id="partyMasterModal" role="dialog" aria-modal="true" style="z-index: 9999;">
    <div class="cfg-modal-dialog" style="background:#ffffff; max-width:460px;">
        <div class="approval-card-header">
            <h3 style="margin:0; font-size:15px; font-weight:700;"><i class="bi bi-people-fill"></i> Party Details</h3>
            <button type="button" onclick="closePartyMasterModal()" style="background:none; border:none; color:#ffffff; font-size:20px; cursor:pointer; line-height:1;">&times;</button>
        </div>
        <g:form controller="configuration" action="saveParty" method="POST" style="padding:18px; display:flex; flex-direction:column; gap:10px;">
            <input type="hidden" name="id" id="partyId" value=""/>
            <div>
                <label style="display:block; font-size:11px; font-weight:700; color:var(--slate-600); margin-bottom:4px;">Party Type *</label>
                <select name="mayyamType" id="partyType" class="cfg-inline-input" style="width:100%;" required>
                    <option value="OUTSOURCE">Outsource (Partner)</option>
                    <option value="INSOURCE">Insource (In-House)</option>
                </select>
            </div>
            <div>
                <label style="display:block; font-size:11px; font-weight:700; color:var(--slate-600); margin-bottom:4px;">Party Name *</label>
                <input type="text" name="partyName" id="partyName" class="cfg-inline-input" style="width:100%;" placeholder="Party / Partner name" required/>
            </div>
            <div>
                <label style="display:block; font-size:11px; font-weight:700; color:var(--slate-600); margin-bottom:4px;">Contact Person</label>
                <input type="text" name="contactPerson" id="partyContact" class="cfg-inline-input" style="width:100%;" placeholder="Contact person"/>
            </div>
            <div>
                <label style="display:block; font-size:11px; font-weight:700; color:var(--slate-600); margin-bottom:4px;">Mobile *</label>
                <input type="text" name="mobileNumber" id="partyMobile" class="cfg-inline-input" style="width:100%;" placeholder="10-digit mobile" required/>
            </div>
            <div>
                <label style="display:block; font-size:11px; font-weight:700; color:var(--slate-600); margin-bottom:4px;">Email</label>
                <input type="email" name="email" id="partyEmail" class="cfg-inline-input" style="width:100%;" placeholder="email@example.com"/>
            </div>
            <div>
                <label style="display:block; font-size:11px; font-weight:700; color:var(--slate-600); margin-bottom:4px;">GSTIN</label>
                <input type="text" name="gstin" id="partyGstin" class="cfg-inline-input" style="width:100%; text-transform:uppercase;" placeholder="Optional GSTIN"/>
            </div>
            <div>
                <label style="display:block; font-size:11px; font-weight:700; color:var(--slate-600); margin-bottom:4px;">Location (Latitude &amp; Longitude)</label>
                <div style="display:grid; grid-template-columns:1fr 1fr auto; gap:8px; align-items:center;">
                    <input type="text" name="latitude" id="partyLat" class="cfg-inline-input mono" style="width:100%;" placeholder="Latitude"/>
                    <input type="text" name="longitude" id="partyLng" class="cfg-inline-input mono" style="width:100%;" placeholder="Longitude"/>
                    <button type="button" class="btn-mini-action primary" onclick="openPartyMapPicker()" title="Pick Location on Map"
                            style="height:34px; width:38px; padding:0; justify-content:center;">
                        <i class="bi bi-geo-alt-fill" style="font-size:15px;"></i>
                    </button>
                </div>
            </div>
            <div>
                <label style="display:block; font-size:11px; font-weight:700; color:var(--slate-600); margin-bottom:4px;">Address / City</label>
                <input type="text" name="address" id="partyAddress" class="cfg-inline-input" style="width:100%;" placeholder="Address or city"/>
            </div>
            <div style="display:flex; gap:8px; margin-top:6px;">
                <button type="submit" class="btn-mini-action primary" style="height:38px; flex:1; justify-content:center;">
                    <i class="bi bi-check-circle-fill"></i> <span id="partySubmitLabel">Save Party</span>
                </button>
                <button type="button" class="btn-mini-action" style="height:38px; background:#e2e8f0; color:#334155;" onclick="closePartyMasterModal()">Cancel</button>
            </div>
        </g:form>
    </div>
</div>

<!-- Party Mapping Modal -->
<div class="cfg-modal-overlay" id="partyMappingModal" role="dialog" aria-modal="true" style="z-index: 9999;">
    <div class="cfg-modal-dialog" style="background:#ffffff; max-width:720px; max-height:86vh; display:flex; flex-direction:column;">
        <div class="approval-card-header">
            <h3 style="margin:0; font-size:15.5px; font-weight:700; display:flex; align-items:center; gap:8px;">
                <i class="bi bi-diagram-3-fill"></i> Party Mapping
            </h3>
            <div style="display:flex; align-items:center; gap:12px;">
                <div class="cfg-toggle-group" id="pmapToggleGroup" role="tablist" aria-label="Party mapping mode">
                    <span class="cfg-toggle-thumb" aria-hidden="true"></span>
                    <button type="button" class="cfg-toggle-pill active" id="pmapTabNew" onclick="setPmapMode('new', this)">
                        New <span class="cfg-toggle-count" id="pmapCountNew">0</span>
                    </button>
                    <button type="button" class="cfg-toggle-pill" id="pmapTabExist" onclick="setPmapMode('exist', this)">
                        Exist <span class="cfg-toggle-count" id="pmapCountExist">0</span>
                    </button>
                </div>
                <button type="button" onclick="closePartyMappingModal()" style="background:none; border:none; color:#ffffff; font-size:22px; cursor:pointer; line-height:1;">&times;</button>
            </div>
        </div>
        <g:form controller="configuration" action="savePartyMappingBatch" method="POST" id="pmapBatchForm" style="padding:18px; display:flex; flex-direction:column; gap:16px; overflow-y:auto; flex:1;">
            <input type="hidden" name="partyId" id="pmapPartyId" value=""/>
            <input type="hidden" name="mode" id="pmapModeInput" value="new"/>

            <div>
                <div style="display:flex; align-items:center; justify-content:space-between; gap:12px; margin-bottom:10px;">
                    <span style="font-size:12.5px; font-weight:700; color:var(--slate-700);">Party</span>
                    <input type="text" class="cfg-inline-input" placeholder="Search party..." oninput="filterPmapPills('.pmap-party-pill', this.value)" style="width:220px; height:32px; font-size:12px;"/>
                </div>
                <div style="display:flex; align-items:center; gap:6px;">
                    <button type="button" onclick="document.getElementById('pmapPartyPills').scrollBy({left:-180, behavior:'smooth'})"
                            style="background:#f1f5f9; border:1px solid #cbd5e1; border-radius:8px; width:28px; height:34px; display:inline-flex; align-items:center; justify-content:center; cursor:pointer; color:#475569; flex-shrink:0;">
                        <i class="bi bi-chevron-left"></i>
                    </button>
                    <div style="display:flex; flex-wrap:nowrap; gap:8px; overflow-x:auto; scrollbar-width:none; flex:1;" id="pmapPartyPills">
                        <g:if test="${partyDetails}">
                            <g:each in="${partyDetails}" var="pt">
                                <button type="button" class="pmap-pill pmap-party-pill" data-party-id="${pt.id}" data-label="${pt.partyName?.toLowerCase()}"
                                        onclick="selectPmapParty(this, '${pt.id}')"
                                        style="padding:8px 16px; border-radius:10px; border:1.5px solid #cbd5e1; background:#ffffff; color:var(--slate-800); font-size:12.5px; font-weight:700; cursor:pointer; transition:all 0.15s ease; white-space:nowrap; flex-shrink:0;">
                                    ${pt.partyName}
                                </button>
                            </g:each>
                        </g:if>
                        <g:else>
                            <span class="bmap-hint" style="flex:1 1 auto; text-align:center; padding:8px 0;">No parties available</span>
                        </g:else>
                    </div>
                    <button type="button" onclick="document.getElementById('pmapPartyPills').scrollBy({left:180, behavior:'smooth'})"
                            style="background:#f1f5f9; border:1px solid #cbd5e1; border-radius:8px; width:28px; height:34px; display:inline-flex; align-items:center; justify-content:center; cursor:pointer; color:#475569; flex-shrink:0;">
                        <i class="bi bi-chevron-right"></i>
                    </button>
                </div>
            </div>

            <div>
                <div style="display:flex; align-items:center; justify-content:space-between; gap:12px; margin-bottom:10px;">
                    <span style="font-size:12.5px; font-weight:700; color:var(--slate-700);">Business Type</span>
                    <input type="text" class="cfg-inline-input" placeholder="Search business type..." oninput="filterPmapPills('.pmap-biz-pill', this.value)" style="width:220px; height:32px; font-size:12px;"/>
                </div>
                <div style="display:flex; align-items:center; gap:6px;">
                    <button type="button" onclick="document.getElementById('pmapBizPills').scrollBy({left:-180, behavior:'smooth'})"
                            style="background:#f1f5f9; border:1px solid #cbd5e1; border-radius:8px; width:28px; height:34px; display:inline-flex; align-items:center; justify-content:center; cursor:pointer; color:#475569; flex-shrink:0;">
                        <i class="bi bi-chevron-left"></i>
                    </button>
                    <div style="display:flex; flex-wrap:nowrap; gap:8px; overflow-x:auto; scrollbar-width:none; flex:1;" id="pmapBizPills">
                        <button type="button" class="pmap-pill pmap-biz-pill" data-label="all" data-biz-name=""
                                onclick="selectPmapBiz(this, '')"
                                style="padding:8px 16px; border-radius:10px; border:1.5px solid #165bc9; background:#165bc9; color:#ffffff; font-size:12.5px; font-weight:700; cursor:pointer; transition:all 0.15s ease; white-space:nowrap; flex-shrink:0;">
                            All
                        </button>
                        <g:each in="${businessTypes}" var="bt">
                            <button type="button" class="pmap-pill pmap-biz-pill" data-label="${bt.label?.toLowerCase()}" data-biz-name="${bt.label?.toLowerCase()}"
                                    onclick="selectPmapBiz(this, '${bt.label?.toLowerCase()?.encodeAsJavaScript()}')"
                                    style="display:inline-flex; align-items:center; gap:6px; padding:8px 14px; border-radius:10px; border:1.5px solid #cbd5e1; background:#ffffff; color:var(--slate-800); font-size:12.5px; font-weight:700; cursor:pointer; transition:all 0.15s ease; white-space:nowrap; flex-shrink:0;">
                                <i class="bi ${bt.icon ?: 'bi-briefcase-fill'}" style="color:#165bc9;"></i>
                                <span>${bt.label}</span>
                            </button>
                        </g:each>
                    </div>
                    <button type="button" onclick="document.getElementById('pmapBizPills').scrollBy({left:180, behavior:'smooth'})"
                            style="background:#f1f5f9; border:1px solid #cbd5e1; border-radius:8px; width:28px; height:34px; display:inline-flex; align-items:center; justify-content:center; cursor:pointer; color:#475569; flex-shrink:0;">
                        <i class="bi bi-chevron-right"></i>
                    </button>
                </div>
            </div>

            <div>
                <div style="display:flex; align-items:center; justify-content:space-between; gap:12px; margin-bottom:10px;">
                    <span style="font-size:12.5px; font-weight:700; color:var(--slate-700);">Job Name</span>
                    <input type="text" class="cfg-inline-input" placeholder="Search job name..." oninput="filterPmapPills('.pmap-job-pill', this.value)" style="width:220px; height:32px; font-size:12px;"/>
                </div>
                <div id="pmapJobEmpty" class="bmap-hint" style="text-align:center; padding:14px 8px;">Select a Party above to view jobs.</div>
                <div style="display:none; grid-template-columns: repeat(3, minmax(0, 1fr)); gap:8px; height:210px; align-content:start; overflow-y:auto;" id="pmapJobPills">
                    <g:each in="${routingJobs}" var="rj">
                        <g:set var="mappedPartyIds" value="${rj.mayyam?.id ? [rj.mayyam.id] : []}"/>
                        <label class="pmap-job-pill" data-job-id="${rj.id}" data-label="${rj.label?.toLowerCase()}" data-biz-labels="${(bizLabelsByJobId?.get(rj.id) ?: '').toLowerCase()}" data-mapped-parties="${mappedPartyIds.join(',')}"
                               style="display:inline-flex; align-items:center; gap:9px; padding:8px 12px; border-radius:10px; border:1.5px solid #cbd5e1; background:#ffffff; color:var(--slate-800); font-size:12.5px; font-weight:600; cursor:pointer; transition:all 0.15s ease; min-width:0;">
                            <input type="checkbox" name="jobIds" value="${rj.id}" onchange="stylePmapJobPill(this)" style="display:none;"/>
                            <span class="pmap-job-icon" data-icon="${bizIconsByJobId?.get(rj.id) ?: 'bi-card-list'}"
                                  style="width:24px; height:24px; border-radius:7px; display:inline-flex; align-items:center; justify-content:center; flex-shrink:0; background:#eff6ff; color:#165bc9; font-size:13px; transition:all 0.15s ease;">
                                <i class="bi ${bizIconsByJobId?.get(rj.id) ?: 'bi-card-list'}"></i>
                            </span>
                            <span style="overflow:hidden; text-overflow:ellipsis; white-space:nowrap;">${rj.label}</span>
                        </label>
                    </g:each>
                </div>
            </div>

            <div style="display:flex; justify-content:flex-end; gap:10px; margin-top:auto; padding-top:12px; border-top:1px solid var(--slate-200);">
                <button type="button" class="btn-mini-action" style="height:36px; padding:0 18px; background:#e2e8f0; color:#334155;"
                        onclick="closePartyMappingModal()">Cancel</button>
                <button type="submit" class="btn-mini-action primary" style="height:36px; padding:0 22px;">
                    <i class="bi bi-check-circle-fill"></i> Save
                </button>
            </div>
        </g:form>
    </div>
</div>
<!-- Party Master Router Modal -->
<div class="cfg-modal-overlay" id="partyRouterModal" role="dialog" aria-modal="true" style="z-index: 9999;">
    <div class="cfg-modal-dialog" style="background:#ffffff; max-width:520px;">
        <div class="approval-card-header">
            <h3 style="margin:0; font-size:15px; font-weight:700;"><i class="bi bi-signpost-split-fill"></i> Party Master Router</h3>
            <button type="button" onclick="closePartyRouterModal()" style="background:none; border:none; color:#ffffff; font-size:20px; cursor:pointer; line-height:1;">&times;</button>
        </div>
        <g:form controller="configuration" action="savePartyRouter" method="POST" style="padding:18px; display:flex; flex-direction:column; gap:14px;">
            <input type="hidden" name="jobId" id="prJobId" value=""/>
            <div>
                <label style="display:block; font-size:11px; font-weight:700; color:var(--slate-600); margin-bottom:4px;">Party Name</label>
                <input type="text" id="prPartyName" class="cfg-inline-input" style="width:100%; background:#f1f5f9; color:#334155; font-weight:700;" readonly/>
            </div>
            <div style="display:grid; grid-template-columns:1fr 1fr; gap:12px;">
                <div>
                    <label style="display:block; font-size:11px; font-weight:700; color:var(--slate-600); margin-bottom:4px;">Business Type</label>
                    <input type="text" id="prBizType" class="cfg-inline-input" style="width:100%; background:#f1f5f9; color:#334155;" readonly/>
                </div>
                <div>
                    <label style="display:block; font-size:11px; font-weight:700; color:var(--slate-600); margin-bottom:4px;">Job Name</label>
                    <input type="text" id="prJobName" class="cfg-inline-input" style="width:100%; background:#f1f5f9; color:#334155;" readonly/>
                </div>
            </div>
            <div style="display:grid; grid-template-columns:1fr 1fr; gap:12px; align-items:center;">
                <div>
                    <label style="display:block; font-size:11px; font-weight:700; color:var(--slate-600); margin-bottom:4px;">Service Rate (&#8377;)</label>
                    <input type="number" name="serviceCharge" id="prServiceRate" class="cfg-inline-input" style="width:100%;" step="0.01" min="0" value="0" required/>
                </div>
                <div>
                    <label style="display:block; font-size:11px; font-weight:700; color:var(--slate-600); margin-bottom:6px;">Is GST Applied</label>
                    <label class="gst-switch" style="margin:0;">
                        <input type="checkbox" name="gstApplied" id="prGstApplied" value="true"/>
                        <span class="gst-slider"></span>
                    </label>
                </div>
            </div>
            <div style="display:flex; justify-content:flex-end; gap:8px; margin-top:6px; padding-top:12px; border-top:1px solid var(--slate-200);">
                <button type="button" class="btn-mini-action" style="height:36px; padding:0 18px; background:#e2e8f0; color:#334155;" onclick="closePartyRouterModal()">Cancel</button>
                <button type="submit" class="btn-mini-action primary" style="height:36px; padding:0 22px;">
                    <i class="bi bi-check-circle-fill"></i> Save
                </button>
            </div>
        </g:form>
    </div>
</div>
<!-- Party Map Picker Modal (Leaflet + OpenStreetMap) -->
<link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css"/>
<script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js"></script>
<div class="cfg-modal-overlay" id="partyMapPickerModal" role="dialog" aria-modal="true" style="z-index: 10050;">
    <div class="cfg-modal-dialog" style="background:#ffffff; max-width:640px;">
        <div class="approval-card-header">
            <h3 style="margin:0; font-size:15px; font-weight:700;"><i class="bi bi-geo-alt-fill"></i> Pick Location on Map</h3>
            <button type="button" onclick="closePartyMapPicker()" style="background:none; border:none; color:#ffffff; font-size:20px; cursor:pointer; line-height:1;">&times;</button>
        </div>
        <div style="padding:16px; display:flex; flex-direction:column; gap:12px;">
            <div style="display:flex; gap:8px; align-items:center;">
                <input type="text" id="partyMapSearchInput" class="cfg-inline-input" style="flex:1;"
                       placeholder="Search place, address, or 6-digit pincode (e.g. 624001)..."
                       onkeydown="if(event.key==='Enter'){event.preventDefault(); searchPartyMapLocation();}"/>
                <button type="button" class="btn-mini-action primary" onclick="searchPartyMapLocation()" style="height:34px; padding:0 14px;">
                    <i class="bi bi-search"></i> Search
                </button>
                <div style="display:inline-flex; border:1px solid #cbd5e1; border-radius:8px; overflow:hidden; flex-shrink:0;">
                    <button type="button" id="btnPartyMapStreet" onclick="setPartyMapLayer('street')"
                            style="height:34px; padding:0 10px; border:none; background:#165bc9; color:#ffffff; font-size:12px; font-weight:700; cursor:pointer;">Street</button>
                    <button type="button" id="btnPartyMapSat" onclick="setPartyMapLayer('satellite')"
                            style="height:34px; padding:0 10px; border:none; background:#f8fafc; color:#334155; font-size:12px; font-weight:700; cursor:pointer;">Satellite</button>
                </div>
                <button type="button" class="btn-mini-action" onclick="locateCurrentPartyPosition()" title="Use My Current Location"
                        style="height:34px; padding:0 12px; background:#f1f5f9; color:#0b2e6b; border:1px solid #cbd5e1;">
                    <i class="bi bi-crosshair"></i>
                </button>
            </div>
            <div id="partyLeafletMap" style="width:100%; height:310px; border-radius:12px; border:1px solid #cbd5e1; overflow:hidden; background:#f1f5f9;"></div>
            <div style="display:grid; grid-template-columns:1fr 1fr; gap:10px;">
                <div>
                    <label style="display:block; font-size:11px; font-weight:700; color:var(--slate-600); margin-bottom:3px;">Selected Latitude</label>
                    <input type="text" id="mapPickLat" class="cfg-inline-input mono" style="width:100%; background:#f8fafc;" readonly/>
                </div>
                <div>
                    <label style="display:block; font-size:11px; font-weight:700; color:var(--slate-600); margin-bottom:3px;">Selected Longitude</label>
                    <input type="text" id="mapPickLng" class="cfg-inline-input mono" style="width:100%; background:#f8fafc;" readonly/>
                </div>
            </div>
            <input type="hidden" id="mapPickAddr" value=""/>
            <div style="display:flex; justify-content:flex-end; gap:8px; padding-top:6px; border-top:1px solid var(--slate-200);">
                <button type="button" class="btn-mini-action" style="height:36px; padding:0 16px; background:#e2e8f0; color:#334155;" onclick="closePartyMapPicker()">Cancel</button>
                <button type="button" class="btn-mini-action primary" style="height:36px; padding:0 20px;" onclick="confirmPartyMapLocation()">
                    <i class="bi bi-check-circle-fill"></i> Use This Location
                </button>
            </div>
        </div>
    </div>
</div>
<script>
    var partyMapInstance = null;
    var partyMapMarker = null;
    var partyStreetLayer = null;
    var partySatLayer = null;

    function setPartyMapLayer(mode) {
        if (!partyMapInstance || !partyStreetLayer || !partySatLayer) return;
        var bSt = document.getElementById('btnPartyMapStreet');
        var bSat = document.getElementById('btnPartyMapSat');
        if (mode === 'satellite') {
            if (partyMapInstance.hasLayer(partyStreetLayer)) partyMapInstance.removeLayer(partyStreetLayer);
            if (!partyMapInstance.hasLayer(partySatLayer)) partySatLayer.addTo(partyMapInstance);
            if (bSat) { bSat.style.background = '#165bc9'; bSat.style.color = '#ffffff'; }
            if (bSt) { bSt.style.background = '#f8fafc'; bSt.style.color = '#334155'; }
        } else {
            if (partyMapInstance.hasLayer(partySatLayer)) partyMapInstance.removeLayer(partySatLayer);
            if (!partyMapInstance.hasLayer(partyStreetLayer)) partyStreetLayer.addTo(partyMapInstance);
            if (bSt) { bSt.style.background = '#165bc9'; bSt.style.color = '#ffffff'; }
            if (bSat) { bSat.style.background = '#f8fafc'; bSat.style.color = '#334155'; }
        }
    }

    function setPartyMapMarker(lat, lng, addrText) {
        var latFixed = Number(lat).toFixed(6);
        var lngFixed = Number(lng).toFixed(6);
        document.getElementById('mapPickLat').value = latFixed;
        document.getElementById('mapPickLng').value = lngFixed;
        if (addrText) document.getElementById('mapPickAddr').value = addrText;
        if (!partyMapMarker) {
            partyMapMarker = L.marker([lat, lng], { draggable: true }).addTo(partyMapInstance);
            partyMapMarker.on('dragend', function(e) {
                var pos = e.target.getLatLng();
                setPartyMapMarker(pos.lat, pos.lng);
            });
        } else {
            partyMapMarker.setLatLng([lat, lng]);
        }
    }

    function resetPartyMapPickerFields() {
        var searchEl = document.getElementById('partyMapSearchInput');
        if (searchEl) searchEl.value = '';
        var addrEl = document.getElementById('mapPickAddr');
        if (addrEl) addrEl.value = '';
    }

    function openPartyMapPicker() {
        resetPartyMapPickerFields();
        var modal = document.getElementById('partyMapPickerModal');
        if (modal) {
            modal.style.display = 'flex';
            modal.offsetHeight;
            modal.classList.add('open');
        }
        var latVal = (document.getElementById('partyLat').value || '').trim();
        var lngVal = (document.getElementById('partyLng').value || '').trim();
        var hasSavedCoords = latVal !== '' && lngVal !== '' && !isNaN(parseFloat(latVal)) && !isNaN(parseFloat(lngVal));
        var curLat = hasSavedCoords ? parseFloat(latVal) : 10.367312;
        var curLng = hasSavedCoords ? parseFloat(lngVal) : 77.980291;
        var zoomLvl = hasSavedCoords ? 14 : 11;

        setTimeout(function() {
            if (typeof L === 'undefined') return;
            if (!partyMapInstance) {
                partyStreetLayer = L.tileLayer('https://{s}.google.com/vt/lyrs=m&x={x}&y={y}&z={z}', {
                    maxZoom: 20,
                    subdomains: ['mt0', 'mt1', 'mt2', 'mt3'],
                    attribution: '&copy; Google Maps'
                });
                partySatLayer = L.tileLayer('https://{s}.google.com/vt/lyrs=y&x={x}&y={y}&z={z}', {
                    maxZoom: 20,
                    subdomains: ['mt0', 'mt1', 'mt2', 'mt3'],
                    attribution: '&copy; Google Maps'
                });

                partyMapInstance = L.map('partyLeafletMap', {
                    center: [curLat, curLng],
                    zoom: zoomLvl,
                    layers: [partyStreetLayer]
                });

                partyMapInstance.on('click', function(e) {
                    setPartyMapMarker(e.latlng.lat, e.latlng.lng);
                });
            } else {
                partyMapInstance.invalidateSize();
                partyMapInstance.setView([curLat, curLng], zoomLvl);
            }
            setPartyMapLayer('street');
            setPartyMapMarker(curLat, curLng);
        }, 120);
    }

    function closePartyMapPicker() {
        resetPartyMapPickerFields();
        var modal = document.getElementById('partyMapPickerModal');
        if (modal) {
            modal.classList.remove('open');
            setTimeout(function() {
                if (!modal.classList.contains('open')) modal.style.display = '';
            }, 220);
        }
    }

    function searchPartyMapLocation() {
        var q = (document.getElementById('partyMapSearchInput').value || '').trim();
        if (!q) return;

        var DEFAULT_LAT = 10.367312;
        var DEFAULT_LNG = 77.980291;
        var ARCGIS_URL = 'https://geocode.arcgis.com/arcgis/rest/services/World/GeocodeServer/findAddressCandidates';

        function haversineKm(lat1, lon1, lat2, lon2) {
            var toRad = Math.PI / 180;
            var dLat = (lat2 - lat1) * toRad;
            var dLon = (lon2 - lon1) * toRad;
            var a = Math.sin(dLat / 2) * Math.sin(dLat / 2)
                + Math.cos(lat1 * toRad) * Math.cos(lat2 * toRad)
                * Math.sin(dLon / 2) * Math.sin(dLon / 2);
            return 6371 * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
        }

        function cleanLabel(str) {
            return String(str || '').replace(/Nādu/g, 'Nadu').replace(/Jhārkhand/g, 'Jharkhand');
        }

        function applyMapResult(lat, lng, label, zoom) {
            if (partyMapInstance) partyMapInstance.setView([lat, lng], zoom || 15);
            setPartyMapMarker(lat, lng, cleanLabel(label || q));
        }

        // 1. Support direct "lat, lng" or Google Maps URL with @lat,lng
        var coordMatch = q.match(/(-?\d+\.\d+)\s*,\s*(-?\d+\.\d+)/);
        if (coordMatch) {
            var cLat = parseFloat(coordMatch[1]);
            var cLng = parseFloat(coordMatch[2]);
            if (Math.abs(cLat) <= 90 && Math.abs(cLng) <= 180) {
                applyMapResult(cLat, cLng, q, 16);
                return;
            }
        }

        // 2. Support 6-digit Indian Pincode (ArcGIS primary, Nominatim fallback)
        if (/^\d{6}$/.test(q)) {
            var pinUrl = ARCGIS_URL
                + '?f=json&countryCode=IND&maxLocations=5&outFields=Match_addr,Addr_type,City,Subregion,Region'
                + '&singleLine=' + encodeURIComponent(q);
            fetch(pinUrl)
                .then(function(r) { return r.json(); })
                .then(function(data) {
                    var list = (data && data.candidates) ? data.candidates.filter(function(c) {
                        return c && c.location && (!c.attributes || c.attributes.Addr_type !== 'MGRS');
                    }) : [];
                    var best = list.find(function(c) { return c.attributes && c.attributes.Addr_type === 'Postal'; }) || list[0];
                    if (best) {
                        applyMapResult(best.location.y, best.location.x, best.address || q, 14);
                        return;
                    }
                    return fetch('https://nominatim.openstreetmap.org/search?format=json&postalcode=' + encodeURIComponent(q) + '&country=India&limit=1')
                        .then(function(r) { return r.json(); })
                        .then(function(nom) {
                            if (nom && nom.length > 0) {
                                applyMapResult(parseFloat(nom[0].lat), parseFloat(nom[0].lon), nom[0].display_name || q, 14);
                            } else {
                                alert('Pincode not found.');
                            }
                        });
                })
                .catch(function() { alert('Unable to search pincode right now.'); });
            return;
        }

        // 3. Build Tamil Nadu spelling variants only when no district/city is specified after a comma
        var hasComma = q.indexOf(',') !== -1;
        var variants = [q];
        if (!hasComma) {
            var addVariant = function(v) {
                var trimmed = (v || '').trim();
                if (!trimmed) return;
                var exists = variants.some(function(item) { return item.toLowerCase() === trimmed.toLowerCase(); });
                if (!exists && variants.length < 4) variants.push(trimmed);
            };
            var pattiForm = /patty\b/i.test(q) ? q.replace(/patty\b/gi, 'patti') : null;
            if (pattiForm) addVariant(pattiForm);
            if (/mp/i.test(q)) {
                addVariant(q.replace(/mp/gi, 'mb'));
                if (pattiForm) addVariant(pattiForm.replace(/mp/gi, 'mb'));
            } else if (/mb/i.test(q)) {
                addVariant(q.replace(/mb/gi, 'mp'));
                if (pattiForm) addVariant(pattiForm.replace(/mb/gi, 'mp'));
            }
        }

        function fetchArcgisVariant(term) {
            var url = ARCGIS_URL
                + '?f=json&countryCode=IND&maxLocations=10'
                + '&location=' + DEFAULT_LNG + ',' + DEFAULT_LAT
                + '&outFields=Match_addr,Addr_type,Type,City,Subregion,Region,Rank'
                + '&singleLine=' + encodeURIComponent(term);
            return fetch(url)
                .then(function(r) { return r.json(); })
                .then(function(data) { return (data && data.candidates) ? data.candidates : []; })
                .catch(function() { return []; });
        }

        function scoreArcgisCandidate(c) {
            var attrs = c.attributes || {};
            var addrType = attrs.Addr_type || '';
            var placeType = attrs.Type || '';
            var region = attrs.Region || '';
            var rank = (typeof attrs.Rank === 'number') ? attrs.Rank : parseFloat(attrs.Rank);
            if (isNaN(rank)) rank = 20;

            var s = parseFloat(c.score) || 0;
            if (addrType === 'Locality') s += 8;
            if (addrType === 'POI' && /ruin/i.test(placeType)) s -= 15;

            var isMajorCity = (addrType === 'Locality' && rank <= 8);
            if (isMajorCity) {
                s += 40;
            }
            if (!hasComma && /tamil\s*n[aā]du/i.test(region)) {
                s += 12;
            }
            if (!hasComma && !isMajorCity) {
                var distKm = haversineKm(DEFAULT_LAT, DEFAULT_LNG, c.location.y, c.location.x);
                s += Math.max(0, 20 - distKm / 8);
            }
            return s;
        }

        function tryOpenMeteo(idx) {
            if (idx >= variants.length) return tryNominatim(0);
            var url = 'https://geocoding-api.open-meteo.com/v1/search?count=5&language=en&format=json&name=' + encodeURIComponent(variants[idx]);
            return fetch(url)
                .then(function(r) { return r.json(); })
                .then(function(data) {
                    var results = (data && data.results) ? data.results.filter(function(it) {
                        return (it.country_code || '').toUpperCase() === 'IN';
                    }) : [];
                    if (results.length > 0) {
                        results.sort(function(a, b) {
                            var aTn = /tamil/i.test(a.admin1 || '') ? 1 : 0;
                            var bTn = /tamil/i.test(b.admin1 || '') ? 1 : 0;
                            if (aTn !== bTn) return bTn - aTn;
                            return haversineKm(DEFAULT_LAT, DEFAULT_LNG, a.latitude, a.longitude)
                                 - haversineKm(DEFAULT_LAT, DEFAULT_LNG, b.latitude, b.longitude);
                        });
                        var best = results[0];
                        var disp = [best.name, best.admin2, best.admin1, best.country].filter(Boolean).join(', ');
                        applyMapResult(parseFloat(best.latitude), parseFloat(best.longitude), disp, 15);
                        return;
                    }
                    return tryOpenMeteo(idx + 1);
                })
                .catch(function() { return tryOpenMeteo(idx + 1); });
        }

        function tryNominatim(idx) {
            if (idx >= variants.length) {
                alert('Location not found. Try adding the city/district (e.g. Vakkampatti, Dindigul) or 6-digit pincode.');
                return;
            }
            return fetch('https://nominatim.openstreetmap.org/search?format=json&countrycodes=in&viewbox=77.4,10.8,78.5,10.0&limit=10&q=' + encodeURIComponent(variants[idx]))
                .then(function(r) { return r.json(); })
                .then(function(nom) {
                    if (nom && nom.length > 0) {
                        var best = nom.find(function(it) { return /dindigul/i.test(it.display_name || ''); })
                                || nom.find(function(it) { return /tamil nadu/i.test(it.display_name || ''); })
                                || nom[0];
                        applyMapResult(parseFloat(best.lat), parseFloat(best.lon), best.display_name || variants[idx], 15);
                    } else {
                        return tryNominatim(idx + 1);
                    }
                })
                .catch(function() { return tryNominatim(idx + 1); });
        }

        Promise.all(variants.map(fetchArcgisVariant))
            .then(function(groups) {
                var all = [];
                groups.forEach(function(list) {
                    list.forEach(function(c) {
                        if (!c || !c.location) return;
                        var attrs = c.attributes || {};
                        if (attrs.Addr_type === 'MGRS') return;
                        if ((parseFloat(c.score) || 0) < 70) return;
                        all.push(c);
                    });
                });
                if (all.length > 0) {
                    all.sort(function(a, b) {
                        return scoreArcgisCandidate(b) - scoreArcgisCandidate(a);
                    });
                    var best = all[0];
                    var bAttrs = best.attributes || {};
                    var bRank = (typeof bAttrs.Rank === 'number') ? bAttrs.Rank : parseFloat(bAttrs.Rank);
                    var zoom = 15;
                    if (bAttrs.Addr_type === 'Locality' && !isNaN(bRank) && bRank <= 8) zoom = 12;
                    else if (/^(PointAddress|StreetAddress|Subaddress)$/.test(bAttrs.Addr_type || '')) zoom = 17;
                    applyMapResult(best.location.y, best.location.x, best.address || q, zoom);
                    return;
                }
                return tryOpenMeteo(0);
            })
            .catch(function() {
                return tryOpenMeteo(0);
            });
    }

    function locateCurrentPartyPosition() {
        if (!navigator.geolocation) {
            alert('Geolocation is not supported by your browser.');
            return;
        }
        navigator.geolocation.getCurrentPosition(function(pos) {
            var lat = pos.coords.latitude;
            var lng = pos.coords.longitude;
            if (partyMapInstance) partyMapInstance.setView([lat, lng], 16);
            setPartyMapMarker(lat, lng);
        }, function() {
            alert('Unable to fetch your current location. Please allow location access.');
        });
    }

    function confirmPartyMapLocation() {
        var lat = document.getElementById('mapPickLat').value;
        var lng = document.getElementById('mapPickLng').value;
        var addr = document.getElementById('mapPickAddr').value;
        document.getElementById('partyLat').value = lat;
        document.getElementById('partyLng').value = lng;
        var addrInp = document.getElementById('partyAddress');
        if (addr && addrInp && !addrInp.value.trim()) {
            addrInp.value = addr.substring(0, 380);
        }
        closePartyMapPicker();
    }
</script>
</body>
</html>
