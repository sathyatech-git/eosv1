<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1"/>
    <title>Job Orders | EOS</title>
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
            --teal-500: #0d9488;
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
            --bg-canvas: #eef4fc;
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
        h1, h2, h3, h4, .brand-title {
            font-family: var(--font-display);
            letter-spacing: -0.02em;
        }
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
            z-index: 110;
            max-width: 420px;
            animation: jobFadeUp 0.32s var(--ease-fluid);
            transition: opacity 0.28s var(--ease-fluid), transform 0.28s var(--ease-fluid);
        }
        .success-toast.hide { opacity: 0; transform: translateY(-10px) scale(0.96); pointer-events: none; }
        @keyframes jobFadeUp {
            from { opacity: 0; transform: translateY(12px); }
            to { opacity: 1; transform: translateY(0); }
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
        .sidebar-menu { list-style: none; padding: 0; margin: 0; }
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

        .main-canvas {
            flex: 1;
            padding: 24px 26px 28px;
            min-width: 0;
            display: flex;
            flex-direction: column;
            gap: 20px;
        }

        .flash-banner {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 12px;
            padding: 12px 16px;
            border-radius: 12px;
            background: #ecfdf5;
            border: 1px solid #a7f3d0;
            color: #065f46;
            font-size: 13.5px;
            font-weight: 600;
        }
        .flash-banner.error { background: #fef2f2; border-color: #fecaca; color: #b91c1c; }
        .flash-close {
            background: none;
            border: none;
            font-size: 18px;
            cursor: pointer;
            color: inherit;
            opacity: 0.7;
        }
        .flash-close:hover { opacity: 1; }

        /* Top Page Action Bar */
        .page-top-bar {
            background: linear-gradient(125deg, #0b2e6b 0%, #144eb0 58%, #1a66db 100%);
            border-radius: 16px;
            padding: 22px 26px;
            color: #ffffff;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 16px;
            flex-wrap: wrap;
            box-shadow: 0 12px 28px -12px rgba(11, 46, 107, 0.48);
        }
        .page-top-bar h1 {
            margin: 0 0 4px 0;
            font-size: 22px;
            font-weight: 800;
            letter-spacing: -0.02em;
        }
        .page-top-bar p { margin: 0; font-size: 13.5px; color: #dbeafe; }
        .title-with-back { display: flex; align-items: center; gap: 12px; }
        .top-actions-wrap { display: flex; align-items: center; gap: 10px; flex-wrap: wrap; }

        .btn-create-job {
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
        .btn-create-job:hover { filter: brightness(1.06); transform: translateY(-1px); }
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

        .info-card {
            background: #ffffff;
            border: 1px solid var(--slate-200);
            border-radius: 16px;
            overflow: visible;
            box-shadow: 0 6px 18px -10px rgba(15, 23, 42, 0.1);
        }
        .approval-card-header {
            background: linear-gradient(90deg, #0b2e6b 0%, #1248a3 100%);
            color: #ffffff;
            padding: 12px 18px;
            border-radius: 15px 15px 0 0;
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

        /* Create Job Order Popup Modal */
        .job-modal-overlay {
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
            transition: opacity 0.26s ease;
            z-index: 200;
        }
        .job-modal-overlay.open {
            display: flex;
            opacity: 1;
            pointer-events: auto;
        }
        .job-modal-dialog {
            width: 100%;
            max-width: 760px;
            min-width: 0;
            margin: auto;
            border-radius: 18px;
            box-shadow: 0 28px 60px -15px rgba(7, 30, 73, 0.45);
            opacity: 0;
            transform: translateY(16px) scale(0.96);
            transition: opacity 0.26s ease, transform 0.34s var(--ease-fluid);
            will-change: transform, opacity;
        }
        .job-modal-overlay.open .job-modal-dialog {
            opacity: 1;
            transform: translateY(0) scale(1);
        }
        .form-body {
            padding: 18px 22px 20px;
            width: 100%;
            min-width: 0;
        }
        .biz-type-section {
            margin-bottom: 14px;
            width: 100%;
            min-width: 0;
        }
        .biz-type-top {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 10px;
            flex-wrap: wrap;
            min-width: 0;
        }
        .biz-search-wrap {
            position: relative;
            display: flex;
            align-items: center;
            flex: 1 1 300px;
            width: 100%;
            min-width: 0;
            max-width: 420px;
        }
        .biz-search-wrap i.bi-search {
            position: absolute;
            left: 10px;
            color: var(--slate-400);
            font-size: 12.5px;
            pointer-events: none;
        }
        .biz-search-input {
            width: 100%;
            height: 32px;
            padding: 0 28px 0 30px;
            border: 1.5px solid var(--slate-200);
            border-radius: 999px;
            background: #f8fbff;
            color: var(--navy-900);
            font-family: inherit;
            font-size: 12px;
            font-weight: 500;
            outline: none;
            transition: border-color 0.2s ease, background-color 0.2s ease, box-shadow 0.2s ease;
        }
        .biz-search-input:focus {
            border-color: var(--blue-600);
            background: #ffffff;
            box-shadow: 0 0 0 3px rgba(18, 84, 196, 0.1);
        }
        .biz-search-clear {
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
        .biz-search-clear.show { display: inline-flex; }
        .biz-carousel-wrap {
            display: flex;
            align-items: center;
            gap: 8px;
            margin-top: 8px;
            width: 100%;
            min-width: 0;
        }
        .biz-nav-btn {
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
        .biz-nav-btn:hover:not(:disabled) {
            border-color: var(--blue-600);
            background: #eff6ff;
            color: var(--blue-600);
        }
        .biz-nav-btn:active:not(:disabled) { transform: scale(0.93); }
        .biz-nav-btn:disabled {
            opacity: 0.38;
            cursor: default;
            box-shadow: none;
        }
        .biz-type-carousel {
            display: flex;
            align-items: stretch;
            flex-wrap: nowrap;
            gap: 8px;
            flex: 1 1 0%;
            width: 0;
            min-width: 0;
            overflow-x: auto;
            scroll-behavior: smooth;
            padding: 2px 1px 4px;
            scrollbar-width: none;
        }
        .biz-type-carousel::-webkit-scrollbar { display: none; }
        .biz-type-card {
            flex: 0 0 auto;
            border: 1.5px solid var(--slate-200);
            border-radius: 11px;
            background: #f8fbff;
            padding: 8px 11px;
            display: inline-flex;
            align-items: center;
            gap: 8px;
            cursor: pointer;
            text-align: left;
            font-family: inherit;
            transition: border-color 0.2s ease, background-color 0.2s ease, box-shadow 0.2s ease, transform 0.2s var(--ease-fluid);
        }
        .biz-type-card.is-hidden { display: none; }
        .biz-type-card:hover {
            border-color: #93b8f3;
            background: #ffffff;
            transform: translateY(-1px);
        }
        .biz-type-card.active {
            border-color: var(--blue-600);
            background: #eff6ff;
            box-shadow: 0 6px 16px -8px rgba(18, 84, 196, 0.35);
        }
        .biz-type-icon {
            width: 30px;
            height: 30px;
            border-radius: 8px;
            background: #e2ecf9;
            color: var(--blue-600);
            display: inline-flex;
            align-items: center;
            justify-content: center;
            font-size: 14px;
            flex-shrink: 0;
            transition: background-color 0.2s ease, color 0.2s ease;
        }
        .biz-type-card.active .biz-type-icon {
            background: linear-gradient(135deg, #165bc9, #0b2e6b);
            color: #ffffff;
        }
        .biz-type-meta { min-width: 0; white-space: nowrap; }
        .biz-type-meta strong {
            display: block;
            font-size: 12px;
            font-weight: 700;
            color: var(--navy-900);
            line-height: 1.2;
        }
        .biz-type-meta span {
            display: block;
            font-size: 10.5px;
            color: var(--slate-500);
            margin-top: 1px;
        }
        .biz-type-empty {
            font-size: 12px;
            font-weight: 600;
            color: var(--slate-500);
            padding: 8px 12px;
            display: none;
            white-space: nowrap;
        }
        .biz-badge {
            display: inline-flex;
            align-items: center;
            gap: 4px;
            padding: 2px 7px;
            border-radius: 6px;
            font-size: 10.5px;
            font-weight: 700;
            background: #eef4fc;
            color: var(--blue-600);
            border: 1px solid #d5e4fa;
            margin-bottom: 3px;
        }
        .biz-badge.photocopy, .biz-badge.printout, .biz-badge.lamination, .biz-badge.photos, .biz-badge.book_binding, .biz-badge.printing_jobs, .biz-badge.xerox_print { background: #fff7ed; color: #c2410c; border-color: #fed7aa; }
        .biz-badge.document_preparing, .biz-badge.scan_dtp { background: #f5f3ff; color: #6d28d9; border-color: #ddd6fe; }
        .biz-badge.bill_payments, .biz-badge.online_services, .biz-badge.ticket_booking, .biz-badge.money_transfer, .biz-badge.online_application { background: #ecfeff; color: #0e7490; border-color: #a5f3fc; }
        .form-grid {
            display: grid;
            grid-template-columns: repeat(3, minmax(0, 1fr));
            gap: 14px 16px;
            width: 100%;
        }
        .form-group {
            display: flex;
            flex-direction: column;
            gap: 6px;
            min-width: 0;
        }
        .form-group.full-span { grid-column: 1 / -1; }
        .form-label {
            font-size: 12.5px;
            font-weight: 700;
            color: var(--navy-900);
        }
        .req { color: #dc2626; }
        .form-control {
            width: 100%;
            max-width: 100%;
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
        textarea.form-control { height: 74px; padding: 10px 12px; resize: vertical; }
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
        .btn-save-job {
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
        .btn-save-job:hover { filter: brightness(1.06); }
        .btn-save-job:disabled,
        .btn-save-job.is-submitting,
        .btn-mini:disabled,
        .btn-mini.is-submitting {
            opacity: 0.72;
            cursor: not-allowed;
            pointer-events: none;
            transform: none;
        }
        @keyframes btnSpin {
            to { transform: rotate(360deg); }
        }
        .btn-spin {
            display: inline-block;
            animation: btnSpin 0.7s linear infinite;
        }

        /* Filter & Table */
        .count-badge {
            background: #f97316;
            color: #ffffff;
            font-size: 11.5px;
            font-weight: 700;
            padding: 4px 10px;
            border-radius: 999px;
            white-space: nowrap;
        }
        .hdr-filter-bar {
            display: flex;
            align-items: center;
            gap: 8px;
            flex-wrap: wrap;
        }
        .hdr-search-wrap {
            position: relative;
            display: flex;
            align-items: center;
        }
        .hdr-search-wrap i.bi-search {
            position: absolute;
            left: 11px;
            color: rgba(219, 234, 254, 0.85);
            font-size: 12.5px;
            pointer-events: none;
        }
        .hdr-search-input {
            width: 225px;
            height: 32px;
            padding: 0 28px 0 30px;
            border: 1px solid rgba(255, 255, 255, 0.28);
            border-radius: 999px;
            background: rgba(255, 255, 255, 0.14);
            color: #ffffff;
            font-family: inherit;
            font-size: 12px;
            font-weight: 500;
            outline: none;
            transition: background-color 0.2s ease, border-color 0.2s ease, width 0.24s var(--ease-fluid);
        }
        .hdr-search-input::placeholder {
            color: rgba(219, 234, 254, 0.78);
        }
        .hdr-search-input:focus {
            background: rgba(255, 255, 255, 0.22);
            border-color: rgba(255, 255, 255, 0.65);
        }
        .hdr-search-clear {
            position: absolute;
            right: 7px;
            width: 18px;
            height: 18px;
            border: none;
            border-radius: 50%;
            background: rgba(255, 255, 255, 0.24);
            color: #ffffff;
            font-size: 12px;
            line-height: 1;
            display: none;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            padding: 0;
            transition: background-color 0.16s ease;
        }
        .hdr-search-clear:hover { background: rgba(255, 255, 255, 0.38); }
        .hdr-search-clear.show { display: inline-flex; }
        .hdr-search-suggest-menu {
            position: absolute;
            top: calc(100% + 7px);
            left: 0;
            width: min(360px, calc(100vw - 28px));
            max-height: 290px;
            overflow-y: auto;
            background: #ffffff;
            border: 1px solid #cbd9ee;
            border-radius: 14px;
            box-shadow: 0 22px 46px -12px rgba(11, 46, 107, 0.28), 0 4px 12px -2px rgba(11, 46, 107, 0.08);
            padding: 6px;
            display: none;
            opacity: 0;
            pointer-events: none;
            transform: translateY(-4px) scale(0.97);
            transform-origin: top left;
            transition: opacity 0.18s var(--ease-fluid), transform 0.24s var(--ease-fluid);
            scrollbar-width: thin;
            scrollbar-color: #cbd9ee transparent;
            z-index: 230;
        }
        .hdr-search-suggest-menu.open {
            display: block;
            opacity: 1;
            pointer-events: auto;
            transform: translateY(0) scale(1);
        }
        .hdr-suggest-head {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 8px;
            padding: 4px 8px 6px;
            font-size: 10.5px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.04em;
            color: var(--slate-500);
            border-bottom: 1px solid #eef3fb;
            margin-bottom: 4px;
        }
        .hdr-suggest-item {
            width: 100%;
            border: none;
            background: transparent;
            border-radius: 9px;
            padding: 7px 9px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 10px;
            text-align: left;
            font-family: inherit;
            cursor: pointer;
            transition: background-color 0.14s ease;
        }
        .hdr-suggest-item:hover,
        .hdr-suggest-item.is-active {
            background: #eef4fc;
        }
        .hdr-suggest-main {
            min-width: 0;
            flex: 1;
            display: flex;
            flex-direction: column;
            gap: 2px;
        }
        .hdr-suggest-title {
            font-size: 12.5px;
            font-weight: 600;
            color: var(--navy-900);
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }
        .hdr-suggest-title strong {
            color: var(--blue-600);
            font-weight: 800;
            background: #e2eeff;
            border-radius: 3px;
            padding: 0 2px;
        }
        .hdr-suggest-sub {
            font-size: 11px;
            color: var(--slate-500);
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }
        .hdr-suggest-badges {
            display: inline-flex;
            align-items: center;
            gap: 4px;
            flex-shrink: 0;
            flex-wrap: wrap;
            justify-content: flex-end;
        }
        .hdr-suggest-kind {
            font-size: 10px;
            font-weight: 700;
            color: var(--slate-600);
            background: #f1f5f9;
            border-radius: 5px;
            padding: 2px 6px;
        }
        .hdr-suggest-status {
            font-size: 10px;
            font-weight: 700;
            border-radius: 999px;
            padding: 2px 7px;
            white-space: nowrap;
        }
        .hdr-suggest-status.pending { background: #fff7ed; color: #c2410c; border: 1px solid #fed7aa; }
        .hdr-suggest-status.in_progress { background: #eff6ff; color: #1d4ed8; border: 1px solid #bfdbfe; }
        .hdr-suggest-status.completed { background: #ecfdf5; color: #15803d; border: 1px solid #bbf7d0; }
        .hdr-suggest-empty {
            padding: 12px 10px;
            font-size: 12px;
            color: var(--slate-500);
            text-align: center;
        }
        .btn-reset-filters {
            height: 32px;
            padding: 0 11px;
            border-radius: 999px;
            border: 1px solid rgba(255, 255, 255, 0.3);
            background: rgba(255, 255, 255, 0.14);
            color: #ffffff;
            font-family: inherit;
            font-size: 11.5px;
            font-weight: 700;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 5px;
            cursor: pointer;
            white-space: nowrap;
            transition: background-color 0.2s ease, border-color 0.2s ease, opacity 0.2s ease;
        }
        .btn-reset-filters:hover:not(:disabled) {
            background: rgba(255, 255, 255, 0.26);
            border-color: rgba(255, 255, 255, 0.7);
        }
        .btn-reset-filters:disabled {
            display: none;
        }

        /* Custom Website-Styled Dropdown Component */
        .eos-select {
            position: relative;
            width: 100%;
            min-width: 0;
        }
        .hdr-filter-bar .eos-select {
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
            width: 100%;
            max-width: 100%;
            min-width: 0;
            height: 36px;
            padding: 0 11px 0 12px;
            border: 1.5px solid var(--slate-200);
            border-radius: 10px;
            background: #ffffff;
            color: var(--navy-900);
            font-family: inherit;
            font-size: 13px;
            font-weight: 600;
            display: inline-flex;
            align-items: center;
            justify-content: space-between;
            gap: 8px;
            cursor: pointer;
            text-align: left;
            outline: none;
            transition: border-color 0.22s ease, background-color 0.22s ease, box-shadow 0.22s ease;
        }
        .hdr-filter-bar .eos-select-trigger {
            width: auto;
            max-width: 195px;
            height: 32px;
            padding: 0 11px;
            border: 1px solid rgba(255, 255, 255, 0.28);
            border-radius: 999px;
            background: rgba(255, 255, 255, 0.14);
            color: #ffffff;
            font-size: 12px;
            font-weight: 700;
            gap: 7px;
        }
        .hdr-filter-bar .eos-select-trigger:hover,
        .hdr-filter-bar .eos-select.open .eos-select-trigger,
        .hdr-filter-bar .eos-select-trigger:focus-visible {
            background: rgba(255, 255, 255, 0.24);
            border-color: rgba(255, 255, 255, 0.72);
            box-shadow: none;
        }
        .hdr-filter-bar .eos-select-caret,
        .hdr-filter-bar .eos-select.open .eos-select-caret {
            color: #ffffff;
            font-size: 11px;
        }
        .form-body .eos-select-trigger {
            height: 40px;
            border-radius: 9px;
            background: #f8fafc;
            font-size: 13.5px;
            font-weight: 500;
        }
        .eos-select-trigger:hover {
            border-color: #93b8f3;
            background: #ffffff;
        }
        .eos-select.open .eos-select-trigger,
        .eos-select-trigger:focus-visible {
            border-color: var(--blue-600);
            background: #ffffff;
            box-shadow: 0 0 0 3px rgba(18, 84, 196, 0.12);
        }
        .eos-select.is-invalid .eos-select-trigger {
            border-color: #dc2626;
            box-shadow: 0 0 0 3px rgba(220, 38, 38, 0.12);
        }
        .eos-select-label {
            display: inline-flex;
            align-items: center;
            gap: 7px;
            flex: 1;
            min-width: 0;
            overflow: hidden;
        }
        .eos-select-text {
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }
        .eos-select-trigger.is-placeholder .eos-select-text {
            color: var(--slate-400);
            font-weight: 400;
        }
        .eos-select-caret {
            font-size: 12px;
            color: var(--slate-500);
            flex-shrink: 0;
            transition: transform 0.24s var(--ease-fluid), color 0.2s ease;
        }
        .eos-select.open .eos-select-caret {
            transform: rotate(180deg);
            color: var(--blue-600);
        }
        .eos-select-menu {
            position: absolute;
            top: calc(100% + 6px);
            left: 0;
            min-width: 100%;
            width: max-content;
            max-width: min(260px, calc(100vw - 32px));
            max-height: 230px;
            overflow-y: auto;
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
            scrollbar-width: thin;
            scrollbar-color: #cbd9ee transparent;
            z-index: 220;
        }
        .eos-select.open .eos-select-menu {
            display: block;
            opacity: 1;
            pointer-events: auto;
            transform: translateY(0) scale(1);
        }
        .form-body .eos-select-menu {
            width: 100%;
            min-width: 100%;
            max-width: 100%;
        }
        .form-body .eos-select-option {
            white-space: normal;
            line-height: 1.3;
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
        .eos-select-option:hover {
            background: var(--sky-bg);
            color: var(--navy-900);
        }
        .eos-select-option.is-selected {
            background: #e8f1ff;
            color: var(--blue-600);
            font-weight: 700;
        }
        .eos-select-option i {
            font-size: 14px;
            opacity: 0;
            flex-shrink: 0;
        }
        .eos-select-option.is-selected i {
            opacity: 1;
        }

        .table-wrap { width: 100%; overflow-x: auto; border-radius: 0 0 15px 15px; }
        @media (min-width: 901px) {
            .table-wrap { max-height: calc(100vh - 305px); overflow-y: auto; }
            .jobs-table th { position: sticky; top: 0; z-index: 2; }
        }
        .jobs-table { width: 100%; border-collapse: collapse; font-size: 13px; }
        .jobs-table th {
            text-align: left;
            padding: 11px 16px;
            background: #f8fbff;
            color: var(--slate-600);
            font-size: 11.5px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.04em;
            border-bottom: 1px solid var(--slate-200);
        }
        .jobs-table td {
            padding: 12px 16px;
            border-bottom: 1px solid var(--slate-100);
            vertical-align: middle;
        }
        .jobs-table tr:last-child td { border-bottom: none; }

        .status-pill {
            display: inline-flex;
            align-items: center;
            padding: 3px 10px;
            border-radius: 999px;
            font-size: 11px;
            font-weight: 700;
        }
        .status-pill.pending { background: #fff7ed; color: #c2410c; border: 1px solid #fed7aa; }
        .status-pill.in_progress { background: #eff6ff; color: #1d4ed8; border: 1px solid #bfdbfe; }
        .status-pill.completed { background: #ecfdf5; color: #15803d; border: 1px solid #bbf7d0; }
        .status-pill.cancelled { background: #fef2f2; color: #b91c1c; border: 1px solid #fecaca; }

        .priority-pill {
            display: inline-flex;
            padding: 2px 8px;
            border-radius: 6px;
            font-size: 11px;
            font-weight: 700;
            background: #f1f5f9;
            color: var(--slate-600);
        }
        .priority-pill.urgent { background: #fef2f2; color: #dc2626; border: 1px solid #fecaca; }

        .row-actions { display: inline-flex; gap: 6px; flex-wrap: wrap; justify-content: flex-end; }
        .btn-mini {
            border: none;
            padding: 5px 10px;
            border-radius: 7px;
            font-size: 11.5px;
            font-weight: 700;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 4px;
        }
        .btn-mini.start { background: #eff6ff; color: #1d4ed8; border: 1px solid #bfdbfe; }
        .btn-mini.complete { background: #16a34a; color: #ffffff; }
        .btn-mini.del { background: #fef2f2; color: #dc2626; border: 1px solid #fecaca; }
        .btn-mini:hover { filter: brightness(0.95); }

        .empty-state {
            text-align: center;
            padding: 30px 16px;
            color: var(--slate-500);
            font-size: 13.5px;
        }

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
            .form-grid { grid-template-columns: repeat(2, minmax(0, 1fr)); }
            .biz-search-wrap { flex: 1 1 100%; width: 100%; max-width: 100%; }
            .hdr-search-wrap { flex: 1 1 180px; }
            .hdr-search-input { width: 100%; }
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
            .job-modal-overlay { padding: 12px; }
            .form-body { padding: 16px; }
        }
        @media (max-width: 560px) {
            .form-grid { grid-template-columns: minmax(0, 1fr); }
            .user-welcome-text, .profile-caret { display: none; }
            .profile-menu-trigger { min-width: 0; max-width: none; padding: 2px; border-radius: 50%; }
            .profile-dropdown {
                width: min(244px, calc(100vw - 28px));
                min-width: 224px;
                border-radius: 19px;
                transform-origin: calc(100% - 19px) 19px;
            }
            .profile-dropdown-header-btn { min-height: 40px; padding: 5px 10px 5px 5px; }
            .hdr-search-wrap { flex: 1 1 100%; }
        }
        @media (prefers-reduced-motion: reduce) {
            *, *::before, *::after {
                animation-duration: 0.01ms !important;
                animation-iteration-count: 1 !important;
                transition-duration: 0.01ms !important;
            }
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
                <a href="${createLink(controller: 'jobOrder', action: 'index')}" class="active"><i class="bi bi-clipboard-check-fill"></i> Job Orders</a>
            </li>
            <li class="sidebar-item">
                <a href="javascript:void(0)" onclick="showPreviewToast('My Services')"><i class="bi bi-card-list"></i> My Services</a>
            </li>
            <li class="sidebar-item">
                <a href="javascript:void(0)" onclick="showPreviewToast('Applications')"><i class="bi bi-file-earmark-text"></i> Applications</a>
            </li>
        </ul>
    </aside>

    <main class="main-canvas">
        <g:if test="${flash.error}">
            <div class="flash-banner error">
                <span><i class="bi bi-exclamation-triangle-fill"></i> ${flash.error}</span>
                <button type="button" class="flash-close" onclick="this.parentElement.remove()" aria-label="Dismiss">&times;</button>
            </div>
        </g:if>

        <!-- Top of the page: Back arrow + Job Listing title + Create Job Order button -->
        <section class="page-top-bar">
            <div class="title-with-back">
                <button type="button" class="btn-back-dash" onclick="goBackPage()" aria-label="Go Back" title="Go Back">
                    <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                        <polyline points="15 18 9 12 15 6"></polyline>
                    </svg>
                </button>
                <div>
                    <h1>Job Orders Listing</h1>
                    <p>
                        <g:if test="${shop}">
                            ${shop.shopName} &bull; Center Code: <span class="mono">${shop.shopCode}</span>
                        </g:if>
                        <g:else>
                            All E-Sevai Center Job Orders
                        </g:else>
                    </p>
                </div>
            </div>
            <div class="top-actions-wrap">
                <button type="button" id="topCreateJobBtn" class="btn-create-job" onclick="toggleJobOrderForm(true)">
                    <i class="bi bi-plus-circle-fill"></i> Create Job Order
                </button>
            </div>
        </section>

        <!-- Job Listing Table -->
        <section class="info-card">
            <div class="approval-card-header">
                <h2><i class="bi bi-list-task"></i> Job Orders</h2>
                <div class="hdr-filter-bar" aria-label="Filter job orders">
                    <div class="hdr-search-wrap" id="jobSearchWrap">
                        <i class="bi bi-search"></i>
                        <input type="text" id="jobSearchFilter" class="hdr-search-input" placeholder="Search Job, Customer, Mobile..." autocomplete="off" aria-autocomplete="list" aria-controls="jobSearchSuggestions" aria-expanded="false"/>
                        <button type="button" id="jobSearchClearBtn" class="hdr-search-clear" aria-label="Clear search">&times;</button>
                        <div class="hdr-search-suggest-menu" id="jobSearchSuggestions" role="listbox"></div>
                    </div>
                    <select id="jobBusinessFilter" class="eos-enhance-select" aria-label="Filter by business type">
                        <option value="ALL" selected>All Types</option>
                        <g:each in="${businessTypes}" var="entry">
                            <option value="${entry.key}">${entry.value.label}</option>
                        </g:each>
                    </select>
                    <select id="jobStatusFilter" class="eos-enhance-select" aria-label="Filter job orders by status">
                        <option value="ALL" selected>All Status</option>
                        <option value="PENDING">Pending</option>
                        <option value="IN_PROGRESS">In Progress</option>
                        <option value="COMPLETED">Completed</option>
                    </select>
                    <select id="jobPriorityFilter" class="eos-enhance-select" aria-label="Filter by priority">
                        <option value="ALL" selected>All Priorities</option>
                        <option value="NORMAL">Normal</option>
                        <option value="URGENT">Urgent</option>
                    </select>
                    <select id="jobServiceFilter" class="eos-enhance-select" aria-label="Filter by service type">
                        <option value="ALL" selected>All Services</option>
                        <g:each in="${serviceTypes}" var="svc">
                            <option value="${svc}">${svc}</option>
                        </g:each>
                    </select>
                    <button type="button" id="clearJobFiltersBtn" class="btn-reset-filters" disabled>
                        <i class="bi bi-arrow-counterclockwise"></i> Reset
                    </button>
                    <span class="count-badge" id="jobCountBadge">${jobOrders?.size() ?: 0} Total</span>
                </div>
            </div>

            <div class="info-card-body" style="padding: 0;">
                <g:if test="${jobOrders}">
                    <div class="table-wrap" id="jobsTableWrap">
                        <table class="jobs-table" id="jobOrdersTable">
                            <thead>
                                <tr>
                                    <th>Job No</th>
                                    <th>Customer</th>
                                    <th>Service</th>
                                    <th>Priority</th>
                                    <th>Fee (₹)</th>
                                    <th>Status</th>
                                    <th style="text-align: right;">Action</th>
                                </tr>
                            </thead>
                            <tbody>
                                <g:each in="${jobOrders}" var="job">
                                    <g:set var="jobBiz" value="${job.businessType ?: 'E_SEVAI'}"/>
                                    <g:set var="jobBizLabel" value="${businessTypes[jobBiz]?.label ?: legacyBusinessLabels[jobBiz] ?: 'Job Service'}"/>
                                    <tr data-business="${jobBiz}" data-business-label="${jobBizLabel}" data-status="${job.status}" data-priority="${job.priority ?: 'NORMAL'}" data-service="${job.serviceName}" data-job-number="${job.jobNumber}" data-customer="${job.customerName ?: 'Walk-in Customer'}" data-mobile="${job.customerMobile ?: ''}" data-paper-size="${job.paperSize ?: ''}">
                                        <td>
                                            <div class="mono" style="font-weight: 700; color: var(--navy-900);">${job.jobNumber}</div>
                                            <div style="font-size: 11.5px; color: var(--slate-500);">
                                                <g:formatDate date="${job.dateCreated}" format="dd MMM yyyy"/>
                                            </div>
                                        </td>
                                        <td>
                                            <div style="font-weight: 600;">${job.customerName ?: 'Walk-in Customer'}</div>
                                            <g:if test="${job.customerMobile}">
                                                <div style="font-size: 12px; color: var(--slate-500);">${job.customerMobile}</div>
                                            </g:if>
                                            <g:else>
                                                <div style="font-size: 11.5px; color: var(--slate-400);">Walk-in counter</div>
                                            </g:else>
                                        </td>
                                        <td>
                                            <span class="biz-badge ${jobBiz.toLowerCase()}">${businessTypes[jobBiz]?.label ?: legacyBusinessLabels[jobBiz] ?: 'Job Service'}</span>
                                            <div style="font-weight: 600;">${job.serviceName}</div>
                                            <g:if test="${job.paperSize || job.printSide || job.colorMode}">
                                                <div style="font-size: 11.5px; color: var(--slate-600); font-weight: 600;">
                                                    ${[job.paperSize, job.printSide, job.colorMode].findAll { it }.join(' • ')}
                                                </div>
                                            </g:if>
                                            <g:if test="${job.quantity != null}">
                                                <div style="font-size: 12px; color: var(--blue-600); font-weight: 600;">
                                                    ${job.quantity} ${job.quantity == 1 ? 'copy' : 'copies'} &times; &#8377;<g:formatNumber number="${job.unitPrice ?: 0}" type="number" minFractionDigits="2" maxFractionDigits="2"/>
                                                </div>
                                            </g:if>
                                            <g:if test="${job.remarks}">
                                                <div style="font-size: 12px; color: var(--slate-500);">${job.remarks}</div>
                                            </g:if>
                                        </td>
                                        <td>
                                            <span class="priority-pill ${job.priority == 'URGENT' ? 'urgent' : ''}">${job.priority}</span>
                                        </td>
                                        <td class="mono" style="font-weight: 600;">
                                            <g:formatNumber number="${job.feeAmount}" type="number" minFractionDigits="2" maxFractionDigits="2"/>
                                        </td>
                                        <td>
                                            <span class="status-pill ${job.status?.toLowerCase()}">${job.status?.replace('_', ' ')}</span>
                                        </td>
                                        <td style="text-align: right;">
                                            <div class="row-actions">
                                                <g:if test="${job.status == 'PENDING'}">
                                                    <form action="${createLink(controller: 'jobOrder', action: 'updateStatus', id: job.id)}" method="POST" style="margin: 0;">
                                                        <input type="hidden" name="status" value="IN_PROGRESS"/>
                                                        <button type="submit" class="btn-mini start">Start</button>
                                                    </form>
                                                </g:if>
                                                <g:if test="${job.status != 'COMPLETED'}">
                                                    <form action="${createLink(controller: 'jobOrder', action: 'updateStatus', id: job.id)}" method="POST" style="margin: 0;">
                                                        <input type="hidden" name="status" value="COMPLETED"/>
                                                        <button type="submit" class="btn-mini complete">Complete</button>
                                                    </form>
                                                </g:if>
                                                <form action="${createLink(controller: 'jobOrder', action: 'delete', id: job.id)}" method="POST" style="margin: 0;">
                                                    <button type="submit" class="btn-mini del">Delete</button>
                                                </form>
                                            </div>
                                        </td>
                                    </tr>
                                </g:each>
                            </tbody>
                        </table>
                    </div>
                    <div class="empty-state" id="jobFilteredEmptyState" style="display: none;">No records found</div>
                </g:if>
                <g:else>
                    <div class="empty-state">No records found</div>
                </g:else>
            </div>
        </section>
    </main>
</div>

<footer class="site-footer">
    <span>&copy; ${new java.text.SimpleDateFormat('yyyy').format(new Date())} EOS. All rights reserved.</span>
</footer>

<!-- Create Job Order Popup Modal -->
<div class="job-modal-overlay ${showForm ? 'open' : ''}" id="createJobOrderPanel" role="dialog" aria-modal="true" aria-labelledby="jobModalTitle">
    <section class="info-card job-modal-dialog">
        <div class="approval-card-header">
            <h2 id="jobModalTitle"><i class="bi bi-file-earmark-plus-fill"></i> Job Order Details</h2>
            <button type="button" class="flash-close" style="color: #ffffff; font-size: 20px;" onclick="toggleJobOrderForm(false)" aria-label="Close">&times;</button>
        </div>
        <form action="${createLink(controller: 'jobOrder', action: 'save')}" method="POST" class="form-body" id="createJobOrderForm">
            <input type="hidden" id="businessTypeInput" name="businessType" value="PHOTOCOPY"/>
            <div class="biz-type-section">
                <div class="biz-type-top">
                    <span class="form-label">Business Type <span class="req">*</span></span>
                    <div class="biz-search-wrap">
                        <i class="bi bi-search"></i>
                        <input type="text" id="bizTypeSearchInput" class="biz-search-input" placeholder="Search job type (e.g. book, photo, print)..."/>
                        <button type="button" id="bizTypeSearchClear" class="biz-search-clear" aria-label="Clear search">&times;</button>
                    </div>
                </div>
                <div class="biz-carousel-wrap">
                    <button type="button" id="bizPrevBtn" class="biz-nav-btn" aria-label="Previous business types" title="Scroll left">
                        <i class="bi bi-chevron-left"></i>
                    </button>
                    <div class="biz-type-carousel" id="businessTypeSelector">
                        <g:each in="${businessTypes}" var="entry" status="idx">
                            <button type="button" class="biz-type-card ${idx == 0 ? 'active' : ''}" data-biz-type="${entry.key}" data-label="${entry.value.label}" data-search-alias="${entry.value.searchAlias ?: ''}" onclick="selectBusinessType('${entry.key}')">
                                <span class="biz-type-icon"><i class="bi ${entry.value.icon}"></i></span>
                                <span class="biz-type-meta">
                                    <strong>${entry.value.label}</strong>
                                    <span>${entry.value.subLabel ?: ''}</span>
                                </span>
                            </button>
                        </g:each>
                        <div class="biz-type-empty" id="bizTypeEmptyMsg">No matching business type</div>
                    </div>
                    <button type="button" id="bizNextBtn" class="biz-nav-btn" aria-label="Next business types" title="Scroll right">
                        <i class="bi bi-chevron-right"></i>
                    </button>
                </div>
            </div>

            <div class="form-grid">
                <div class="form-group" id="customerNameGroup">
                    <label class="form-label" for="customerName">Customer Name <span class="req" id="customerNameReq">*</span></label>
                    <input type="text" id="customerName" name="customerName" class="form-control" placeholder="e.g. Karthik Raja" required/>
                </div>
                <div class="form-group" id="customerMobileGroup">
                    <label class="form-label" for="customerMobile">Customer Mobile <span class="req" id="customerMobileReq">*</span></label>
                    <input type="tel" id="customerMobile" name="customerMobile" class="form-control" placeholder="10-digit mobile number" pattern="[0-9]{10}" maxlength="10" required/>
                </div>
                <div class="form-group">
                    <label class="form-label" for="serviceName" id="serviceNameLabel">Service Type <span class="req">*</span></label>
                    <select id="serviceName" name="serviceName" class="form-control eos-enhance-select" required>
                        <option value="" disabled selected>Select service / item</option>
                    </select>
                </div>
                <div class="form-group" id="paperSizeGroup" style="display: none;">
                    <label class="form-label" for="paperSize">Sheet / Paper Size <span class="req">*</span></label>
                    <select id="paperSize" name="paperSize" class="form-control eos-enhance-select">
                    </select>
                </div>
                <div class="form-group" id="printSideGroup" style="display: none;">
                    <label class="form-label" for="printSide">Print Side <span class="req">*</span></label>
                    <select id="printSide" name="printSide" class="form-control eos-enhance-select">
                    </select>
                </div>
                <div class="form-group" id="colorModeGroup" style="display: none;">
                    <label class="form-label" for="colorMode">Color Mode <span class="req">*</span></label>
                    <select id="colorMode" name="colorMode" class="form-control eos-enhance-select">
                    </select>
                </div>
                <div class="form-group" id="quantityGroup" style="display: none;">
                    <label class="form-label" for="quantity">No. of Copies / Qty <span class="req">*</span></label>
                    <input type="number" id="quantity" name="quantity" class="form-control" min="1" step="1" value="1"/>
                </div>
                <div class="form-group" id="unitPriceGroup" style="display: none;">
                    <label class="form-label" for="unitPrice">Price Per Copy (&#8377;) <span class="req">*</span></label>
                    <input type="number" id="unitPrice" name="unitPrice" class="form-control" step="0.01" min="0" value="2.00"/>
                </div>
                <div class="form-group">
                    <label class="form-label" for="feeAmount" id="feeAmountLabel">Service Fee (&#8377;)</label>
                    <input type="number" id="feeAmount" name="feeAmount" class="form-control" step="0.01" min="0" value="60.00"/>
                </div>
                <div class="form-group">
                    <label class="form-label" for="priority">Priority</label>
                    <select id="priority" name="priority" class="form-control eos-enhance-select">
                        <option value="NORMAL" selected>Normal</option>
                        <option value="URGENT">Urgent</option>
                    </select>
                </div>
                <div class="form-group full-span">
                    <label class="form-label" for="remarks">Remarks / Notes</label>
                    <textarea id="remarks" name="remarks" class="form-control" placeholder="Optional document checklist, paper size, single/double side or notes..."></textarea>
                </div>
            </div>
            <div class="form-footer-actions">
                <button type="button" class="btn-cancel" onclick="toggleJobOrderForm(false)">Cancel</button>
                <button type="submit" class="btn-save-job">
                    <i class="bi bi-check-circle-fill"></i> Submit Job Order
                </button>
            </div>
        </form>
    </section>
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

    var modalCloseTimer = null;
    function toggleJobOrderForm(open) {
        var panel = document.getElementById('createJobOrderPanel');
        if (!panel) return;
        var willOpen = (typeof open === 'boolean') ? open : !panel.classList.contains('open');
        closeAllEosSelects();
        if (modalCloseTimer) {
            clearTimeout(modalCloseTimer);
            modalCloseTimer = null;
        }
        if (willOpen) {
            panel.style.display = 'flex';
            panel.offsetHeight;
            panel.classList.add('open');
            document.body.style.overflow = 'hidden';
            updateBizCarouselArrows();
            if (typeof requestAnimationFrame === 'function') {
                requestAnimationFrame(updateBizCarouselArrows);
            }
            setTimeout(updateBizCarouselArrows, 360);
            var nameGroup = document.getElementById('customerNameGroup');
            var firstInput = (nameGroup && nameGroup.style.display !== 'none')
                ? document.getElementById('customerName')
                : document.getElementById('quantity');
            if (firstInput && firstInput.offsetParent !== null) firstInput.focus();
        } else {
            panel.classList.remove('open');
            document.body.style.overflow = '';
            modalCloseTimer = setTimeout(function() {
                if (!panel.classList.contains('open')) {
                    panel.style.display = '';
                }
            }, 280);
        }
    }

    var jobModalEl = document.getElementById('createJobOrderPanel');
    if (jobModalEl) {
        if (jobModalEl.classList.contains('open')) {
            jobModalEl.style.display = 'flex';
            document.body.style.overflow = 'hidden';
            if (typeof requestAnimationFrame === 'function') {
                requestAnimationFrame(function() {
                    if (typeof updateBizCarouselArrows === 'function') updateBizCarouselArrows();
                });
            }
        }
        jobModalEl.addEventListener('click', function(e) {
            if (e.target === jobModalEl) {
                toggleJobOrderForm(false);
            }
        });
    }

    document.addEventListener('keydown', function(e) {
        if (e.key === 'Escape') {
            if (typeof window.closeJobSearchSuggestions === 'function' && window.closeJobSearchSuggestions()) return;
            if (closeAllEosSelects()) return;
            var panel = document.getElementById('createJobOrderPanel');
            if (panel && panel.classList.contains('open')) {
                toggleJobOrderForm(false);
            }
        }
    });

    var eosSelectInstances = [];
    function closeSelectInstance(wrap) {
        if (!wrap) return false;
        var wasOpen = wrap.classList.contains('open');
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
        return wasOpen;
    }

    function closeAllEosSelects(exceptWrap) {
        var closedAny = false;
        for (var i = 0; i < eosSelectInstances.length; i++) {
            var inst = eosSelectInstances[i];
            if (inst !== exceptWrap && inst.classList.contains('open')) {
                if (closeSelectInstance(inst)) closedAny = true;
            }
        }
        return closedAny;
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

        var labelSpan = document.createElement('span');
        labelSpan.className = 'eos-select-label';
        var textSpan = document.createElement('span');
        textSpan.className = 'eos-select-text';
        labelSpan.appendChild(textSpan);

        var caret = document.createElement('i');
        caret.className = 'bi bi-chevron-down eos-select-caret';

        trigger.appendChild(labelSpan);
        trigger.appendChild(caret);

        var menu = document.createElement('div');
        menu.className = 'eos-select-menu';
        menu.setAttribute('role', 'listbox');

        function renderOptions() {
            menu.innerHTML = '';
            var selectedOpt = selectEl.options[selectEl.selectedIndex];
            for (var i = 0; i < selectEl.options.length; i++) {
                var opt = selectEl.options[i];
                if (opt.disabled && !opt.value) continue;

                (function(optionEl) {
                    var itemBtn = document.createElement('button');
                    itemBtn.type = 'button';
                    itemBtn.className = 'eos-select-option' + (optionEl.selected ? ' is-selected' : '');
                    itemBtn.setAttribute('role', 'option');
                    itemBtn.setAttribute('aria-selected', optionEl.selected ? 'true' : 'false');
                    itemBtn.dataset.value = optionEl.value;

                    var optText = document.createElement('span');
                    optText.textContent = optionEl.textContent;
                    var checkIcon = document.createElement('i');
                    checkIcon.className = 'bi bi-check2';

                    itemBtn.appendChild(optText);
                    itemBtn.appendChild(checkIcon);

                    itemBtn.addEventListener('click', function(e) {
                        e.stopPropagation();
                        selectEl.value = optionEl.value;
                        wrap.classList.remove('is-invalid');
                        selectEl.dispatchEvent(new Event('change', { bubbles: true }));
                        closeAllEosSelects();
                    });
                    menu.appendChild(itemBtn);
                })(opt);
            }
            if (selectedOpt) {
                textSpan.textContent = selectedOpt.textContent;
                trigger.classList.toggle('is-placeholder', !!selectedOpt.disabled && !selectedOpt.value);
            }
        }

        trigger.addEventListener('click', function(e) {
            e.stopPropagation();
            if (typeof window.closeJobSearchSuggestions === 'function') window.closeJobSearchSuggestions();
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
        selectEl.addEventListener('invalid', function() {
            wrap.classList.add('is-invalid');
        });

        wrap.appendChild(trigger);
        wrap.appendChild(menu);
        eosSelectInstances.push(wrap);
        selectEl._eosRefresh = renderOptions;
        selectEl._eosWrap = wrap;
        renderOptions();
    }

    var BUSINESS_CONFIG = <g:applyCodec encodeAs="none">${businessTypes as grails.converters.JSON}</g:applyCodec>;

    function recalculateCopyTotal() {
        var qtyEl = document.getElementById('quantity');
        var unitEl = document.getElementById('unitPrice');
        var feeEl = document.getElementById('feeAmount');
        if (!qtyEl || !unitEl || !feeEl) return;
        var qty = parseInt(qtyEl.value, 10);
        var price = parseFloat(unitEl.value);
        if (isNaN(qty) || qty < 1) qty = 1;
        if (isNaN(price) || price < 0) price = 0;
        feeEl.value = (qty * price).toFixed(2);
    }

    function populateOptionSelect(selectId, groupId, options, defaultVal, isRequired) {
        var selectEl = document.getElementById(selectId);
        var groupEl = document.getElementById(groupId);
        var hasOpts = Array.isArray(options) && options.length > 0;
        if (groupEl) groupEl.style.display = hasOpts ? '' : 'none';
        if (!selectEl) return;
        selectEl.innerHTML = '';
        selectEl.required = !!(hasOpts && isRequired);
        if (hasOpts) {
            for (var i = 0; i < options.length; i++) {
                var val = options[i];
                var opt = document.createElement('option');
                opt.value = val;
                opt.textContent = val;
                if (val === defaultVal || (!defaultVal && i === 0)) {
                    opt.selected = true;
                }
                selectEl.appendChild(opt);
            }
        }
        if (selectEl._eosWrap) selectEl._eosWrap.classList.remove('is-invalid');
        if (typeof selectEl._eosRefresh === 'function') selectEl._eosRefresh();
    }

    function getSuggestedSheetPrice(bizKey, serviceName, paperSize, printSide, colorMode, fallbackPrice) {
        var base = Number(fallbackPrice || 0);
        var svc = (serviceName || '').toLowerCase();
        var size = paperSize || 'A4';
        var isColor = (colorMode || '').toLowerCase().indexOf('color') !== -1;
        var isDouble = (printSide || '').toLowerCase().indexOf('double') !== -1;

        if (bizKey === 'PHOTOCOPY') {
            if (svc.indexOf('scanning') !== -1) {
                var scanMap = { A4: 15, A5: 12, Letter: 15, Legal: 20, A3: 25, A2: 50, A1: 80, A0: 130 };
                return scanMap[size] !== undefined ? scanMap[size] : base;
            }
            var xeroxBwMap = { A4: 2, A5: 2, Letter: 2, Legal: 3, A3: 6, A2: 40, A1: 70, A0: 120 };
            var xeroxColorMap = { A4: 10, A5: 8, Letter: 10, Legal: 12, A3: 25, A2: 80, A1: 140, A0: 240 };
            var singlePrice = isColor
                ? (xeroxColorMap[size] !== undefined ? xeroxColorMap[size] : base)
                : (xeroxBwMap[size] !== undefined ? xeroxBwMap[size] : base);
            if (svc.indexOf('scan & print') !== -1) singlePrice += 10;
            if (isDouble) {
                if (size === 'A4' && !isColor && svc.indexOf('scan & print') === -1) return 3;
                return Math.round(singlePrice * 1.75);
            }
            return singlePrice;
        }

        if (bizKey === 'PRINTOUT') {
            var printBwMap = { A4: 5, A5: 4, Letter: 5, Legal: 8, A3: 12, A2: 50, A1: 80, A0: 150 };
            var printColorMap = { A4: 15, A5: 12, Letter: 15, Legal: 20, A3: 35, A2: 100, A1: 160, A0: 300 };
            var printSingle = isColor
                ? (printColorMap[size] !== undefined ? printColorMap[size] : base)
                : (printBwMap[size] !== undefined ? printBwMap[size] : base);
            if (isDouble) {
                if (size === 'A4' && !isColor) return 8;
                return Math.round(printSingle * 1.7);
            }
            return printSingle;
        }

        if (bizKey === 'LAMINATION') {
            var lamMap = { 'ID Card': 20, A5: 25, A4: 30, Legal: 40, A3: 60, A2: 120, A1: 200 };
            return lamMap[size] !== undefined ? lamMap[size] : base;
        }

        if (bizKey === 'PHOTOS') {
            var photoMap = { 'Passport Size': 40, 'Stamp Size': 40, '4x6': 30, '5x7': 60, 'A4 Photo Sheet': 120 };
            return photoMap[size] !== undefined ? photoMap[size] : base;
        }

        return base;
    }

    function applySuggestedPricing(syncColorFromService) {
        var bizKey = (document.getElementById('businessTypeInput') || {}).value || 'PHOTOCOPY';
        var cfg = BUSINESS_CONFIG[bizKey];
        if (!cfg) return;

        var svcSelect = document.getElementById('serviceName');
        var selectedOpt = svcSelect && svcSelect.selectedIndex >= 0 ? svcSelect.options[svcSelect.selectedIndex] : null;
        var rawServicePrice = selectedOpt && selectedOpt.getAttribute('data-price') !== null
            ? selectedOpt.getAttribute('data-price')
            : cfg.defaultFee;
        var serviceName = selectedOpt ? selectedOpt.value : '';

        var colorSelect = document.getElementById('colorMode');
        if (syncColorFromService && colorSelect && cfg.colorModes && cfg.colorModes.length > 0) {
            var svcLower = serviceName.toLowerCase();
            if (svcLower.indexOf('color') !== -1) {
                colorSelect.value = 'Color';
                if (typeof colorSelect._eosRefresh === 'function') colorSelect._eosRefresh();
            } else if (svcLower.indexOf('black & white') !== -1 || svcLower.indexOf('(b&w)') !== -1) {
                colorSelect.value = 'Black & White';
                if (typeof colorSelect._eosRefresh === 'function') colorSelect._eosRefresh();
            }
        }

        var paperSelect = document.getElementById('paperSize');
        var sideSelect = document.getElementById('printSide');
        var paperSize = paperSelect ? paperSelect.value : '';
        var printSide = sideSelect ? sideSelect.value : '';
        var colorMode = colorSelect ? colorSelect.value : '';

        var suggested = getSuggestedSheetPrice(bizKey, serviceName, paperSize, printSide, colorMode, rawServicePrice);
        if (cfg.usesQuantity) {
            var up = document.getElementById('unitPrice');
            if (up) up.value = Number(suggested || 0).toFixed(2);
            recalculateCopyTotal();
        } else {
            var fe = document.getElementById('feeAmount');
            if (fe) fe.value = Number(suggested || 0).toFixed(2);
        }
    }

    window.selectBusinessType = function(bizKey) {
        var cfg = BUSINESS_CONFIG[bizKey] || BUSINESS_CONFIG['PHOTOCOPY'];
        if (!cfg) return;

        var bizInput = document.getElementById('businessTypeInput');
        if (bizInput) bizInput.value = bizKey;

        var cards = document.querySelectorAll('#businessTypeSelector .biz-type-card');
        for (var i = 0; i < cards.length; i++) {
            var isMatch = cards[i].getAttribute('data-biz-type') === bizKey;
            cards[i].classList.toggle('active', isMatch);
            if (isMatch && typeof cards[i].scrollIntoView === 'function') {
                cards[i].scrollIntoView({ behavior: 'smooth', block: 'nearest', inline: 'center' });
            }
        }
        setTimeout(function() {
            if (typeof updateBizCarouselArrows === 'function') updateBizCarouselArrows();
        }, 320);

        var nameGroup = document.getElementById('customerNameGroup');
        var mobileGroup = document.getElementById('customerMobileGroup');
        var nameInput = document.getElementById('customerName');
        var mobileInput = document.getElementById('customerMobile');
        var nameReq = document.getElementById('customerNameReq');
        var mobileReq = document.getElementById('customerMobileReq');

        var showCustomerFields = !!(cfg.requiresCustomer || cfg.showCustomerOptional);
        if (nameGroup) nameGroup.style.display = showCustomerFields ? '' : 'none';
        if (mobileGroup) mobileGroup.style.display = showCustomerFields ? '' : 'none';
        if (nameInput) {
            nameInput.required = !!cfg.requiresCustomer;
            if (!showCustomerFields) nameInput.value = '';
        }
        if (mobileInput) {
            mobileInput.required = !!cfg.requiresCustomer;
            if (!showCustomerFields) mobileInput.value = '';
        }
        if (nameReq) nameReq.textContent = cfg.requiresCustomer ? '*' : '(Optional)';
        if (mobileReq) mobileReq.textContent = cfg.requiresCustomer ? '*' : '(Optional)';

        var qtyGroup = document.getElementById('quantityGroup');
        var priceGroup = document.getElementById('unitPriceGroup');
        var qtyInput = document.getElementById('quantity');
        var unitPriceInput = document.getElementById('unitPrice');
        var feeInput = document.getElementById('feeAmount');
        var feeLabel = document.getElementById('feeAmountLabel');
        var serviceLabel = document.getElementById('serviceNameLabel');

        if (qtyGroup) qtyGroup.style.display = cfg.usesQuantity ? '' : 'none';
        if (priceGroup) priceGroup.style.display = cfg.usesQuantity ? '' : 'none';
        if (qtyInput) {
            qtyInput.required = !!cfg.usesQuantity;
            if (cfg.usesQuantity && (!qtyInput.value || parseInt(qtyInput.value, 10) < 1)) qtyInput.value = '1';
        }
        if (unitPriceInput) {
            unitPriceInput.required = !!cfg.usesQuantity;
            unitPriceInput.value = Number(cfg.defaultFee || 0).toFixed(2);
        }
        if (feeLabel) {
            feeLabel.textContent = cfg.usesQuantity ? 'Total Price (\u20B9)' : 'Service Fee (\u20B9)';
        }
        if (serviceLabel) {
            serviceLabel.innerHTML = (cfg.usesQuantity ? 'Work / Copy Type ' : 'Service Type ') + '<span class="req">*</span>';
        }

        var svcSelect = document.getElementById('serviceName');
        if (svcSelect) {
            svcSelect.innerHTML = '';
            var ph = document.createElement('option');
            ph.value = '';
            ph.disabled = true;
            ph.selected = !cfg.usesQuantity;
            ph.textContent = cfg.usesQuantity ? 'Select copy / print work' : 'Select service';
            svcSelect.appendChild(ph);

            var services = cfg.services || [];
            for (var j = 0; j < services.length; j++) {
                var opt = document.createElement('option');
                opt.value = services[j].name;
                opt.textContent = services[j].name;
                opt.setAttribute('data-price', services[j].price);
                if (cfg.usesQuantity && j === 0) opt.selected = true;
                svcSelect.appendChild(opt);
            }
            if (svcSelect._eosWrap) svcSelect._eosWrap.classList.remove('is-invalid');
            if (typeof svcSelect._eosRefresh === 'function') svcSelect._eosRefresh();
        }

        populateOptionSelect('paperSize', 'paperSizeGroup', cfg.paperSizes, cfg.defaultPaperSize, true);
        populateOptionSelect('printSide', 'printSideGroup', cfg.printSides, cfg.defaultPrintSide, true);
        populateOptionSelect('colorMode', 'colorModeGroup', cfg.colorModes, cfg.defaultColorMode, true);

        if (cfg.usesQuantity) {
            if (qtyInput) qtyInput.value = '1';
            applySuggestedPricing(true);
        } else if (feeInput) {
            feeInput.value = Number(cfg.defaultFee || 0).toFixed(2);
        }
    };

    var qtyInputEl = document.getElementById('quantity');
    var unitPriceInputEl = document.getElementById('unitPrice');
    var formServiceEl = document.getElementById('serviceName');
    var paperSizeEl = document.getElementById('paperSize');
    var printSideEl = document.getElementById('printSide');
    var colorModeEl = document.getElementById('colorMode');
    if (qtyInputEl) qtyInputEl.addEventListener('input', recalculateCopyTotal);
    if (unitPriceInputEl) unitPriceInputEl.addEventListener('input', recalculateCopyTotal);
    if (formServiceEl) {
        formServiceEl.addEventListener('change', function() {
            applySuggestedPricing(true);
        });
    }
    if (paperSizeEl) {
        paperSizeEl.addEventListener('change', function() {
            applySuggestedPricing(false);
        });
    }
    if (printSideEl) {
        printSideEl.addEventListener('change', function() {
            applySuggestedPricing(false);
        });
    }
    if (colorModeEl) {
        colorModeEl.addEventListener('change', function() {
            applySuggestedPricing(false);
        });
    }

    var enhanceTargets = document.querySelectorAll('.eos-enhance-select');
    for (var s = 0; s < enhanceTargets.length; s++) {
        initEosSelect(enhanceTargets[s]);
    }
    selectBusinessType('PHOTOCOPY');

    var bizCarousel = document.getElementById('businessTypeSelector');
    var bizPrevBtn = document.getElementById('bizPrevBtn');
    var bizNextBtn = document.getElementById('bizNextBtn');
    var bizSearchInput = document.getElementById('bizTypeSearchInput');
    var bizSearchClear = document.getElementById('bizTypeSearchClear');
    var bizTypeEmptyMsg = document.getElementById('bizTypeEmptyMsg');

    function updateBizCarouselArrows() {
        if (!bizCarousel) return;
        if (bizCarousel.clientWidth <= 0) {
            if (bizPrevBtn) bizPrevBtn.disabled = true;
            if (bizNextBtn) bizNextBtn.disabled = false;
            return;
        }
        var maxScroll = Math.max(0, bizCarousel.scrollWidth - bizCarousel.clientWidth);
        if (bizPrevBtn) bizPrevBtn.disabled = bizCarousel.scrollLeft <= 2;
        if (bizNextBtn) bizNextBtn.disabled = (maxScroll <= 2) || (bizCarousel.scrollLeft >= maxScroll - 2);
    }

    function scrollBizCarousel(direction) {
        if (!bizCarousel) return;
        var maxScroll = Math.max(0, bizCarousel.scrollWidth - bizCarousel.clientWidth);
        var step = Math.max(220, Math.round(bizCarousel.clientWidth * 0.65));
        var targetLeft = Math.max(0, Math.min(maxScroll, bizCarousel.scrollLeft + (direction * step)));
        if (typeof bizCarousel.scrollTo === 'function') {
            bizCarousel.scrollTo({ left: targetLeft, behavior: 'smooth' });
        } else {
            bizCarousel.scrollLeft = targetLeft;
        }
        setTimeout(updateBizCarouselArrows, 340);
    }

    function matchesBusinessStartPrefix(label, alias, query) {
        var q = (query || '').trim().replace(/\s+/g, ' ').toLowerCase();
        if (!q) return true;
        var normLabel = (label || '').trim().replace(/\s+/g, ' ').toLowerCase();
        if (normLabel.indexOf(q) === 0) return true;
        var normAlias = (alias || '').trim().replace(/\s+/g, ' ').toLowerCase();
        if (normAlias && normAlias.indexOf(q) === 0) return true;
        return false;
    }

    function filterBusinessCards() {
        if (!bizCarousel) return;
        var query = bizSearchInput ? bizSearchInput.value : '';
        var hasQuery = !!(query && query.trim().length > 0);
        if (bizSearchClear) bizSearchClear.classList.toggle('show', hasQuery);

        var cards = bizCarousel.querySelectorAll('.biz-type-card');
        var visible = 0;
        for (var i = 0; i < cards.length; i++) {
            var card = cards[i];
            var label = card.getAttribute('data-label') || '';
            var alias = card.getAttribute('data-search-alias') || '';
            var match = matchesBusinessStartPrefix(label, alias, query);
            card.classList.toggle('is-hidden', !match);
            if (match) visible++;
        }
        if (bizTypeEmptyMsg) bizTypeEmptyMsg.style.display = visible === 0 ? 'block' : 'none';
        bizCarousel.scrollLeft = 0;
        updateBizCarouselArrows();
    }

    if (bizPrevBtn && bizCarousel) {
        bizPrevBtn.addEventListener('click', function(e) {
            e.preventDefault();
            e.stopPropagation();
            scrollBizCarousel(-1);
        });
    }
    if (bizNextBtn && bizCarousel) {
        bizNextBtn.addEventListener('click', function(e) {
            e.preventDefault();
            e.stopPropagation();
            scrollBizCarousel(1);
        });
    }
    if (bizCarousel) {
        bizCarousel.addEventListener('scroll', updateBizCarouselArrows);
        window.addEventListener('resize', updateBizCarouselArrows);
    }
    if (bizSearchInput) {
        bizSearchInput.addEventListener('input', filterBusinessCards);
    }
    if (bizSearchClear && bizSearchInput) {
        bizSearchClear.addEventListener('click', function() {
            bizSearchInput.value = '';
            filterBusinessCards();
            bizSearchInput.focus();
        });
    }
    updateBizCarouselArrows();

    document.addEventListener('click', function(e) {
        if (!e.target.closest('.eos-select')) {
            closeAllEosSelects();
        }
    });

    var businessSelect = document.getElementById('jobBusinessFilter');
    var statusSelect = document.getElementById('jobStatusFilter');
    var jobSearchWrap = document.getElementById('jobSearchWrap');
    var searchInput = document.getElementById('jobSearchFilter');
    var jobSearchClearBtn = document.getElementById('jobSearchClearBtn');
    var jobSearchSuggestions = document.getElementById('jobSearchSuggestions');
    var prioritySelect = document.getElementById('jobPriorityFilter');
    var serviceSelect = document.getElementById('jobServiceFilter');
    var clearFiltersBtn = document.getElementById('clearJobFiltersBtn');
    var jobCountBadge = document.getElementById('jobCountBadge');
    var jobRows = document.querySelectorAll('#jobOrdersTable tbody tr');
    var jobsTableWrap = document.getElementById('jobsTableWrap');
    var jobFilteredEmptyState = document.getElementById('jobFilteredEmptyState');
    var activeSuggestIndex = -1;

    function closeJobSearchSuggestions() {
        if (!jobSearchSuggestions) return false;
        var wasOpen = jobSearchSuggestions.classList.contains('open');
        jobSearchSuggestions.classList.remove('open');
        if (searchInput) searchInput.setAttribute('aria-expanded', 'false');
        activeSuggestIndex = -1;
        return wasOpen;
    }
    window.closeJobSearchSuggestions = closeJobSearchSuggestions;

    function appendHighlightedMatch(container, text, query) {
        var str = text || '';
        var idx = query ? str.toLowerCase().indexOf(query) : -1;
        if (idx === -1) {
            container.appendChild(document.createTextNode(str));
            return;
        }
        if (idx > 0) {
            container.appendChild(document.createTextNode(str.slice(0, idx)));
        }
        var strong = document.createElement('strong');
        strong.textContent = str.slice(idx, idx + query.length);
        container.appendChild(strong);
        if (idx + query.length < str.length) {
            container.appendChild(document.createTextNode(str.slice(idx + query.length)));
        }
    }

    function scoreFieldMatch(valueLower, q) {
        if (!valueLower || !q) return -1;
        if (valueLower.indexOf(q) === 0) return 0;
        var tokens = valueLower.split(/[^a-z0-9]+/);
        for (var i = 0; i < tokens.length; i++) {
            if (tokens[i] && tokens[i].indexOf(q) === 0) return 1;
        }
        if (valueLower.indexOf(q) !== -1) return 2;
        return -1;
    }

    function collectJobSearchRecommendations(q) {
        var bizType = businessSelect ? businessSelect.value : 'ALL';
        var statusFilter = statusSelect ? statusSelect.value : 'ALL';
        var priorityFilter = prioritySelect ? prioritySelect.value : 'ALL';
        var serviceFilter = serviceSelect ? serviceSelect.value : 'ALL';

        var map = {};
        for (var r = 0; r < jobRows.length; r++) {
            var row = jobRows[r];
            var rowStatus = (row.getAttribute('data-status') || '').toUpperCase();
            if (rowStatus !== 'PENDING' && rowStatus !== 'IN_PROGRESS' && rowStatus !== 'COMPLETED') continue;
            if (statusFilter !== 'ALL' && rowStatus !== statusFilter) continue;

            var rowBiz = row.getAttribute('data-business') || 'E_SEVAI';
            var rowPriority = row.getAttribute('data-priority') || '';
            var rowService = row.getAttribute('data-service') || '';
            if (bizType !== 'ALL' && rowBiz !== bizType) continue;
            if (priorityFilter !== 'ALL' && rowPriority !== priorityFilter) continue;
            if (serviceFilter !== 'ALL' && rowService !== serviceFilter) continue;

            var jobNo = row.getAttribute('data-job-number') || '';
            var customer = row.getAttribute('data-customer') || '';
            var mobile = row.getAttribute('data-mobile') || '';
            var bizLabel = row.getAttribute('data-business-label') || '';
            var paperSize = row.getAttribute('data-paper-size') || '';

            var fields = [
                { kind: 'Customer', value: customer, sub: (jobNo ? jobNo + ' • ' : '') + rowService },
                { kind: 'Job No', value: jobNo, sub: (customer ? customer + ' • ' : '') + rowService },
                { kind: 'Mobile', value: mobile, sub: customer + (jobNo ? ' • ' + jobNo : '') },
                { kind: 'Service', value: rowService, sub: bizLabel || 'Service' },
                { kind: 'Type', value: bizLabel, sub: 'Business Type' },
                { kind: 'Sheet', value: paperSize, sub: rowService }
            ];

            for (var f = 0; f < fields.length; f++) {
                var fld = fields[f];
                var val = (fld.value || '').trim();
                if (!val) continue;
                var valLower = val.toLowerCase();
                var score = scoreFieldMatch(valLower, q);
                if (score === -1) continue;

                var key = valLower + '||' + fld.kind;
                if (!map[key]) {
                    map[key] = {
                        value: val,
                        kind: fld.kind,
                        sub: fld.sub,
                        score: score,
                        count: 0,
                        statuses: { PENDING: 0, IN_PROGRESS: 0, COMPLETED: 0 }
                    };
                }
                map[key].count++;
                map[key].statuses[rowStatus] = (map[key].statuses[rowStatus] || 0) + 1;
                if (score < map[key].score) map[key].score = score;
            }
        }

        var list = [];
        for (var k in map) {
            if (Object.prototype.hasOwnProperty.call(map, k)) {
                list.push(map[k]);
            }
        }
        list.sort(function(a, b) {
            if (a.score !== b.score) return a.score - b.score;
            if (b.count !== a.count) return b.count - a.count;
            return a.value.localeCompare(b.value);
        });
        return list.slice(0, 8);
    }

    function updateActiveSuggestItem() {
        if (!jobSearchSuggestions) return;
        var items = jobSearchSuggestions.querySelectorAll('.hdr-suggest-item');
        for (var i = 0; i < items.length; i++) {
            items[i].classList.toggle('is-active', i === activeSuggestIndex);
        }
        if (activeSuggestIndex >= 0 && items[activeSuggestIndex] && typeof items[activeSuggestIndex].scrollIntoView === 'function') {
            items[activeSuggestIndex].scrollIntoView({ block: 'nearest' });
        }
    }

    function selectJobSuggestion(value) {
        if (!searchInput) return;
        searchInput.value = value;
        closeJobSearchSuggestions();
        applyJobFilters();
    }

    function renderJobSearchSuggestions() {
        var rawVal = searchInput ? searchInput.value : '';
        var q = rawVal.trim().replace(/\s+/g, ' ').toLowerCase();
        if (jobSearchClearBtn) {
            jobSearchClearBtn.classList.toggle('show', rawVal.length > 0);
        }
        if (!jobSearchSuggestions) return;
        if (!q) {
            closeJobSearchSuggestions();
            return;
        }

        closeAllEosSelects();
        if (typeof window.closeNotifMenu === 'function') window.closeNotifMenu();
        if (typeof window.closeProfileMenu === 'function') window.closeProfileMenu();

        var statusFilter = statusSelect ? statusSelect.value : 'ALL';
        var scopeLabel = statusFilter === 'PENDING'
            ? 'Pending Data'
            : (statusFilter === 'IN_PROGRESS'
                ? 'In Progress Data'
                : (statusFilter === 'COMPLETED' ? 'Completed Data' : 'Pending / In Progress / Completed'));

        var items = collectJobSearchRecommendations(q);
        jobSearchSuggestions.innerHTML = '';
        activeSuggestIndex = -1;

        var head = document.createElement('div');
        head.className = 'hdr-suggest-head';
        var headLeft = document.createElement('span');
        headLeft.textContent = scopeLabel;
        var headRight = document.createElement('span');
        headRight.textContent = items.length + (items.length === 1 ? ' match' : ' matches');
        head.appendChild(headLeft);
        head.appendChild(headRight);
        jobSearchSuggestions.appendChild(head);

        if (items.length === 0) {
            var emptyEl = document.createElement('div');
            emptyEl.className = 'hdr-suggest-empty';
            emptyEl.textContent = 'No recommendations in ' + scopeLabel.toLowerCase();
            jobSearchSuggestions.appendChild(emptyEl);
        } else {
            var statusDefs = [
                { key: 'PENDING', label: 'Pending', cls: 'pending' },
                { key: 'IN_PROGRESS', label: 'In Progress', cls: 'in_progress' },
                { key: 'COMPLETED', label: 'Completed', cls: 'completed' }
            ];
            for (var i = 0; i < items.length; i++) {
                (function(item) {
                    var btn = document.createElement('button');
                    btn.type = 'button';
                    btn.className = 'hdr-suggest-item';
                    btn.setAttribute('role', 'option');

                    var main = document.createElement('div');
                    main.className = 'hdr-suggest-main';

                    var title = document.createElement('div');
                    title.className = 'hdr-suggest-title';
                    appendHighlightedMatch(title, item.value, q);

                    var sub = document.createElement('div');
                    sub.className = 'hdr-suggest-sub';
                    sub.textContent = (item.count > 1 ? item.count + ' orders • ' : '') + item.sub;

                    main.appendChild(title);
                    main.appendChild(sub);

                    var badges = document.createElement('div');
                    badges.className = 'hdr-suggest-badges';

                    var kindTag = document.createElement('span');
                    kindTag.className = 'hdr-suggest-kind';
                    kindTag.textContent = item.kind;
                    badges.appendChild(kindTag);

                    for (var sd = 0; sd < statusDefs.length; sd++) {
                        var stDef = statusDefs[sd];
                        var stCount = item.statuses[stDef.key] || 0;
                        if (stCount > 0) {
                            var stPill = document.createElement('span');
                            stPill.className = 'hdr-suggest-status ' + stDef.cls;
                            stPill.textContent = stCount > 1 && item.count !== stCount
                                ? stDef.label + ' (' + stCount + ')'
                                : stDef.label;
                            badges.appendChild(stPill);
                        }
                    }

                    btn.appendChild(main);
                    btn.appendChild(badges);
                    btn.addEventListener('click', function(e) {
                        e.preventDefault();
                        e.stopPropagation();
                        selectJobSuggestion(item.value);
                    });
                    jobSearchSuggestions.appendChild(btn);
                })(items[i]);
            }
        }

        jobSearchSuggestions.style.left = '0';
        jobSearchSuggestions.style.right = 'auto';
        jobSearchSuggestions.classList.add('open');
        if (searchInput) searchInput.setAttribute('aria-expanded', 'true');
        var rect = jobSearchSuggestions.getBoundingClientRect();
        if (rect.right > window.innerWidth - 14) {
            jobSearchSuggestions.style.left = 'auto';
            jobSearchSuggestions.style.right = '0';
        }
    }

    function applyJobFilters() {
        var bizType = businessSelect ? businessSelect.value : 'ALL';
        var status = statusSelect ? statusSelect.value : 'ALL';
        var priority = prioritySelect ? prioritySelect.value : 'ALL';
        var service = serviceSelect ? serviceSelect.value : 'ALL';
        var rawQuery = searchInput ? searchInput.value : '';
        var query = rawQuery.trim().toLowerCase();
        var isFiltered = bizType !== 'ALL' || status !== 'ALL' || priority !== 'ALL' || service !== 'ALL' || query.length > 0;

        if (jobSearchClearBtn) {
            jobSearchClearBtn.classList.toggle('show', rawQuery.length > 0);
        }
        if (clearFiltersBtn) {
            clearFiltersBtn.disabled = !isFiltered;
        }

        var visibleCount = 0;
        for (var r = 0; r < jobRows.length; r++) {
            var row = jobRows[r];
            var rowBiz = row.getAttribute('data-business') || 'E_SEVAI';
            var rowStatus = row.getAttribute('data-status') || '';
            var rowPriority = row.getAttribute('data-priority') || '';
            var rowService = row.getAttribute('data-service') || '';
            var rowText = (row.textContent || '').toLowerCase();

            var matchesBiz = (bizType === 'ALL' || rowBiz === bizType);
            var matchesStatus = (status === 'ALL' || rowStatus === status);
            var matchesPriority = (priority === 'ALL' || rowPriority === priority);
            var matchesService = (service === 'ALL' || rowService === service);
            var matchesSearch = (!query || rowText.indexOf(query) !== -1);

            var showRow = matchesBiz && matchesStatus && matchesPriority && matchesService && matchesSearch;
            row.style.display = showRow ? '' : 'none';
            if (showRow) visibleCount++;
        }

        if (jobCountBadge) {
            jobCountBadge.textContent = isFiltered
                ? (visibleCount + ' of ' + jobRows.length)
                : (jobRows.length + ' Total');
        }
        if (jobsTableWrap && jobFilteredEmptyState) {
            jobsTableWrap.style.display = visibleCount > 0 ? '' : 'none';
            jobFilteredEmptyState.style.display = visibleCount > 0 ? 'none' : '';
        }
    }

    function handleDropdownFilterChange() {
        applyJobFilters();
        if (searchInput && document.activeElement === searchInput && searchInput.value.trim().length > 0) {
            renderJobSearchSuggestions();
        }
    }

    if (businessSelect) businessSelect.addEventListener('change', handleDropdownFilterChange);
    if (statusSelect) statusSelect.addEventListener('change', handleDropdownFilterChange);
    if (prioritySelect) prioritySelect.addEventListener('change', handleDropdownFilterChange);
    if (serviceSelect) serviceSelect.addEventListener('change', handleDropdownFilterChange);
    if (searchInput) {
        searchInput.addEventListener('input', function() {
            applyJobFilters();
            renderJobSearchSuggestions();
        });
        searchInput.addEventListener('focus', function() {
            if (searchInput.value.trim().length > 0) {
                renderJobSearchSuggestions();
            }
        });
        searchInput.addEventListener('keydown', function(e) {
            if (!jobSearchSuggestions) return;
            var items = jobSearchSuggestions.querySelectorAll('.hdr-suggest-item');
            var isOpen = jobSearchSuggestions.classList.contains('open');
            if (e.key === 'ArrowDown') {
                e.preventDefault();
                if (!isOpen && searchInput.value.trim().length > 0) {
                    renderJobSearchSuggestions();
                    items = jobSearchSuggestions.querySelectorAll('.hdr-suggest-item');
                }
                if (items.length > 0) {
                    activeSuggestIndex = (activeSuggestIndex + 1) % items.length;
                    updateActiveSuggestItem();
                }
            } else if (e.key === 'ArrowUp') {
                if (isOpen && items.length > 0) {
                    e.preventDefault();
                    activeSuggestIndex = (activeSuggestIndex <= 0 ? items.length - 1 : activeSuggestIndex - 1);
                    updateActiveSuggestItem();
                }
            } else if (e.key === 'Enter' && isOpen && activeSuggestIndex >= 0 && items[activeSuggestIndex]) {
                e.preventDefault();
                items[activeSuggestIndex].click();
            } else if (e.key === 'Escape' && isOpen) {
                e.preventDefault();
                closeJobSearchSuggestions();
            }
        });
    }
    if (jobSearchClearBtn && searchInput) {
        jobSearchClearBtn.addEventListener('click', function(e) {
            e.preventDefault();
            e.stopPropagation();
            searchInput.value = '';
            closeJobSearchSuggestions();
            applyJobFilters();
            searchInput.focus();
        });
    }
    document.addEventListener('click', function(e) {
        if (jobSearchWrap && !jobSearchWrap.contains(e.target)) {
            closeJobSearchSuggestions();
        }
    });
    if (clearFiltersBtn) {
        clearFiltersBtn.addEventListener('click', function() {
            if (businessSelect) {
                businessSelect.value = 'ALL';
                businessSelect.dispatchEvent(new Event('change', { bubbles: true }));
            }
            if (statusSelect) {
                statusSelect.value = 'ALL';
                statusSelect.dispatchEvent(new Event('change', { bubbles: true }));
            }
            if (prioritySelect) {
                prioritySelect.value = 'ALL';
                prioritySelect.dispatchEvent(new Event('change', { bubbles: true }));
            }
            if (serviceSelect) {
                serviceSelect.value = 'ALL';
                serviceSelect.dispatchEvent(new Event('change', { bubbles: true }));
            }
            if (searchInput) searchInput.value = '';
            closeJobSearchSuggestions();
            applyJobFilters();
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

    (function protectPostFormMultiTap() {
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
                        if (form.id === 'createJobOrderForm') {
                            submitBtn.innerHTML = '<i class="bi bi-arrow-repeat btn-spin"></i> Saving...';
                        }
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
