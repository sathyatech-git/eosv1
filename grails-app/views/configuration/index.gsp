<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1"/>
    <title>Configuration | EOS</title>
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
            min-height: 100vh;
            overflow-x: clip;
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
            padding: 24px 26px 32px;
            display: flex;
            flex-direction: column;
            gap: 20px;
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
            padding: 18px 22px 15px;
            border-radius: 15px 15px 0 0;
            display: flex;
            flex-direction: column;
            gap: 13px;
        }
        .cfg-header-top {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 14px;
            flex-wrap: wrap;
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
        .btn-add-biz {
            background: #f97316;
            color: #ffffff;
            border: none;
            padding: 10px 18px;
            border-radius: 10px;
            font-size: 13.5px;
            font-weight: 700;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 8px;
            box-shadow: 0 8px 18px -6px rgba(249, 115, 22, 0.55);
            transition: filter 0.2s, transform 0.15s;
        }
        .btn-add-biz:hover { filter: brightness(1.06); transform: translateY(-1px); }

        .cfg-header-filters {
            padding-top: 12px;
            border-top: 1px solid rgba(255, 255, 255, 0.16);
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 10px;
            flex-wrap: wrap;
        }
        .cfg-search-wrap {
            position: relative;
            display: flex;
            align-items: center;
            flex: 1 1 260px;
            max-width: 360px;
        }
        .cfg-search-wrap i.bi-search {
            position: absolute;
            left: 11px;
            color: rgba(219, 234, 254, 0.85);
            font-size: 12.5px;
            pointer-events: none;
        }
        .cfg-search-input {
            width: 100%;
            height: 32px;
            padding: 0 12px 0 30px;
            border: 1px solid rgba(255, 255, 255, 0.28);
            border-radius: 999px;
            background: rgba(255, 255, 255, 0.14);
            color: #ffffff;
            font-family: inherit;
            font-size: 12px;
            font-weight: 500;
            outline: none;
        }
        .cfg-search-input::placeholder { color: rgba(219, 234, 254, 0.78); }
        .cfg-search-input:focus { background: rgba(255, 255, 255, 0.22); border-color: rgba(255, 255, 255, 0.65); }
        .count-badge {
            background: #f97316;
            color: #ffffff;
            font-size: 11.5px;
            font-weight: 700;
            padding: 4px 10px;
            border-radius: 999px;
            white-space: nowrap;
        }

        .table-wrap { width: 100%; overflow-x: auto; border-radius: 0 0 15px 15px; }
        .cfg-table { width: 100%; border-collapse: collapse; font-size: 13px; }
        .cfg-table th {
            text-align: left;
            padding: 11px 14px;
            background: #f8fafc;
            color: var(--slate-600);
            font-size: 11.5px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.04em;
            border-bottom: 1px solid var(--slate-200);
            white-space: nowrap;
        }
        .cfg-table td {
            padding: 12px 14px;
            border-bottom: 1px solid var(--slate-100);
            vertical-align: middle;
        }
        .cfg-table tbody tr:last-child td { border-bottom: none; }
        .cfg-table tbody tr:hover { background: #f8fbff; }

        .biz-name-cell { display: flex; align-items: center; gap: 10px; }
        .biz-icon-box {
            width: 34px;
            height: 34px;
            border-radius: 9px;
            background: #e6f0ff;
            color: var(--blue-600);
            display: inline-flex;
            align-items: center;
            justify-content: center;
            font-size: 15px;
            flex-shrink: 0;
        }
        .pill-chip {
            display: inline-flex;
            align-items: center;
            gap: 4px;
            padding: 3px 9px;
            border-radius: 999px;
            font-size: 11px;
            font-weight: 700;
            background: #eef4fc;
            color: var(--blue-600);
            border: 1px solid #d5e4fa;
            white-space: nowrap;
        }
        .pill-chip.req-cust { background: #fff7ed; color: #c2410c; border-color: #fed7aa; }
        .pill-chip.qty { background: #ecfdf5; color: #15803d; border-color: #bbf7d0; }
        .btn-remove-cfg {
            border: 1px solid #fecaca;
            background: #fef2f2;
            color: #dc2626;
            padding: 6px 12px;
            border-radius: 8px;
            font-size: 12px;
            font-weight: 700;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 5px;
            transition: filter 0.15s;
        }
        .btn-remove-cfg:hover { filter: brightness(0.95); }

        .empty-state {
            text-align: center;
            padding: 32px 16px;
            color: var(--slate-500);
            font-size: 13.5px;
        }

        /* Add Business Type Modal */
        .cfg-modal-overlay {
            position: fixed;
            inset: 0;
            background: rgba(7, 30, 73, 0.54);
            backdrop-filter: blur(4px);
            display: none;
            align-items: flex-start;
            justify-content: center;
            padding: 20px;
            overflow-y: auto;
            opacity: 0;
            pointer-events: none;
            transition: opacity 0.24s ease;
            z-index: 200;
        }
        .cfg-modal-overlay.open { display: flex; opacity: 1; pointer-events: auto; }
        .cfg-modal-dialog {
            width: 100%;
            max-width: 720px;
            min-width: 0;
            margin: auto;
            border-radius: 18px;
            box-shadow: 0 28px 60px -15px rgba(7, 30, 73, 0.45);
            opacity: 0;
            transform: translateY(14px) scale(0.97);
            transition: opacity 0.24s ease, transform 0.3s var(--ease-fluid);
        }
        .cfg-modal-overlay.open .cfg-modal-dialog { opacity: 1; transform: translateY(0) scale(1); }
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
        .form-body { padding: 18px 22px 20px; width: 100%; min-width: 0; }
        .form-grid {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 14px 16px;
            width: 100%;
        }
        .form-group { display: flex; flex-direction: column; gap: 6px; min-width: 0; }
        .form-group.full-span { grid-column: 1 / -1; }
        .form-label { font-size: 12.5px; font-weight: 700; color: var(--navy-900); }
        .req { color: #dc2626; }
        .form-control {
            width: 100%;
            min-width: 0;
            height: 40px;
            padding: 0 12px;
            border: 1.5px solid var(--slate-200);
            border-radius: 9px;
            font-family: inherit;
            font-size: 13.5px;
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
            margin-top: 16px;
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
            height: 40px;
            padding: 0 12px;
            border: 1.5px solid var(--slate-200);
            border-radius: 9px;
            background: #f8fafc;
            color: var(--navy-900);
            font-family: inherit;
            font-size: 13.5px;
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
        .eos-opt-main {
            display: inline-flex;
            align-items: center;
            gap: 9px;
            min-width: 0;
        }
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
            background: #ffffff;
            border: 1px solid #cbd9ee;
            border-radius: 12px;
            box-shadow: 0 20px 44px -12px rgba(11, 46, 107, 0.22);
            padding: 5px;
            display: none;
            z-index: 230;
        }
        .eos-select.open .eos-select-menu { display: block; }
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
            background: rgba(6, 26, 62, 0.55);
            backdrop-filter: blur(4px);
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

        .success-toast {
            position: fixed;
            top: 82px;
            right: 24px;
            background: #ecfdf5;
            border: 1px solid #6ee7b7;
            color: #065f46;
            padding: 12px 16px;
            border-radius: 12px;
            font-size: 13.5px;
            font-weight: 600;
            box-shadow: 0 14px 30px -8px rgba(6, 95, 70, 0.28);
            display: flex;
            align-items: center;
            gap: 10px;
            z-index: 250;
            max-width: 420px;
        }
        .success-toast.hide { opacity: 0; transform: translateY(-10px); pointer-events: none; transition: all 0.25s; }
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
            .form-grid { grid-template-columns: 1fr; }
            .cfg-search-wrap { max-width: 100%; flex: 1 1 100%; }
        }
        @media (max-width: 560px) {
            .user-welcome-text, .profile-caret { display: none; }
            .profile-menu-trigger { min-width: 0; max-width: none; padding: 2px; border-radius: 50%; }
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
                <a href="${createLink(controller: 'configuration', action: 'index')}" class="active"><i class="bi bi-sliders"></i> Configuration</a>
            </li>
        </ul>
    </aside>

    <main class="main-canvas">
        <g:if test="${flash.error}">
            <div class="flash-banner">
                <span><i class="bi bi-exclamation-triangle-fill"></i> ${flash.error}</span>
                <button type="button" class="flash-close" onclick="this.parentElement.remove()" aria-label="Dismiss">&times;</button>
            </div>
        </g:if>

        <section class="info-card">
            <div class="cfg-unified-header">
                <div class="cfg-header-top">
                    <div class="title-with-back">
                        <button type="button" class="btn-back-dash" onclick="goBackPage()" aria-label="Go Back" title="Go Back">
                            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                <polyline points="15 18 9 12 15 6"></polyline>
                            </svg>
                        </button>
                        <div>
                            <h1>Configuration</h1>
                        </div>
                    </div>
                    <div>
                        <button type="button" class="btn-add-biz" onclick="toggleAddBizModal(true)">
                            <i class="bi bi-plus-circle-fill"></i> Add Business Type
                        </button>
                    </div>
                </div>

                <div class="cfg-header-filters">
                    <div class="cfg-search-wrap">
                        <i class="bi bi-search"></i>
                        <input type="text" id="cfgSearchInput" class="cfg-search-input" placeholder="Search configured business types..."/>
                    </div>
                    <span class="count-badge" id="cfgCountBadge">${businessTypes?.size() ?: 0} Configured</span>
                </div>
            </div>

            <div class="info-card-body" style="padding: 0;">
                <g:if test="${businessTypes}">
                    <div class="table-wrap" id="cfgTableWrap">
                        <table class="cfg-table" id="cfgTable">
                            <thead>
                                <tr>
                                    <th>Business Type</th>
                                    <th>Customer Details</th>
                                    <th>Copy &amp; Sheet Options</th>
                                    <th>Default Fee (&#8377;)</th>
                                    <th style="text-align: right;">Action</th>
                                </tr>
                            </thead>
                            <tbody>
                                <g:each in="${businessTypes}" var="cfg">
                                    <tr>
                                        <td>
                                            <div class="biz-name-cell">
                                                <span class="biz-icon-box"><i class="bi ${cfg.icon ?: 'bi-briefcase-fill'}"></i></span>
                                                <div>
                                                    <div style="font-weight: 700; color: var(--navy-900);">${cfg.label}</div>
                                                    <div style="font-size: 11.5px; color: var(--slate-500);">
                                                        ${cfg.subLabel ?: 'Service'} &bull; <span class="mono">${cfg.code}</span>
                                                    </div>
                                                </div>
                                            </div>
                                        </td>
                                        <td>
                                            <g:if test="${cfg.requiresCustomer}">
                                                <span class="pill-chip req-cust">Required</span>
                                            </g:if>
                                            <g:elseif test="${cfg.showCustomerOptional}">
                                                <span class="pill-chip">Optional</span>
                                            </g:elseif>
                                            <g:else>
                                                <span class="pill-chip">Walk-in</span>
                                            </g:else>
                                        </td>
                                        <td>
                                            <div style="display: flex; flex-wrap: wrap; gap: 5px;">
                                                <g:if test="${cfg.usesQuantity}">
                                                    <span class="pill-chip qty">Copies &times; Price</span>
                                                </g:if>
                                                <g:if test="${cfg.paperSizesCsv}">
                                                    <span class="pill-chip">${cfg.paperSizesCsv.replace(',', ', ')}</span>
                                                </g:if>
                                                <g:if test="${!cfg.usesQuantity && !cfg.paperSizesCsv}">
                                                    <span style="color: var(--slate-500); font-size: 12px;">Standard Fee</span>
                                                </g:if>
                                            </div>
                                        </td>
                                        <td class="mono" style="font-weight: 600;">
                                            <g:formatNumber number="${cfg.defaultFee ?: 0}" type="number" minFractionDigits="2" maxFractionDigits="2"/>
                                        </td>
                                        <td style="text-align: right;">
                                            <button type="button" class="btn-remove-cfg"
                                                    onclick="openRemoveModal('${createLink(controller: 'configuration', action: 'delete', id: cfg.id)}', '${cfg.label?.encodeAsJavaScript()}')">
                                                <i class="bi bi-trash3"></i> Remove
                                            </button>
                                        </td>
                                    </tr>
                                </g:each>
                            </tbody>
                        </table>
                    </div>
                    <div class="empty-state" id="cfgEmptyFiltered" style="display: none;">No matching business types found</div>
                </g:if>
                <g:else>
                    <div class="empty-state">No business types configured yet. Click <strong>Add Business Type</strong> to create one.</div>
                </g:else>
            </div>
        </section>
    </main>
</div>

<footer class="site-footer">
    <span>&copy; ${new java.text.SimpleDateFormat('yyyy').format(new Date())} EOS. All rights reserved.</span>
</footer>

<!-- Add Business Type Modal -->
<div class="cfg-modal-overlay" id="addBizModal" role="dialog" aria-modal="true" aria-labelledby="addBizTitle">
    <section class="info-card cfg-modal-dialog">
        <div class="approval-card-header">
            <h2 id="addBizTitle"><i class="bi bi-sliders"></i> Add Business Type</h2>
            <button type="button" class="flash-close" style="color: #ffffff; font-size: 20px;" onclick="toggleAddBizModal(false)" aria-label="Close">&times;</button>
        </div>
        <form action="${createLink(controller: 'configuration', action: 'save')}" method="POST" class="form-body" id="addBizForm">
            <div class="form-grid">
                <div class="form-group">
                    <label class="form-label" for="bizLabel">Business Type Name <span class="req">*</span></label>
                    <input type="text" id="bizLabel" name="label" class="form-control" placeholder="e.g. Courier Service, E-Stamp" required maxlength="80"/>
                </div>
                <div class="form-group">
                    <label class="form-label" for="bizSubLabel">Subtitle / Short Tag</label>
                    <input type="text" id="bizSubLabel" name="subLabel" class="form-control" placeholder="e.g. Copies & Price or Name & Mobile" maxlength="80"/>
                </div>
                <div class="form-group">
                    <label class="form-label" for="bizIcon">Icon</label>
                    <select id="bizIcon" name="icon" class="form-control eos-enhance-select">
                        <g:each in="${iconOptions}" var="opt">
                            <option value="${opt.value}" data-icon="${opt.value}">${opt.label}</option>
                        </g:each>
                    </select>
                </div>
                <div class="form-group">
                    <label class="form-label" for="customerMode">Customer Details Mode</label>
                    <select id="customerMode" name="customerMode" class="form-control eos-enhance-select">
                        <option value="WALK_IN" selected>Walk-in (No Customer Details)</option>
                        <option value="OPTIONAL">Optional Name &amp; Mobile</option>
                        <option value="REQUIRED">Required Name &amp; Mobile</option>
                    </select>
                </div>
                <div class="form-group">
                    <label class="form-label" for="defaultFee">Default Fee / Price (&#8377;) <span class="req">*</span></label>
                    <input type="number" id="defaultFee" name="defaultFee" class="form-control" step="0.01" min="0" value="50.00" required/>
                </div>
                <div class="form-group">
                    <label class="form-label" for="paperSizesCsv">Sheet / Paper Sizes (Optional)</label>
                    <input type="text" id="paperSizesCsv" name="paperSizesCsv" class="form-control" placeholder="e.g. A4, A3, A2, A1, Legal"/>
                </div>
                <div class="form-group full-span">
                    <label class="form-label">Work &amp; Sheet Options</label>
                    <div class="check-grid">
                        <label class="check-item">
                            <input type="checkbox" name="usesQuantity" value="true"/> Uses Copies / Quantity &amp; Price Per Copy
                        </label>
                        <label class="check-item">
                            <input type="checkbox" name="includePrintSide" value="true"/> Print Side (Single / Double)
                        </label>
                        <label class="check-item">
                            <input type="checkbox" name="includeColorMode" value="true"/> Color Mode (B&amp;W / Color)
                        </label>
                    </div>
                </div>
                <div class="form-group full-span">
                    <label class="form-label" for="servicesCsv">Service / Work Items (Optional, comma-separated)</label>
                    <input type="text" id="servicesCsv" name="servicesCsv" class="form-control" placeholder="e.g. Standard Service, Express Service (defaults to Business Type Name if blank)"/>
                </div>
            </div>
            <div class="form-footer-actions">
                <button type="button" class="btn-cancel" onclick="toggleAddBizModal(false)">Cancel</button>
                <button type="submit" class="btn-save-cfg">
                    <i class="bi bi-check-circle-fill"></i> Save Business Type
                </button>
            </div>
        </form>
    </section>
</div>

<!-- Remove Confirmation Modal -->
<div class="confirm-backdrop" id="removeConfigModal" role="dialog" aria-modal="true" aria-labelledby="removeModalTitle">
    <div class="confirm-modal">
        <h3 id="removeModalTitle"><i class="bi bi-exclamation-triangle-fill" style="color: #dc2626;"></i> Remove Business Type?</h3>
        <p id="removeModalMessage">Are you sure you want to remove this business type from Job Order creation?</p>
        <div class="confirm-actions">
            <button type="button" class="btn-cancel" onclick="closeRemoveModal()">Cancel</button>
            <form id="removeConfigForm" method="POST" style="margin: 0;">
                <button type="submit" class="btn-remove-cfg" style="background: #dc2626; color: #ffffff; border-color: #dc2626; padding: 8px 16px;">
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

    var addBizModalTimer = null;
    function toggleAddBizModal(open) {
        var modal = document.getElementById('addBizModal');
        if (!modal) return;
        var willOpen = (typeof open === 'boolean') ? open : !modal.classList.contains('open');
        closeAllEosSelects();
        if (addBizModalTimer) {
            clearTimeout(addBizModalTimer);
            addBizModalTimer = null;
        }
        if (willOpen) {
            modal.style.display = 'flex';
            modal.offsetHeight;
            modal.classList.add('open');
            document.body.style.overflow = 'hidden';
            var inp = document.getElementById('bizLabel');
            if (inp) inp.focus();
        } else {
            modal.classList.remove('open');
            document.body.style.overflow = '';
            addBizModalTimer = setTimeout(function() {
                if (!modal.classList.contains('open')) modal.style.display = '';
            }, 260);
        }
    }

    var addBizModalEl = document.getElementById('addBizModal');
    if (addBizModalEl) {
        addBizModalEl.addEventListener('click', function(e) {
            if (e.target === addBizModalEl) toggleAddBizModal(false);
        });
    }

    function openRemoveModal(actionUrl, label) {
        var modal = document.getElementById('removeConfigModal');
        var form = document.getElementById('removeConfigForm');
        var msg = document.getElementById('removeModalMessage');
        if (form) form.action = actionUrl;
        if (msg) msg.textContent = 'Remove "' + (label || 'this business type') + '" from available Job Order business types?';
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
        wrap.className = 'eos-select';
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

        function renderOptions() {
            menu.innerHTML = '';
            var selectedOpt = selectEl.options[selectEl.selectedIndex];
            for (var i = 0; i < selectEl.options.length; i++) {
                (function(opt) {
                    var btn = document.createElement('button');
                    btn.type = 'button';
                    btn.className = 'eos-select-option' + (opt.selected ? ' is-selected' : '');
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
                        selectEl.value = opt.value;
                        selectEl.dispatchEvent(new Event('change', { bubbles: true }));
                        closeAllEosSelects();
                    });
                    menu.appendChild(btn);
                })(selectEl.options[i]);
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
            var willOpen = !wrap.classList.contains('open');
            closeAllEosSelects(wrap);
            wrap.classList.toggle('open', willOpen);
        });
        selectEl.addEventListener('change', renderOptions);

        wrap.appendChild(trigger);
        wrap.appendChild(menu);
        eosSelectInstances.push(wrap);
        renderOptions();
    }

    var enhanceTargets = document.querySelectorAll('.eos-enhance-select');
    for (var s = 0; s < enhanceTargets.length; s++) {
        initEosSelect(enhanceTargets[s]);
    }

    document.addEventListener('click', function(e) {
        if (!e.target.closest('.eos-select')) closeAllEosSelects();
        var wrap = document.getElementById('profileMenuWrap');
        if (wrap && !wrap.contains(e.target)) closeProfileMenu();
    });

    document.addEventListener('keydown', function(e) {
        if (e.key === 'Escape') {
            if (closeAllEosSelects()) return;
            closeRemoveModal();
            toggleAddBizModal(false);
        }
    });

    var cfgSearchInput = document.getElementById('cfgSearchInput');
    var cfgRows = document.querySelectorAll('#cfgTable tbody tr');
    var cfgTableWrap = document.getElementById('cfgTableWrap');
    var cfgEmptyFiltered = document.getElementById('cfgEmptyFiltered');
    var cfgCountBadge = document.getElementById('cfgCountBadge');
    if (cfgSearchInput) {
        cfgSearchInput.addEventListener('input', function() {
            var q = cfgSearchInput.value.trim().toLowerCase();
            var visible = 0;
            for (var i = 0; i < cfgRows.length; i++) {
                var txt = (cfgRows[i].textContent || '').toLowerCase();
                var show = !q || txt.indexOf(q) !== -1;
                cfgRows[i].style.display = show ? '' : 'none';
                if (show) visible++;
            }
            if (cfgCountBadge) {
                cfgCountBadge.textContent = q ? (visible + ' of ' + cfgRows.length) : (cfgRows.length + ' Configured');
            }
            if (cfgTableWrap && cfgEmptyFiltered) {
                cfgTableWrap.style.display = visible > 0 ? '' : 'none';
                cfgEmptyFiltered.style.display = visible > 0 ? 'none' : '';
            }
        });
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
        toastTimer = setTimeout(function() { toast.classList.remove('show'); }, 2200);
    }

    function dismissSuccessToast() {
        var el = document.getElementById('successToast');
        if (el) el.classList.add('hide');
    }
    if (document.getElementById('successToast')) {
        setTimeout(dismissSuccessToast, 3500);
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
        window.addEventListener('pageshow', function() {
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

</body>
</html>
