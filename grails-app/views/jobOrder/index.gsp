<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1"/>
    <title>Job Orders | EOS</title>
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
            height: 100vh;
            overflow: hidden;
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
            flex-shrink: 0;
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
            animation: jobFadeUp 0.32s var(--ease-fluid);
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
            flex: 1 1 auto;
            display: flex;
            min-height: 0;
            overflow: hidden;
        }
        .sidebar {
            width: 215px;
            flex-shrink: 0;
            background: linear-gradient(180deg, #0b2e6b 0%, #071e49 100%);
            color: #dbeafe;
            padding: 16px 0;
            overflow-y: auto;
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
            flex: 1 1 auto;
            padding: 20px 24px 20px;
            min-width: 0;
            min-height: 0;
            overflow: hidden;
            display: flex;
            flex-direction: column;
            gap: 16px;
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

        .title-with-back { display: flex; align-items: center; gap: 12px; }
        .top-actions-wrap { display: flex; align-items: center; gap: 10px; flex-wrap: wrap; }

        .btn-create-job {
            background: #f97316;
            color: #ffffff;
            border: none;
            padding: 8px 15px;
            border-radius: 10px;
            font-size: 13px;
            font-weight: 700;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 7px;
            white-space: nowrap;
            flex-shrink: 0;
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
        .jo-main-card {
            flex: 1 1 auto;
            width: 100%;
            min-height: 0;
            display: flex;
            flex-direction: column;
            background: #ffffff;
        }
        .jo-main-card > .info-card-body {
            flex: 1 1 auto;
            min-height: 0;
            overflow: hidden;
            display: flex;
            flex-direction: column;
            background: #ffffff;
            border-radius: 0 0 15px 15px;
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
        .jobs-unified-header {
            background: linear-gradient(125deg, #0b2e6b 0%, #144eb0 58%, #1a66db 100%);
            color: #ffffff;
            padding: 12px 18px;
            border-radius: 15px 15px 0 0;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 12px;
            flex-wrap: nowrap;
            flex-shrink: 0;
            position: relative;
            z-index: 5;
        }
        .jobs-title-group {
            display: inline-flex;
            align-items: center;
            gap: 9px;
            flex-wrap: nowrap;
        }
        .jobs-unified-header h1 {
            margin: 0;
            font-size: 20px;
            font-weight: 800;
            letter-spacing: -0.02em;
            white-space: nowrap;
        }
        .jobs-header-controls {
            display: flex;
            align-items: center;
            justify-content: flex-end;
            gap: 8px;
            flex: 1 1 auto;
            min-width: 0;
            flex-wrap: nowrap;
        }
        .jobs-header-controls .hdr-filter-bar {
            flex: 1 1 auto;
            justify-content: flex-end;
            gap: 7px;
            min-width: 0;
            flex-wrap: nowrap;
        }
        .jobs-header-controls .hdr-search-wrap {
            flex: 1 1 140px;
            max-width: 185px;
            min-width: 115px;
        }
        @media (max-width: 1320px) {
            .jobs-unified-header,
            .jobs-header-controls,
            .jobs-header-controls .hdr-filter-bar {
                flex-wrap: wrap;
            }
        }
        .jobs-header-controls .hdr-search-input {
            width: 100%;
        }

        /* Create Job Order Popup Modal */
        .job-modal-overlay {
            position: fixed;
            inset: 0;
            background: rgba(7, 30, 73, 0.54);
            backdrop-filter: blur(4px);
            display: none;
            align-items: center;
            justify-content: center;
            padding: 12px;
            overflow-y: auto;
            scrollbar-width: none;
            -ms-overflow-style: none;
            opacity: 0;
            pointer-events: none;
            transition: opacity 0.26s ease;
            z-index: 200;
        }
        #createJobOrderPanel {
            z-index: 220;
        }
        .job-modal-overlay::-webkit-scrollbar { display: none; }
        .job-modal-overlay.open {
            display: flex;
            opacity: 1;
            pointer-events: auto;
        }
        .job-modal-dialog {
            width: 100%;
            max-width: 840px;
            min-width: 0;
            margin: auto;
            border-radius: 18px;
            box-shadow: 0 28px 60px -15px rgba(7, 30, 73, 0.45);
            opacity: 0;
            transform: translateY(16px) scale(0.96);
            transition: opacity 0.26s ease, transform 0.34s var(--ease-fluid);
            will-change: transform, opacity;
        }
        .job-modal-dialog .approval-card-header {
            padding: 10px 18px;
        }
        .job-modal-overlay.open .job-modal-dialog {
            opacity: 1;
            transform: translateY(0) scale(1);
        }
        .form-body {
            padding: 12px 18px 14px;
            width: 100%;
            min-width: 0;
        }
        .biz-type-section {
            margin-bottom: 8px;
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
            margin-top: 6px;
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
            padding: 2px 1px 2px;
            scrollbar-width: none;
        }
        .biz-type-carousel::-webkit-scrollbar { display: none; }
        .biz-type-card {
            flex: 0 0 auto;
            border: 1.5px solid var(--slate-200);
            border-radius: 10px;
            background: #f8fbff;
            padding: 5px 10px;
            display: inline-flex;
            align-items: center;
            gap: 7px;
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
            gap: 9px 12px;
            width: 100%;
        }
        .form-group {
            display: flex;
            flex-direction: column;
            gap: 3px;
            min-width: 0;
        }
        .form-group.full-span { grid-column: 1 / -1; }
        .form-label {
            font-size: 12px;
            font-weight: 700;
            color: var(--navy-900);
        }
        .req { color: #dc2626; }
        .form-control {
            width: 100%;
            max-width: 100%;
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
        textarea.form-control { height: 36px; min-height: 36px; padding: 7px 11px; line-height: 1.3; resize: none; }
        .form-footer-actions {
            margin-top: 10px;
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
        .btn-save-secondary {
            padding: 9px 17px;
            border-radius: 9px;
            border: 1.5px solid #cbd5e1;
            background: #f8fafc;
            color: var(--navy-900);
            font-size: 13px;
            font-weight: 700;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 6px;
        }
        .btn-save-secondary:hover:not(:disabled) {
            border-color: var(--blue-600);
            background: #eff6ff;
            color: var(--blue-700);
        }
        .btn-save-secondary:disabled {
            opacity: 0.5;
            cursor: not-allowed;
        }
        .jo-inline-ro {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            font-size: 12px;
            font-weight: 700;
            color: var(--navy-900);
        }
        .jo-ro-chip {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            min-width: 96px;
            padding: 4px 12px;
            border-radius: 999px;
            background: #eef4fc;
            border: 1px solid #cbd9ee;
            color: var(--navy-900);
            font-size: 12px;
            font-weight: 700;
        }
        .jo-ro-chip.is-outsource {
            background: #fff7ed;
            border-color: #fed7aa;
            color: #c2410c;
        }
        .jo-ro-chip.is-insource {
            background: #ecfdf5;
            border-color: #a7f3d0;
            color: #047857;
        }
        .jo-party-carousel .biz-type-card {
            pointer-events: none;
            cursor: default;
        }
        .jo-3col-row {
            display: grid;
            grid-template-columns: repeat(3, minmax(0, 1fr));
            gap: 8px 14px;
            margin-top: 8px;
            align-items: end;
        }
        .jo-ro-input {
            background: #f1f5fb !important;
            border-color: #dce6f5 !important;
            color: #0f254b !important;
            font-family: var(--font-mono);
            font-weight: 700;
            cursor: default !important;
            pointer-events: none;
        }
        .jo-edit-input {
            background: #ffffff !important;
            border-color: #93b8f3 !important;
            color: var(--navy-900) !important;
            font-family: var(--font-mono);
            font-weight: 700;
        }
        .jo-bottom-split {
            display: grid;
            grid-template-columns: minmax(0, 1fr) minmax(0, 1.15fr);
            gap: 14px;
            margin-top: 10px;
            align-items: stretch;
        }
        .jo-left-totals {
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            gap: 10px;
        }
        .jo-grand-box {
            border: 1.5px solid #93b8f3;
            background: linear-gradient(135deg, #eff6ff 0%, #e0edff 100%);
            border-radius: 12px;
            padding: 12px 14px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 10px;
        }
        .jo-grand-label {
            font-family: var(--font-display);
            font-size: 14px;
            font-weight: 800;
            color: var(--navy-900);
        }
        .jo-grand-val {
            font-family: var(--font-mono);
            font-size: 18px;
            font-weight: 800;
            color: #0b2e6b;
        }
        .jo-tax-card {
            border: 1.5px solid #cbd9ee;
            border-radius: 12px;
            background: #f8fbff;
            padding: 10px 14px;
            display: flex;
            flex-direction: column;
            gap: 5px;
        }
        .jo-tax-title {
            font-size: 12px;
            font-weight: 800;
            color: var(--navy-900);
            border-bottom: 1px solid #dce6f5;
            padding-bottom: 4px;
            margin-bottom: 2px;
        }
        .jo-tax-row {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 12px;
            font-size: 12px;
            color: var(--slate-700);
        }
        .jo-tax-row .jo-tax-amt {
            font-family: var(--font-mono);
            font-weight: 600;
            color: var(--navy-900);
        }
        .jo-tax-total-row {
            margin-top: 3px;
            padding-top: 5px;
            border-top: 1.5px solid #cbd9ee;
            display: flex;
            align-items: center;
            justify-content: space-between;
            font-size: 12.5px;
            font-weight: 800;
            color: var(--navy-900);
        }
        .jo-tax-total-row .jo-tax-amt {
            font-family: var(--font-mono);
        }
        @media (max-width: 640px) {
            .jo-3col-row,
            .jo-bottom-split {
                grid-template-columns: minmax(0, 1fr);
            }
        }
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
            font-weight: 800;
            min-width: 24px;
            height: 22px;
            padding: 0 8px;
            border-radius: 999px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            white-space: nowrap;
            line-height: 1;
            box-shadow: 0 4px 10px -4px rgba(249, 115, 22, 0.65);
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
        .hdr-suggest-status.payment_pending { background: #fef3c7; color: #b45309; border: 1px solid #fde68a; }
        .hdr-suggest-status.in_progress { background: #eff6ff; color: #1d4ed8; border: 1px solid #bfdbfe; }
        .hdr-suggest-status.payment_in_progress { background: #f5f3ff; color: #6d28d9; border: 1px solid #ddd6fe; }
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
        .hdr-date-wrap {
            position: relative;
            flex-shrink: 0;
        }
        .hdr-date-chip {
            height: 32px;
            padding: 0 11px;
            border-radius: 999px;
            border: 1px solid rgba(255, 255, 255, 0.28);
            background: rgba(255, 255, 255, 0.16);
            color: #ffffff;
            font-family: inherit;
            font-size: 12px;
            font-weight: 700;
            display: inline-flex;
            align-items: center;
            gap: 6px;
            white-space: nowrap;
            cursor: pointer;
            transition: background-color 0.2s ease, border-color 0.2s ease;
        }
        .hdr-date-chip:hover,
        .hdr-date-wrap.open .hdr-date-chip,
        .hdr-date-chip.is-active {
            background: rgba(255, 255, 255, 0.26);
            border-color: rgba(255, 255, 255, 0.65);
        }
        .hdr-date-popover {
            position: absolute;
            top: calc(100% + 7px);
            right: 0;
            width: min(308px, calc(100vw - 24px));
            background: #ffffff;
            border: 1px solid #cbd9ee;
            border-radius: 14px;
            box-shadow: 0 22px 46px -12px rgba(11, 46, 107, 0.28), 0 4px 12px -2px rgba(11, 46, 107, 0.08);
            padding: 0;
            overflow: hidden;
            display: none;
            opacity: 0;
            pointer-events: none;
            transform: translateY(-4px) scale(0.97);
            transform-origin: top right;
            transition: opacity 0.18s var(--ease-fluid), transform 0.22s var(--ease-fluid);
            z-index: 235;
        }
        .hdr-date-wrap.open .hdr-date-popover {
            display: block;
            opacity: 1;
            pointer-events: auto;
            transform: translateY(0) scale(1);
        }
        .hdr-date-pop-head {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 8px;
            padding: 8px 12px;
            background: linear-gradient(90deg, #0b2e6b 0%, #144eb0 100%);
            color: #ffffff;
        }
        .hdr-date-pop-title {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            font-size: 12px;
            font-weight: 800;
            color: #ffffff;
            letter-spacing: 0.01em;
        }
        .hdr-date-pop-head .hdr-date-today-btn {
            background: rgba(255, 255, 255, 0.16);
            border: 1px solid rgba(255, 255, 255, 0.34);
            color: #ffffff;
            border-radius: 999px;
            padding: 2px 9px;
            font-size: 10.5px;
            font-weight: 700;
        }
        .hdr-date-pop-head .hdr-date-today-btn:hover {
            background: rgba(255, 255, 255, 0.26);
            border-color: rgba(255, 255, 255, 0.55);
            color: #ffffff;
        }
        .hdr-date-pop-body {
            padding: 10px 12px 11px;
        }
        .hdr-date-presets {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 6px;
            margin-bottom: 9px;
        }
        .hdr-date-preset-btn {
            border: 1px solid #dbe6f5;
            background: #f8fbff;
            color: var(--navy-900);
            border-radius: 8px;
            padding: 5px 8px;
            font-size: 11px;
            font-weight: 700;
            cursor: pointer;
            text-align: center;
            white-space: nowrap;
            transition: border-color 0.16s ease, background-color 0.16s ease, color 0.16s ease, box-shadow 0.16s ease;
        }
        .hdr-date-preset-btn:hover {
            background: #eff6ff;
            border-color: #93b8f3;
            color: var(--blue-600);
            box-shadow: 0 2px 6px rgba(20, 78, 176, 0.1);
        }
        .hdr-date-error {
            display: none;
            margin-top: 8px;
            padding: 6px 9px;
            border-radius: 8px;
            background: #fef2f2;
            border: 1px solid #fecaca;
            color: #b91c1c;
            font-size: 11px;
            font-weight: 600;
            line-height: 1.3;
        }
        .hdr-date-error.show {
            display: block;
        }
        .hdr-date-fields {
            display: flex;
            flex-direction: column;
            gap: 7px;
            padding: 9px 10px;
            background: #f8fbff;
            border: 1px solid #dbe6f5;
            border-radius: 11px;
        }
        .hdr-date-field-row {
            display: grid;
            grid-template-columns: 78px minmax(0, 1fr);
            gap: 8px;
            align-items: center;
            min-width: 0;
        }
        .hdr-date-field-row label {
            display: inline-flex;
            align-items: center;
            gap: 5px;
            font-size: 10.5px;
            font-weight: 800;
            text-transform: uppercase;
            letter-spacing: 0.03em;
            color: var(--navy-900);
            margin: 0;
            white-space: nowrap;
        }
        .hdr-date-field-row label i {
            color: var(--blue-600);
            font-size: 11px;
        }
        .hdr-pop-date-input {
            height: 33px;
            padding: 0 9px;
            border: 1.5px solid #cbd9ee;
            border-radius: 8px;
            background: #ffffff;
            font-family: var(--font-mono);
            font-size: 12px;
            font-weight: 700;
            color: var(--navy-900);
            color-scheme: light;
            transition: border-color 0.16s ease, box-shadow 0.16s ease;
        }
        .hdr-pop-date-input:hover {
            border-color: #93b8f3;
        }
        .hdr-pop-date-input:focus {
            border-color: var(--blue-600);
            box-shadow: 0 0 0 3px rgba(20, 78, 176, 0.12);
            outline: none;
        }
        .hdr-pop-date-input::-webkit-calendar-picker-indicator {
            cursor: pointer;
            opacity: 0.8;
            border-radius: 4px;
            padding: 2px;
        }
        .hdr-pop-date-input::-webkit-calendar-picker-indicator:hover {
            opacity: 1;
            background-color: #eff6ff;
        }
        .hdr-date-pop-foot {
            margin-top: 9px;
            padding-top: 8px;
            border-top: 1px dashed #dce6f5;
            display: flex;
            align-items: center;
            justify-content: flex-end;
            gap: 7px;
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
            height: 36px;
            border-radius: 9px;
            background: #f8fafc;
            font-size: 13px;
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
            .table-wrap { max-height: calc(100vh - 255px); overflow-y: auto; }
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
            justify-content: center;
            padding: 3px 10px;
            border-radius: 999px;
            font-size: 11px;
            font-weight: 700;
            min-width: 96px;
            text-align: center;
            white-space: nowrap;
        }
        .status-pill.pending { background: #fff7ed; color: #c2410c; border: 1px solid #fed7aa; }
        .status-pill.payment_pending { background: #fef3c7; color: #b45309; border: 1px solid #fde68a; }
        .status-pill.in_progress { background: #eff6ff; color: #1d4ed8; border: 1px solid #bfdbfe; }
        .status-pill.payment_in_progress { background: #f5f3ff; color: #6d28d9; border: 1px solid #ddd6fe; }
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

        .row-actions { display: inline-flex; gap: 6px; flex-wrap: nowrap; align-items: center; justify-content: flex-end; }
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
            white-space: nowrap;
        }
        .btn-mini.is-icon-only {
            width: 28px;
            height: 28px;
            padding: 0;
            border-radius: 7px;
            font-size: 13px;
            justify-content: center;
        }
        .btn-mini.payment { background: #f5f3ff; color: #6d28d9; border: 1px solid #ddd6fe; }
        .btn-mini.view { background: #f1f5f9; color: #0f172a; border: 1px solid #cbd5e1; }
        .btn-mini.edit { background: #eff6ff; color: #165bc9; border: 1px solid #bfdbfe; }
        .btn-mini.complete { background: #16a34a; color: #ffffff; }
        .btn-mini.del { background: #fef2f2; color: #dc2626; border: 1px solid #fecaca; }
        .btn-mini:hover { filter: brightness(0.95); }

        /* Expandable Job Order Details List */
        .jo-orders-shell {
            width: 100%;
            flex: 1 1 auto;
            min-height: 0;
            display: flex;
            flex-direction: column;
            overflow-x: auto;
            overflow-y: hidden;
        }
        .jo-list-head {
            display: grid;
            grid-template-columns: 52px minmax(132px, 1fr) minmax(125px, 1fr) minmax(105px, 0.8fr) minmax(115px, 0.85fr) minmax(105px, 0.8fr) minmax(105px, 0.8fr) minmax(84px, 0.65fr) minmax(84px, 0.65fr) minmax(140px, 0.9fr);
            gap: 10px;
            align-items: center;
            padding: 12px 44px 12px 38px;
            background: #f8fbff;
            border-bottom: 1.5px solid #cbd9ee;
            font-size: 11.5px;
            font-weight: 800;
            color: var(--navy-900);
            text-transform: uppercase;
            letter-spacing: 0.04em;
            min-width: 1140px;
            flex-shrink: 0;
        }
        .jo-list-head > span {
            text-align: center;
        }
        .jo-list-head > span:last-child {
            padding-right: 22px;
        }
        .jo-orders-list {
            display: flex;
            flex-direction: column;
            gap: 10px;
            padding: 14px 18px 18px;
            min-width: 1140px;
            flex: 1 1 auto;
            min-height: 0;
            overflow-y: auto;
            scrollbar-gutter: stable;
            scrollbar-width: thin;
            scrollbar-color: #93b8f3 #eef4fc;
        }
        .jo-orders-list::-webkit-scrollbar {
            width: 6px;
        }
        .jo-orders-list::-webkit-scrollbar-track {
            background: #eef4fc;
            border-radius: 999px;
        }
        .jo-orders-list::-webkit-scrollbar-thumb {
            background: #93b8f3;
            border-radius: 999px;
        }
        .jo-order-card {
            flex: 0 0 auto;
            background: #ffffff;
            border: 1.5px solid #dce6f5;
            border-radius: 16px;
            box-shadow: 0 3px 10px -5px rgba(11, 46, 107, 0.12);
            transition: border-color 0.2s ease, box-shadow 0.2s ease;
            overflow: hidden;
        }
        .jo-order-card:hover {
            border-color: #93b8f3;
            box-shadow: 0 8px 20px -10px rgba(18, 84, 196, 0.22);
        }

        /* Bottom Summary Stats Strip */
        .jo-summary-bar {
            display: grid;
            grid-template-columns: repeat(5, minmax(0, 1fr));
            gap: 12px;
            padding: 11px 18px;
            background: #f8fbff;
            border-top: 1.5px solid #cbd9ee;
            border-radius: 0 0 15px 15px;
            flex-shrink: 0;
        }
        .jo-stat-pill {
            display: flex;
            align-items: center;
            gap: 11px;
            padding: 9px 14px;
            border-radius: 12px;
            background: #ffffff;
            border: 1.5px solid #dce6f5;
            box-shadow: 0 2px 8px -5px rgba(11, 46, 107, 0.12);
            min-width: 0;
        }
        .jo-stat-icon {
            width: 32px;
            height: 32px;
            border-radius: 9px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            font-size: 15px;
            flex-shrink: 0;
        }
        .jo-stat-pill.is-completed { border-color: #a7f3d0; }
        .jo-stat-pill.is-completed .jo-stat-icon { background: #ecfdf5; color: #059669; }
        .jo-stat-pill.is-pending { border-color: #fed7aa; }
        .jo-stat-pill.is-pending .jo-stat-icon { background: #fff7ed; color: #ea580c; }
        .jo-stat-pill.is-paid { border-color: #bfdbfe; }
        .jo-stat-pill.is-paid .jo-stat-icon { background: #eff6ff; color: #165bc9; }
        .jo-stat-pill.is-unpaid { border-color: #fecaca; }
        .jo-stat-pill.is-unpaid .jo-stat-icon { background: #fef2f2; color: #dc2626; }
        .jo-stat-pill.is-loss { border-color: #fecdd3; }
        .jo-stat-pill.is-loss .jo-stat-icon { background: #fff1f2; color: #be123c; }
        .jo-stat-meta {
            display: flex;
            flex-direction: column;
            gap: 1px;
            min-width: 0;
            flex: 1;
        }
        .jo-stat-lbl {
            font-size: 10.5px;
            font-weight: 700;
            color: var(--slate-500);
            text-transform: uppercase;
            letter-spacing: 0.04em;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }
        .jo-stat-val {
            font-family: var(--font-mono);
            font-size: 14.5px;
            font-weight: 800;
            color: var(--navy-900);
            line-height: 1.2;
        }
        .jo-stat-pill.is-completed .jo-stat-val { color: #047857; }
        .jo-stat-pill.is-pending .jo-stat-val { color: #c2410c; }
        .jo-stat-pill.is-paid .jo-stat-val { color: #0b2e6b; }
        .jo-stat-pill.is-unpaid .jo-stat-val { color: #b91c1c; }
        .jo-stat-pill.is-loss .jo-stat-val { color: #be123c; }
        @media (max-width: 900px) {
            .jo-summary-bar { grid-template-columns: repeat(2, minmax(0, 1fr)); }
        }
        @media (max-width: 520px) {
            .jo-summary-bar { grid-template-columns: minmax(0, 1fr); }
        }
        .jo-order-card.is-expanded {
            border-color: var(--blue-600);
            box-shadow: 0 12px 26px -12px rgba(18, 84, 196, 0.26);
        }
        .jo-order-summary {
            width: 100%;
            display: grid;
            grid-template-columns: 52px minmax(132px, 1fr) minmax(125px, 1fr) minmax(105px, 0.8fr) minmax(115px, 0.85fr) minmax(105px, 0.8fr) minmax(105px, 0.8fr) minmax(84px, 0.65fr) minmax(84px, 0.65fr) minmax(140px, 0.9fr);
            gap: 10px;
            align-items: center;
            padding: 13px 18px;
            background: transparent;
            border: none;
            text-align: center;
            font-family: inherit;
            cursor: pointer;
        }
        .jo-crdr-tag {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            padding: 3px 9px;
            border-radius: 999px;
            font-size: 11px;
            font-weight: 700;
            white-space: nowrap;
        }
        .jo-crdr-tag.is-cr { background: #fef2f2; color: #b91c1c; border: 1px solid #fecaca; }
        .jo-crdr-tag.is-dr { background: #ecfdf5; color: #047857; border: 1px solid #a7f3d0; }
        .jo-crdr-tag.is-zero { background: #f8fafc; color: #64748b; border: 1px solid #e2e8f0; }
        .jo-pay-type-pill {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            padding: 3px 9px;
            border-radius: 999px;
            font-size: 11px;
            font-weight: 700;
            white-space: nowrap;
        }
        .jo-pay-type-pill.upi { background: #eff6ff; color: #1d4ed8; border: 1px solid #bfdbfe; }
        .jo-pay-type-pill.cash { background: #ecfdf5; color: #15803d; border: 1px solid #bbf7d0; }
        .jo-pay-type-pill.upi_cash { background: #f5f3ff; color: #6d28d9; border: 1px solid #ddd6fe; }
        .jo-pay-type-pill.pending,
        .jo-pay-type-pill.none { background: #f8fafc; color: #64748b; border: 1px solid #e2e8f0; }
        .jo-roundoff-tag {
            display: inline-flex;
            align-items: center;
            gap: 4px;
            padding: 2px 8px;
            border-radius: 999px;
            font-size: 11px;
            font-weight: 700;
            white-space: nowrap;
        }
        .jo-roundoff-tag.is-loss { background: #fef2f2; color: #b91c1c; border: 1px solid #fecaca; }
        .jo-roundoff-tag.is-gain { background: #ecfdf5; color: #15803d; border: 1px solid #bbf7d0; }
        .jo-roundoff-tag.is-even { background: #f8fafc; color: #64748b; border: 1px solid #e2e8f0; }
        .jo-order-summary:focus-visible {
            outline: 2px solid var(--blue-600);
            outline-offset: -2px;
        }
        .jo-sno-badge {
            font-family: var(--font-mono);
            font-size: 12.5px;
            font-weight: 700;
            color: var(--navy-900);
            text-align: center;
            display: block;
        }
        .jo-status-cell {
            position: relative;
            display: flex;
            align-items: center;
            justify-content: center;
            padding-right: 22px;
        }
        .jo-expand-chevron {
            position: absolute;
            right: 0;
            color: var(--slate-500);
            font-size: 14px;
            transition: transform 0.24s var(--ease-fluid), color 0.2s ease;
        }
        .jo-order-card.is-expanded .jo-expand-chevron {
            transform: rotate(180deg);
            color: var(--blue-600);
        }
        .jo-order-details {
            display: none;
            width: 100%;
            padding: 0;
            background: #ffffff;
            border-top: 1px solid #e2ebf8;
        }
        .jo-order-card.is-expanded .jo-order-details {
            display: block;
        }
        .jo-order-details-box {
            width: 100%;
            border: none;
            border-radius: 0;
            background: #ffffff;
            padding: 14px 20px 16px;
            display: flex;
            flex-direction: column;
            gap: 12px;
        }
        .jo-details-grid {
            display: grid;
            grid-template-columns: repeat(4, minmax(0, 1fr));
            gap: 10px 14px;
        }
        .jo-detail-item {
            display: flex;
            flex-direction: column;
            gap: 2px;
            min-width: 0;
        }
        .jo-detail-lbl {
            font-size: 11px;
            font-weight: 700;
            color: var(--slate-500);
            text-transform: uppercase;
            letter-spacing: 0.04em;
        }
        .jo-detail-val {
            font-size: 13px;
            font-weight: 700;
            color: var(--navy-900);
            overflow-wrap: anywhere;
        }
        .jo-details-foot {
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 10px;
            padding-top: 10px;
            border-top: 1px dashed #cbd9ee;
        }
        @media (max-width: 760px) {
            .jo-details-grid { grid-template-columns: repeat(2, minmax(0, 1fr)); }
        }

        /* Expandable Transaction Item Table (Sketch 2) */
        .jo-order-details-box {
            width: 100%;
            border: none;
            border-radius: 0;
            background: #ffffff;
            padding: 10px 14px 12px;
            display: flex;
            flex-direction: column;
            gap: 10px;
        }
        .jo-txn-items-wrap {
            width: 100%;
            max-height: 290px;
            overflow-y: auto;
            overflow-x: hidden;
            scrollbar-width: thin;
            scrollbar-color: #93b8f3 transparent;
        }
        .jo-txn-items-table {
            width: 100%;
            border-collapse: collapse;
            min-width: 0;
            background: #ffffff;
        }
        .jo-txn-items-table th {
            text-align: center;
            font-size: 10.5px;
            font-weight: 800;
            text-transform: uppercase;
            letter-spacing: 0.03em;
            color: var(--slate-500);
            padding: 7px 6px;
            border-bottom: 1.5px solid #e2ebf8;
            background: #ffffff;
            position: sticky;
            top: 0;
            z-index: 2;
            white-space: normal;
            line-height: 1.2;
        }
        .jo-txn-items-table td {
            padding: 7px 6px;
            font-size: 12px;
            color: var(--navy-900);
            border-bottom: 1px dashed #e2ebf8;
            vertical-align: middle;
            text-align: center;
        }
        .jo-txn-items-table td.mono {
            white-space: nowrap;
        }
        .jo-txn-items-table tbody tr:hover td {
            background: #f8fbff;
        }
        .jo-txn-items-table .status-pill {
            min-width: 78px;
            padding: 3px 7px;
            font-size: 10.5px;
        }
        .jo-txn-items-table .row-actions {
            justify-content: center;
            gap: 5px;
        }
        .jo-orders-shell > .empty-state {
            margin: auto;
        }
        .jo-txn-items-table tbody tr:last-child td {
            border-bottom: none;
        }

        /* Add Job Details Modal (Sketch 1) */
        .ajd-dialog {
            max-width: 960px;
            min-height: min(600px, calc(100vh - 28px));
            max-height: calc(100vh - 28px);
            display: flex;
            flex-direction: column;
            overflow: hidden;
        }
        #addJobDetailsForm {
            display: flex;
            flex-direction: column;
            flex: 1 1 auto;
            min-height: 0;
            overflow: hidden;
        }
        .ajd-customer-bar {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 10px 14px;
            margin-bottom: 12px;
            flex-shrink: 0;
        }
        .ajd-box {
            border: 1.5px solid #cbd9ee;
            border-radius: 14px;
            background: #f8fbff;
            padding: 12px 14px;
            display: flex;
            flex-direction: column;
            gap: 10px;
            flex: 1 1 auto;
            min-height: 0;
            overflow: hidden;
        }
        .ajd-box-head {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 10px;
            flex-wrap: wrap;
            flex-shrink: 0;
        }
        .ajd-box-title {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            font-size: 13px;
            font-weight: 800;
            color: var(--navy-900);
        }
        .ajd-empty-picker {
            width: 100%;
            flex: 1 1 auto;
            min-height: 240px;
            border: 2px dashed #93b8f3;
            border-radius: 12px;
            background: #ffffff;
            padding: 26px 18px;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            gap: 6px;
            text-align: center;
            cursor: pointer;
            font-family: inherit;
            transition: border-color 0.2s ease, background-color 0.2s ease, transform 0.18s var(--ease-fluid);
        }
        .ajd-empty-picker:hover {
            border-color: var(--blue-600);
            background: #eff6ff;
            transform: translateY(-1px);
        }
        .ajd-empty-picker i {
            font-size: 26px;
            color: var(--blue-600);
        }
        .ajd-empty-picker strong {
            font-size: 14px;
            color: var(--navy-900);
        }
        .ajd-empty-picker span {
            font-size: 12px;
            color: var(--slate-500);
        }
        .ajd-cart-list {
            display: flex;
            flex-direction: column;
            gap: 9px;
            flex: 1 1 auto;
            min-height: 240px;
            max-height: min(460px, 54vh);
            overflow-y: auto;
            overflow-x: hidden;
            padding: 4px 6px 4px 4px;
            scrollbar-width: thin;
            scrollbar-color: #93b8f3 #eef4fc;
        }
        .ajd-cart-list::-webkit-scrollbar {
            width: 6px;
        }
        .ajd-cart-list::-webkit-scrollbar-track {
            background: #eef4fc;
            border-radius: 999px;
        }
        .ajd-cart-list::-webkit-scrollbar-thumb {
            background: #93b8f3;
            border-radius: 999px;
        }
        .ajd-item-card {
            flex: 0 0 auto;
            background: #ffffff;
            border: 1.5px solid #dce6f5;
            border-radius: 12px;
            overflow: hidden;
            transition: border-color 0.3s ease, box-shadow 0.3s ease, background-color 0.3s ease, transform 0.28s var(--ease-fluid);
        }
        .ajd-item-card .ajd-item-summary,
        .ajd-item-card .ajd-item-body,
        .ajd-item-card .ajd-item-idx {
            transition: background-color 0.3s ease, border-color 0.3s ease, color 0.3s ease;
        }
        .ajd-item-card.is-dup-highlight {
            border-color: var(--blue-600);
            background: #eff6ff;
            box-shadow: 0 0 0 2.5px rgba(18, 84, 196, 0.24), 0 10px 22px -10px rgba(11, 46, 107, 0.35);
            animation: ajdDupPulse 0.85s var(--ease-fluid) 2;
        }
        .ajd-item-card.is-dup-highlight .ajd-item-summary {
            background: #eff6ff;
        }
        .ajd-item-card.is-dup-highlight .ajd-item-body {
            background: #f5f9ff;
            border-top-color: #bfdbfe;
        }
        .ajd-item-card.is-dup-highlight .ajd-item-idx {
            background: linear-gradient(135deg, #165bc9, #0b2e6b);
            color: #ffffff;
        }
        .ajd-item-card.is-dup-highlight .btn-mini.edit {
            border-color: var(--blue-600);
            background: #dbeafe;
            color: #0b2e6b;
            box-shadow: 0 0 0 2px rgba(37, 99, 235, 0.16);
        }
        @keyframes ajdDupPulse {
            0%, 100% { box-shadow: 0 0 0 2.5px rgba(18, 84, 196, 0.22), 0 10px 22px -10px rgba(11, 46, 107, 0.32); }
            50% { box-shadow: 0 0 0 4.5px rgba(37, 99, 235, 0.36), 0 12px 26px -8px rgba(18, 84, 196, 0.44); }
        }
        .ajd-dup-dialog {
            max-width: 430px;
            width: min(430px, calc(100vw - 28px));
            background: #ffffff;
            border-radius: 18px;
            overflow: hidden;
            box-shadow: 0 28px 60px -15px rgba(7, 30, 73, 0.48);
            opacity: 0;
            transform: translateY(14px) scale(0.96);
            transition: opacity 0.22s ease, transform 0.3s var(--ease-fluid);
        }
        .job-modal-overlay.open .ajd-dup-dialog {
            opacity: 1;
            transform: translateY(0) scale(1);
        }
        .ajd-dup-dialog .approval-card-header {
            padding: 11px 18px;
        }
        .ajd-dup-body {
            padding: 18px 20px 16px;
            display: flex;
            flex-direction: column;
            gap: 16px;
        }
        .ajd-dup-content {
            display: flex;
            align-items: flex-start;
            gap: 12px;
        }
        .ajd-dup-icon {
            width: 38px;
            height: 38px;
            border-radius: 11px;
            background: #eff6ff;
            border: 1px solid #bfdbfe;
            color: var(--blue-600);
            display: inline-flex;
            align-items: center;
            justify-content: center;
            font-size: 18px;
            flex-shrink: 0;
        }
        .ajd-dup-msg {
            margin: 2px 0 0 0;
            font-size: 13.5px;
            font-weight: 500;
            line-height: 1.5;
            color: var(--slate-700);
        }
        .ajd-dup-actions {
            display: flex;
            justify-content: flex-end;
            gap: 10px;
        }
        .ajd-item-summary {
            width: 100%;
            background: #ffffff;
            padding: 8px 12px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 10px;
            text-align: left;
        }
        .ajd-item-sum-left {
            display: flex;
            align-items: center;
            flex-wrap: wrap;
            gap: 6px 8px;
            min-width: 0;
            flex: 1;
        }
        .ajd-source-tag,
        .ajd-party-tag {
            display: inline-flex;
            align-items: center;
            gap: 4px;
            padding: 2px 7px;
            border-radius: 6px;
            font-size: 10.5px;
            font-weight: 700;
            white-space: nowrap;
        }
        .ajd-source-tag.is-insource {
            background: #ecfdf5;
            color: #047857;
            border: 1px solid #a7f3d0;
        }
        .ajd-source-tag.is-outsource {
            background: #fff7ed;
            color: #c2410c;
            border: 1px solid #fed7aa;
        }
        .ajd-party-tag {
            background: #f1f5f9;
            color: var(--slate-700);
            border: 1px solid #cbd9ee;
            max-width: 190px;
            overflow: hidden;
            text-overflow: ellipsis;
        }
        .ajd-tax-label-wrap {
            display: inline-flex;
            align-items: center;
            gap: 5px;
        }
        .ajd-tax-info-btn {
            width: 16px;
            height: 16px;
            border-radius: 50%;
            border: none;
            background: #e2ecf9;
            color: var(--blue-600);
            font-size: 11px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            padding: 0;
            cursor: pointer;
            flex-shrink: 0;
            transition: background-color 0.16s ease, color 0.16s ease;
        }
        .ajd-tax-info-btn:hover,
        .ajd-tax-info-btn:focus-visible {
            background: var(--blue-600);
            color: #ffffff;
            outline: none;
        }
        .ajd-tax-tooltip {
            position: fixed;
            z-index: 320;
            min-width: 195px;
            max-width: 270px;
            background: #0b2e6b;
            color: #ffffff;
            border: 1px solid rgba(147, 184, 243, 0.45);
            border-radius: 10px;
            padding: 9px 11px;
            box-shadow: 0 16px 34px -8px rgba(6, 26, 62, 0.45);
            font-size: 11.5px;
            pointer-events: none;
            display: none;
        }
        .ajd-tax-tooltip.open {
            display: block;
        }
        .ajd-tax-tip-title {
            font-size: 10.5px;
            font-weight: 800;
            text-transform: uppercase;
            letter-spacing: 0.04em;
            color: #93c5fd;
            border-bottom: 1px solid rgba(255, 255, 255, 0.16);
            padding-bottom: 4px;
            margin-bottom: 5px;
        }
        .ajd-tax-tip-row {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 12px;
            padding: 2px 0;
            font-weight: 600;
        }
        .ajd-tax-tip-row .mono {
            color: #ffffff;
            font-weight: 700;
        }
        .ajd-item-idx {
            width: 22px;
            height: 22px;
            border-radius: 999px;
            background: #eef4fc;
            color: var(--blue-600);
            font-family: var(--font-mono);
            font-size: 11.5px;
            font-weight: 800;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            flex-shrink: 0;
        }
        .ajd-item-title {
            font-size: 13px;
            font-weight: 700;
            color: var(--navy-900);
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }
        .ajd-item-sum-right {
            display: inline-flex;
            align-items: center;
            gap: 12px;
            flex-shrink: 0;
        }
        .ajd-item-qty {
            font-family: var(--font-mono);
            font-size: 12px;
            font-weight: 600;
            color: var(--slate-600);
        }
        .ajd-item-total {
            font-family: var(--font-mono);
            font-size: 13px;
            font-weight: 800;
            color: var(--navy-900);
            min-width: 84px;
            text-align: right;
        }
        .ajd-item-body {
            display: grid;
            border-top: 1px dashed #dce6f5;
            background: #fcfdff;
            padding: 8px 12px;
            grid-template-columns: repeat(3, minmax(0, 1fr)) 68px;
            gap: 8px 12px;
            align-items: center;
        }
        .ajd-col {
            display: flex;
            flex-direction: column;
            gap: 3px;
            min-width: 0;
        }
        .ajd-col-mid {
            border-left: 1px solid #e2ebf8;
            padding-left: 12px;
        }
        .ajd-col-last {
            border-left: 1px solid #e2ebf8;
            border-right: 1px solid #e2ebf8;
            padding: 0 12px;
        }
        .ajd-kv {
            display: flex;
            align-items: baseline;
            justify-content: space-between;
            gap: 8px;
            font-size: 12px;
        }
        .ajd-k {
            color: var(--slate-500);
            font-weight: 600;
            white-space: nowrap;
        }
        .ajd-v {
            color: var(--navy-900);
            font-weight: 700;
            text-align: right;
            overflow-wrap: anywhere;
        }
        .ajd-v.mono {
            font-family: var(--font-mono);
        }
        .ajd-col-actions {
            display: flex;
            flex-direction: row;
            gap: 6px;
            align-items: center;
            justify-content: flex-end;
        }
        .ajd-col-actions .btn-mini.is-icon-only {
            width: 28px;
            height: 28px;
            padding: 0;
            border-radius: 7px;
            font-size: 13px;
            justify-content: center;
        }
        .ajd-totals-bar {
            margin-top: 10px;
            border: 1.5px solid #93b8f3;
            background: linear-gradient(135deg, #eff6ff 0%, #e0edff 100%);
            border-radius: 12px;
            padding: 10px 14px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 12px;
            flex-wrap: wrap;
            flex-shrink: 0;
        }
        .ajd-dialog .approval-card-header,
        #addJobDetailsForm .form-footer-actions {
            flex-shrink: 0;
        }
        @media (max-width: 720px) {
            .ajd-customer-bar,
            .ajd-item-body {
                grid-template-columns: minmax(0, 1fr);
            }
            .ajd-col-mid,
            .ajd-col-last {
                border-left: none;
                border-right: none;
                border-top: 1px solid #e2ebf8;
                padding: 6px 0 0;
            }
            .ajd-col-last {
                border-bottom: 1px solid #e2ebf8;
                padding-bottom: 6px;
            }
            .ajd-col-actions {
                flex-direction: row;
                justify-content: flex-end;
            }
            .ajd-col-actions .btn-mini {
                width: auto;
            }
        }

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
            flex-shrink: 0;
        }

        @media (max-width: 900px) {
            body { height: auto; min-height: 100vh; overflow-y: auto; overflow-x: clip; }
            .app-shell, .main-canvas, .jo-main-card > .info-card-body, .jo-orders-shell { overflow: visible; }
            .jo-orders-list { max-height: 65vh; }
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
            .job-modal-overlay { padding: 10px; }
            .form-body { padding: 12px 14px 14px; }
            .jobs-unified-header { padding: 12px 14px; }
            .jobs-header-controls { justify-content: flex-start; width: 100%; }
            .jobs-header-controls .hdr-filter-bar { justify-content: flex-start; }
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
            .jobs-header-controls .hdr-search-wrap { flex: 1 1 100%; max-width: 100%; }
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
        <!-- Job Listing Card with Combined Header Bar -->
        <section class="info-card jo-main-card">
            <div class="jobs-unified-header">
                <div class="title-with-back">
                    <button type="button" class="btn-back-dash" onclick="goBackPage()" aria-label="Go Back" title="Go Back">
                        <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <polyline points="15 18 9 12 15 6"></polyline>
                        </svg>
                    </button>
                    <div class="jobs-title-group">
                        <h1>Job Orders</h1>
                        <span class="count-badge" id="jobCountBadge" title="Job orders count">${transactionGroups?.size() ?: 0}</span>
                    </div>
                </div>
                <div class="jobs-header-controls">
                    <div class="hdr-filter-bar" aria-label="Filter job orders">
                        <div class="hdr-search-wrap" id="jobSearchWrap">
                            <i class="bi bi-search"></i>
                            <input type="text" id="jobSearchFilter" class="hdr-search-input" placeholder="Search Job, Customer, Mobile..." autocomplete="off" aria-autocomplete="list" aria-controls="jobSearchSuggestions" aria-expanded="false"/>
                            <button type="button" id="jobSearchClearBtn" class="hdr-search-clear" aria-label="Clear search">&times;</button>
                            <div class="hdr-search-suggest-menu" id="jobSearchSuggestions" role="listbox"></div>
                        </div>
                        <div class="hdr-date-wrap" id="jobDateRangeWrap">
                            <button type="button" id="jobDateRangeFilterBtn" class="hdr-date-chip ${hasDateFilterSelected ? 'is-active' : ''}" aria-haspopup="true" aria-expanded="false" title="Select From – To date range" onclick="toggleDateRangeMenu(event)">
                                <i class="bi bi-calendar-range"></i>
                                <span>${dateRangeLabel}</span>
                                <i class="bi bi-chevron-down" style="font-size:10px; opacity:0.85;"></i>
                            </button>
                            <div class="hdr-date-popover" id="jobDateRangeMenu" role="dialog" aria-label="Filter by date range" onclick="event.stopPropagation();">
                                <div class="hdr-date-pop-head">
                                    <span class="hdr-date-pop-title"><i class="bi bi-calendar3"></i> Select Date Range</span>
                                    <button type="button" class="hdr-date-today-btn" onclick="applyDatePreset('today')">Today</button>
                                </div>
                                <div class="hdr-date-pop-body">
                                    <div class="hdr-date-presets">
                                        <button type="button" class="hdr-date-preset-btn" onclick="applyDatePreset('yesterday')">Yesterday</button>
                                        <button type="button" class="hdr-date-preset-btn" onclick="applyDatePreset('last7')">Last 7 Days</button>
                                        <button type="button" class="hdr-date-preset-btn" onclick="applyDatePreset('last30')">Last 30 Days</button>
                                        <button type="button" class="hdr-date-preset-btn" onclick="applyDatePreset('month')">This Month</button>
                                    </div>
                                    <div class="hdr-date-fields">
                                        <div class="hdr-date-field-row">
                                            <label for="jobFromDateFilter"><i class="bi bi-calendar-event"></i> From Date</label>
                                            <input type="date" id="jobFromDateFilter" class="form-control hdr-pop-date-input" value="${fromDateStr}" max="${todayDateStr}" onclick="if(typeof this.showPicker==='function'){try{this.showPicker();}catch(e){}}"/>
                                        </div>
                                        <div class="hdr-date-field-row">
                                            <label for="jobToDateFilter"><i class="bi bi-calendar-check"></i> To Date</label>
                                            <input type="date" id="jobToDateFilter" class="form-control hdr-pop-date-input" value="${toDateStr}" max="${todayDateStr}" onclick="if(typeof this.showPicker==='function'){try{this.showPicker();}catch(e){}}"/>
                                        </div>
                                    </div>
                                    <div class="hdr-date-error" id="jobDateRangeError" role="alert"></div>
                                    <div class="hdr-date-pop-foot">
                                        <button type="button" id="jobDateClearBtn" class="btn-cancel" style="padding:5px 12px; font-size:12px;" onclick="clearDateRangeFilter()">Clear</button>
                                        <button type="button" id="jobDateApplyBtn" class="btn-save-job" style="padding:5px 14px; font-size:12px;" onclick="navigateWithDateRange()">Apply</button>
                                    </div>
                                </div>
                            </div>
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
                            <option value="PAYMENT_PENDING">Payment Pending</option>
                            <option value="COMPLETED">Completed</option>
                        </select>
                        <button type="button" id="clearJobFiltersBtn" class="btn-reset-filters" disabled>
                            <i class="bi bi-arrow-counterclockwise"></i> Reset
                        </button>
                    </div>
                    <button type="button" id="topCreateJobBtn" class="btn-create-job" onclick="openAddJobDetailsModal(true)">
                        <i class="bi bi-plus-circle-fill"></i> Create Job Order
                    </button>
                </div>
            </div>

            <div class="info-card-body" style="padding: 0;">
                <div class="jo-orders-shell">
                    <div class="jo-list-head" aria-hidden="true">
                        <span>S.NO</span>
                        <span>Transaction Number</span>
                        <span>Customer Name</span>
                        <span>Contact Number</span>
                        <span>Received Amount</span>
                        <span>Payment Type</span>
                        <span>Roundoff / Loss</span>
                        <span>CR</span>
                        <span>DR</span>
                        <span>Status</span>
                    </div>
                    <g:if test="${transactionGroups}">
                        <div class="jo-orders-list" id="jobsTableWrap">
                            <g:each in="${transactionGroups}" var="txn" status="tIdx">
                                <div class="jo-order-card"
                                     data-business="${txn.businessTypes?.join(',') ?: 'E_SEVAI'}"
                                     data-business-label="${txn.businessLabels?.join(', ') ?: 'Job Service'}"
                                     data-status="${txn.overallStatus}"
                                     data-completed-count="${txn.completedCount ?: 0}"
                                     data-pending-count="${txn.pendingCount ?: 0}"
                                     data-paid-amt="${txn.paidAmount ?: 0}"
                                     data-unpaid-amt="${txn.unpaidAmount ?: 0}"
                                     data-loss-amt="${txn.lossAmount ?: 0}"
                                     data-service="${txn.items?.collect { it.serviceName }?.findAll { it }?.unique()?.join(', ') ?: ''}"
                                     data-job-number="${txn.transactionNumber}"
                                     data-customer="${txn.customerName ?: 'Walk-in Customer'}"
                                     data-mobile="${txn.customerMobile ?: ''}"
                                     data-paper-size="${txn.items?.collect { it.paperSize }?.findAll { it }?.unique()?.join(', ') ?: ''}">
                                    <button type="button" class="jo-order-summary" aria-expanded="false" onclick="toggleJobOrderCard(this)">
                                        <span class="jo-sno-badge">${tIdx + 1}</span>
                                        <span>
                                            <span class="mono" style="display:block; font-weight:700; font-size:13px; color:var(--navy-900);">${txn.transactionNumber}</span>
                                            <span style="display:block; font-size:11px; color:var(--slate-500); margin-top:1px;">
                                                <g:formatDate date="${txn.dateCreated}" format="dd MMM yyyy"/>
                                                <g:if test="${txn.items?.size() > 1}">
                                                    &bull; ${txn.items.size()} jobs
                                                </g:if>
                                            </span>
                                        </span>
                                        <span style="font-weight:600; font-size:13px; color:var(--slate-900); min-width:0; overflow:hidden; text-overflow:ellipsis; white-space:nowrap;">
                                            ${txn.customerName ?: 'Walk-in Customer'}
                                        </span>
                                        <span class="mono" style="font-size:12.5px; color:var(--slate-600);">
                                            ${txn.customerMobile ?: '-'}
                                        </span>
                                        <span style="display:flex; flex-direction:column; align-items:center; gap:2px;">
                                            <span class="mono" style="font-weight:800; font-size:13.5px; color:${txn.receivedAmount > 0 ? 'var(--navy-900)' : 'var(--slate-400)'};">
                                                &#8377;<g:formatNumber number="${txn.receivedAmount ?: 0}" type="number" minFractionDigits="2" maxFractionDigits="2"/>
                                            </span>
                                            <span class="mono" style="font-size:10.5px; font-weight:600; color:var(--slate-500);">
                                                Order: &#8377;<g:formatNumber number="${txn.totalPaidAmount ?: 0}" type="number" minFractionDigits="2" maxFractionDigits="2"/>
                                            </span>
                                        </span>
                                        <span style="display:flex; flex-direction:column; align-items:center; gap:2px;">
                                            <span class="jo-pay-type-pill ${txn.paymentModeCode?.toLowerCase() ?: 'pending'}">${txn.paymentTypeLabel ?: 'Pending'}</span>
                                            <g:if test="${txn.paymentModeCode == 'UPI_CASH'}">
                                                <span class="mono" style="font-size:10px; font-weight:600; color:var(--slate-500);">
                                                    &#8377;<g:formatNumber number="${txn.upiPartAmount ?: 0}" type="number" minFractionDigits="2" maxFractionDigits="2"/> + &#8377;<g:formatNumber number="${txn.cashPartAmount ?: 0}" type="number" minFractionDigits="0" maxFractionDigits="0"/>
                                                </span>
                                            </g:if>
                                        </span>
                                        <span style="display:flex; flex-direction:column; align-items:center; gap:2px;">
                                            <g:if test="${txn.paymentModeCode in ['CASH', 'UPI_CASH']}">
                                                <g:if test="${(txn.roundoffDiff ?: 0) < 0}">
                                                    <span class="jo-roundoff-tag is-loss mono">-&#8377;<g:formatNumber number="${-(txn.roundoffDiff)}" type="number" minFractionDigits="2" maxFractionDigits="2"/> Loss</span>
                                                </g:if>
                                                <g:elseif test="${(txn.roundoffDiff ?: 0) > 0}">
                                                    <span class="jo-roundoff-tag is-gain mono">+&#8377;<g:formatNumber number="${txn.roundoffDiff}" type="number" minFractionDigits="2" maxFractionDigits="2"/> Roundoff</span>
                                                </g:elseif>
                                                <g:else>
                                                    <span class="jo-roundoff-tag is-even mono">&#8377;0.00</span>
                                                </g:else>
                                            </g:if>
                                            <g:else>
                                                <span class="mono" style="font-size:12px; color:var(--slate-400);">-</span>
                                            </g:else>
                                        </span>
                                        <span style="display:flex; justify-content:center;">
                                            <span class="jo-crdr-tag ${(txn.crAmount ?: 0) > 0 ? 'is-cr' : 'is-zero'} mono">
                                                &#8377;<g:formatNumber number="${txn.crAmount ?: 0}" type="number" minFractionDigits="2" maxFractionDigits="2"/>
                                            </span>
                                        </span>
                                        <span style="display:flex; justify-content:center;">
                                            <span class="jo-crdr-tag ${(txn.drAmount ?: 0) > 0 ? 'is-dr' : 'is-zero'} mono">
                                                &#8377;<g:formatNumber number="${txn.drAmount ?: 0}" type="number" minFractionDigits="2" maxFractionDigits="2"/>
                                            </span>
                                        </span>
                                        <span class="jo-status-cell">
                                            <span class="status-pill ${txn.overallStatus?.toLowerCase()}">${txn.overallStatus == 'PAYMENT_IN_PROGRESS' ? 'PAYMENT IN PROCESS' : txn.overallStatus?.replace('_', ' ')}</span>
                                            <i class="bi bi-chevron-down jo-expand-chevron"></i>
                                        </span>
                                    </button>
                                    <div class="jo-order-details">
                                        <div class="jo-order-details-box" onclick="event.stopPropagation();">
                                            <div class="jo-txn-items-wrap">
                                                <table class="jo-txn-items-table">
                                                    <thead>
                                                        <tr>
                                                            <th>Job Name</th>
                                                            <th>Qty</th>
                                                            <th>Party Type</th>
                                                            <th>Party Name</th>
                                                            <th>Party Charge</th>
                                                            <th>Service Charge</th>
                                                            <th>Disc</th>
                                                            <th>Tax</th>
                                                            <th>GTotal</th>
                                                            <th>Status</th>
                                                            <th>Actions</th>
                                                        </tr>
                                                    </thead>
                                                    <tbody>
                                                        <g:set var="txnItemCount" value="${txn.itemDetails?.size() ?: 1}"/>
                                                        <g:each in="${txn.itemDetails}" var="d" status="dIdx">
                                                            <g:set var="job" value="${d.job}"/>
                                                            <tr>
                                                                <td>
                                                                    <div style="font-weight:700; color:var(--navy-900);">${job.serviceName}</div>
                                                                    <span class="biz-badge ${d.bizCode?.toLowerCase()}" style="margin-top:2px; margin-bottom:0;">${d.bizLabel}</span>
                                                                </td>
                                                                <td class="mono" style="font-weight:700;">${job.quantity ?: 1}</td>
                                                                <td>
                                                                    <span class="ajd-source-tag ${d.sourceType == 'Outsource' ? 'is-outsource' : 'is-insource'}">${d.sourceType}</span>
                                                                </td>
                                                                <td>${d.partyName}</td>
                                                                <td class="mono">&#8377;<g:formatNumber number="${d.partyCharge ?: 0}" type="number" minFractionDigits="2" maxFractionDigits="2"/></td>
                                                                <td class="mono">&#8377;<g:formatNumber number="${d.serviceCharge ?: 0}" type="number" minFractionDigits="2" maxFractionDigits="2"/></td>
                                                                <td class="mono">${d.discountDisplay}</td>
                                                                <td class="mono">${d.taxDisplay}</td>
                                                                <td class="mono" style="font-weight:800; color:var(--navy-900);">&#8377;<g:formatNumber number="${job.feeAmount ?: 0}" type="number" minFractionDigits="2" maxFractionDigits="2"/></td>
                                                                <g:if test="${dIdx == 0}">
                                                                    <td rowspan="${txnItemCount}" style="${txnItemCount > 1 ? 'border-left: 1px solid #e2ebf8; border-bottom: none; background: #fafcff;' : ''}"><span class="status-pill ${txn.overallStatus?.toLowerCase()}">${txn.overallStatus == 'PAYMENT_IN_PROGRESS' ? 'PAYMENT IN PROCESS' : txn.overallStatus?.replace('_', ' ')}</span></td>
                                                                    <td rowspan="${txnItemCount}" style="${txnItemCount > 1 ? 'border-bottom: none; background: #fafcff;' : ''}">
                                                                        <div class="row-actions">
                                                                            <g:if test="${!(txn.overallStatus in ['COMPLETED', 'CANCELLED'])}">
                                                                                <button type="button"
                                                                                        class="btn-mini payment"
                                                                                        title="Make Payment"
                                                                                        data-id="${job.id}"
                                                                                        data-txn-no="${txn.transactionNumber}"
                                                                                        data-biz-type="${d.bizCode}"
                                                                                        data-service-name="${job.serviceName}"
                                                                                        data-qty="${job.quantity ?: 1}"
                                                                                        data-discount="${d.cleanDiscountVal}"
                                                                                        data-status="${txn.overallStatus}"
                                                                                        onclick="event.stopPropagation(); openPaymentFromOrderRow(this)">
                                                                                    <i class="bi bi-credit-card-fill"></i> Make Payment
                                                                                </button>
                                                                            </g:if>
                                                                            <g:if test="${txn.overallStatus == 'COMPLETED'}">
                                                                                <button type="button" class="btn-mini view is-icon-only"
                                                                                        title="View"
                                                                                        aria-label="View"
                                                                                        data-id="${job.id}"
                                                                                        data-txn-no="${txn.transactionNumber}"
                                                                                        data-biz-type="${d.bizCode}"
                                                                                        data-service-name="${job.serviceName}"
                                                                                        data-qty="${job.quantity ?: 1}"
                                                                                        data-discount="${d.cleanDiscountVal}"
                                                                                        data-status="${txn.overallStatus}"
                                                                                        onclick="openEditTransactionModal(this)">
                                                                                    <i class="bi bi-eye"></i>
                                                                                </button>
                                                                            </g:if>
                                                                            <g:else>
                                                                                <button type="button" class="btn-mini edit is-icon-only"
                                                                                        title="Edit"
                                                                                        aria-label="Edit"
                                                                                        data-id="${job.id}"
                                                                                        data-txn-no="${txn.transactionNumber}"
                                                                                        data-biz-type="${d.bizCode}"
                                                                                        data-service-name="${job.serviceName}"
                                                                                        data-qty="${job.quantity ?: 1}"
                                                                                        data-discount="${d.cleanDiscountVal}"
                                                                                        data-status="${txn.overallStatus}"
                                                                                        onclick="openEditTransactionModal(this)">
                                                                                    <i class="bi bi-pencil-square"></i>
                                                                                </button>
                                                                            </g:else>
                                                                            <form action="${createLink(controller: 'jobOrder', action: 'delete', id: job.id)}" method="POST" style="margin: 0;">
                                                                                <input type="hidden" name="transactionNumber" value="${txn.transactionNumber}"/>
                                                                                <button type="submit" class="btn-mini del is-icon-only" title="Delete" aria-label="Delete">
                                                                                    <i class="bi bi-trash3"></i>
                                                                                </button>
                                                                            </form>
                                                                        </div>
                                                                    </td>
                                                                </g:if>
                                                            </tr>
                                                        </g:each>
                                                    </tbody>
                                                </table>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </g:each>
                        </div>
                        <div class="empty-state" id="jobFilteredEmptyState" style="display: none;">No records found</div>
                    </g:if>
                    <g:else>
                        <div class="empty-state">No records found</div>
                    </g:else>
                </div>
                <div class="jo-summary-bar" id="jobSummaryFooterBar" aria-label="Job orders summary">
                    <div class="jo-stat-pill is-pending">
                        <span class="jo-stat-icon"><i class="bi bi-hourglass-split"></i></span>
                        <div class="jo-stat-meta">
                            <span class="jo-stat-lbl">Pending Jobs</span>
                            <span class="jo-stat-val" id="joStatPendingCount">${jobSummaryStats?.pendingCount ?: 0}</span>
                        </div>
                    </div>
                    <div class="jo-stat-pill is-completed">
                        <span class="jo-stat-icon"><i class="bi bi-check-circle-fill"></i></span>
                        <div class="jo-stat-meta">
                            <span class="jo-stat-lbl">Completed Jobs</span>
                            <span class="jo-stat-val" id="joStatCompletedCount">${jobSummaryStats?.completedCount ?: 0}</span>
                        </div>
                    </div>
                    <div class="jo-stat-pill is-unpaid">
                        <span class="jo-stat-icon"><i class="bi bi-cash-coin"></i></span>
                        <div class="jo-stat-meta">
                            <span class="jo-stat-lbl">Total Unpaid Amount</span>
                            <span class="jo-stat-val" id="joStatUnpaidAmount">&#8377;<g:formatNumber number="${jobSummaryStats?.unpaidAmount ?: 0}" type="number" minFractionDigits="2" maxFractionDigits="2"/></span>
                        </div>
                    </div>
                    <div class="jo-stat-pill is-loss">
                        <span class="jo-stat-icon"><i class="bi bi-graph-down-arrow"></i></span>
                        <div class="jo-stat-meta">
                            <span class="jo-stat-lbl">Total Loss</span>
                            <span class="jo-stat-val" id="joStatLossAmount">&#8377;<g:formatNumber number="${jobSummaryStats?.lossAmount ?: 0}" type="number" minFractionDigits="2" maxFractionDigits="2"/></span>
                        </div>
                    </div>
                    <div class="jo-stat-pill is-paid">
                        <span class="jo-stat-icon"><i class="bi bi-wallet2"></i></span>
                        <div class="jo-stat-meta">
                            <span class="jo-stat-lbl">Total Paid Amount</span>
                            <span class="jo-stat-val" id="joStatPaidAmount">&#8377;<g:formatNumber number="${jobSummaryStats?.paidAmount ?: 0}" type="number" minFractionDigits="2" maxFractionDigits="2"/></span>
                        </div>
                    </div>
                </div>
            </div>
        </section>
    </main>
</div>

<footer class="site-footer">
    <span>&copy; ${new java.text.SimpleDateFormat('yyyy').format(new Date())} EOS. All rights reserved.</span>
</footer>

<!-- Add Job Details Window (Pre-selector Cart before Job Order Details) -->
<div class="job-modal-overlay ${showForm ? 'open' : ''}" id="addJobDetailsPanel" role="dialog" aria-modal="true" aria-labelledby="addJobDetailsTitle">
    <section class="info-card job-modal-dialog ajd-dialog">
        <div class="approval-card-header">
            <h2 id="addJobDetailsTitle"><i class="bi bi-layers-fill"></i> Add Job Details</h2>
            <button type="button" class="flash-close" style="color: #ffffff; font-size: 20px;" onclick="toggleAddJobDetailsModal(false)" aria-label="Close">&times;</button>
        </div>
        <form action="${createLink(controller: 'jobOrder', action: 'save')}" method="POST" class="form-body" id="addJobDetailsForm">
            <input type="hidden" name="orderMode" value="batch"/>
            <input type="hidden" id="ajdTransactionNumberInput" name="transactionNumber" value=""/>
            <input type="hidden" id="ajdItemsJsonInput" name="itemsJson" value="[]"/>
            <input type="hidden" id="ajdOrderStatusInput" name="orderStatus" value="PENDING"/>
            <input type="hidden" id="ajdPaymentModeInput" name="paymentMode" value="CASH"/>
            <input type="hidden" id="ajdPaymentStatusInput" name="paymentStatus" value="PENDING"/>
            <input type="hidden" id="ajdPaidAmountInput" name="paidAmount" value="0.00"/>
            <input type="hidden" id="ajdCrAmountInput" name="crAmount" value="0.00"/>
            <input type="hidden" id="ajdDrAmountInput" name="drAmount" value="0.00"/>
            <input type="hidden" id="ajdPaymentNotesInput" name="paymentNotes" value=""/>
            <input type="hidden" id="ajdCashBreakdownInput" name="cashBreakdownJson" value=""/>
            <input type="hidden" id="ajdUpiIdInput" name="upiId" value="${shopUpiId ?: ''}"/>

            <div class="ajd-customer-bar">
                <div class="form-group">
                    <label class="form-label" for="ajdCustomerName">Customer Name</label>
                    <input type="text" id="ajdCustomerName" name="customerName" class="form-control" placeholder="Walk-in Customer"/>
                </div>
                <div class="form-group">
                    <label class="form-label" for="ajdCustomerMobile">Contact Number</label>
                    <input type="text" id="ajdCustomerMobile" name="customerMobile" class="form-control" placeholder="Enter mobile number"/>
                </div>
            </div>

            <div class="ajd-box" id="addJobSelectBox">
                <div class="ajd-box-head">
                    <span class="ajd-box-title">
                        <i class="bi bi-briefcase-fill" style="color: var(--blue-600);"></i>
                        Job Details List
                        <span class="count-badge" id="ajdItemCountBadge">0</span>
                        <span id="ajdDraftStatusPill" class="status-pill pending" style="display: none; min-width: auto; font-size: 10.5px; padding: 2px 9px;">PENDING</span>
                    </span>
                    <button type="button" id="ajdAddJobBtn" class="btn-save-job" style="padding: 6px 13px; font-size: 12.5px;" onclick="openJobSelectorFromCart(-1)">
                        <i class="bi bi-plus-circle-fill"></i> Add Job
                    </button>
                </div>

                <button type="button" class="ajd-empty-picker" id="ajdEmptyPickerBox" onclick="openJobSelectorFromCart(-1)">
                    <i class="bi bi-plus-square-dotted"></i>
                    <strong>Select Job Details</strong>
                    <span>Click here to pick Business Type, Job Name, Party &amp; Tax details</span>
                </button>

                <div class="ajd-cart-list" id="ajdCartList" style="display: none;"></div>
            </div>

            <div class="ajd-totals-bar">
                <div style="display:flex; align-items:center; gap:10px; flex-wrap:wrap;">
                    <span class="jo-grand-label">Total Payable</span>
                    <div id="ajdCrDrSummaryBadges" style="display:none; align-items:center; gap:6px; flex-wrap:wrap;">
                        <span class="jo-crdr-tag is-cr mono" id="ajdSummaryCrPill" style="display:none;">CR: &#8377;<span id="ajdSummaryCrVal">0.00</span></span>
                        <span class="jo-crdr-tag is-dr mono" id="ajdSummaryDrPill" style="display:none;">DR: &#8377;<span id="ajdSummaryDrVal">0.00</span></span>
                    </div>
                </div>
                <span class="jo-grand-val" id="ajdGrandTotalVal">&#8377;0.00</span>
            </div>

            <div class="form-footer-actions">
                <button type="button" id="ajdCancelBtn" class="btn-cancel" onclick="toggleAddJobDetailsModal(false)">Cancel</button>
                <button type="button" id="savePendingJobOrderBtn" class="btn-save-secondary" onclick="saveJobOrderAsPaymentPending()" disabled>
                    <i class="bi bi-check-lg"></i> Save as Draft
                </button>
                <button type="button" id="saveBatchJobOrderBtn" class="btn-save-job" onclick="openJobPaymentModal()" disabled>
                    <i class="bi bi-credit-card-fill"></i> Make Payment
                </button>
            </div>
        </form>
    </section>
</div>

<style>
.pay-modal-dialog {
    width: 820px;
    max-width: calc(100vw - 24px);
    max-height: calc(100vh - 24px);
    display: flex;
    flex-direction: column;
    overflow: hidden;
    resize: none;
}
.pay-modal-body {
    padding: 10px 16px 12px;
    overflow-y: auto;
    flex: 1;
    min-height: 0;
}
.pay-summary-strip {
    display: grid;
    grid-template-columns: 1fr auto;
    gap: 6px 14px;
    padding: 7px 12px;
    border-radius: 9px;
    background: #f8fafc;
    border: 1px solid var(--slate-200);
    margin-bottom: 10px;
    align-items: center;
}
.pay-summary-meta {
    display: flex;
    flex-direction: column;
    gap: 2px;
    min-width: 0;
}
.pay-summary-customer {
    font-size: 13.5px;
    font-weight: 700;
    color: var(--navy-900);
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
}
.pay-summary-sub {
    font-size: 11.5px;
    color: var(--slate-500);
    font-weight: 600;
}
.pay-summary-total {
    text-align: right;
}
.pay-summary-total-label {
    display: block;
    font-size: 10.5px;
    font-weight: 700;
    text-transform: uppercase;
    letter-spacing: 0.4px;
    color: var(--slate-500);
}
.pay-summary-total-val {
    font-size: 20px;
    font-weight: 800;
    color: var(--navy-900);
}
.pay-tabs-bar {
    display: flex;
    gap: 6px;
    border-bottom: 1px solid var(--slate-200);
    margin-bottom: 14px;
    padding-bottom: 8px;
}
.pay-tab-btn {
    padding: 6px 12px;
    border-radius: 7px;
    border: 1px solid transparent;
    background: transparent;
    font-size: 12.5px;
    font-weight: 700;
    color: var(--slate-500);
    cursor: pointer;
    display: inline-flex;
    align-items: center;
    gap: 6px;
}
.pay-tab-btn.active {
    background: #eff6ff;
    border-color: #bfdbfe;
    color: var(--blue-700);
}
.pay-tab-btn.disabled-tab {
    opacity: 0.55;
    cursor: not-allowed;
}
.pay-mode-grid {
    display: grid;
    grid-template-columns: repeat(2, 1fr);
    gap: 8px;
    margin-bottom: 9px;
}
.pay-mode-pill {
    padding: 7px 8px;
    border-radius: 8px;
    border: 1.5px solid var(--slate-200);
    background: #ffffff;
    color: var(--slate-700);
    font-size: 12px;
    font-weight: 700;
    display: flex;
    flex-direction: row;
    align-items: center;
    justify-content: center;
    gap: 6px;
    cursor: pointer;
    transition: all 0.15s ease;
}
.pay-mode-pill:hover {
    border-color: var(--blue-400);
    background: #f8fbff;
}
.pay-mode-pill.active {
    border-color: var(--blue-600);
    background: #eff6ff;
    color: var(--blue-700);
    box-shadow: 0 0 0 2px rgba(37, 99, 235, 0.12);
}
.pay-placeholder-box {
    border: 1.5px dashed #cbd5e1;
    border-radius: 10px;
    background: #f8fafc;
    padding: 16px;
    text-align: center;
    margin-bottom: 16px;
}
.pay-placeholder-box i {
    font-size: 22px;
    color: var(--blue-600);
    display: block;
    margin-bottom: 6px;
}
.pay-placeholder-title {
    font-size: 13px;
    font-weight: 700;
    color: var(--navy-900);
    margin-bottom: 3px;
}
.pay-placeholder-desc {
    font-size: 12px;
    color: var(--slate-500);
    line-height: 1.4;
}
.pay-unified-grid {
    display: grid;
    grid-template-columns: 290px 1fr;
    gap: 12px;
    align-items: stretch;
    margin-bottom: 10px;
}
.pay-upi-box {
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: space-between;
    gap: 8px;
    border: 1px solid var(--slate-200);
    border-radius: 9px;
    background: #f8fafc;
    padding: 10px 12px;
}
.pay-upi-head {
    width: 100%;
    display: flex;
    align-items: center;
    justify-content: space-between;
    font-size: 12px;
    font-weight: 800;
    color: var(--navy-900);
}
.pay-upi-qr-card {
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: 5px;
}
.pay-upi-qr-frame {
    width: 146px;
    height: 146px;
    border-radius: 10px;
    border: 1.5px solid var(--slate-200);
    background: #ffffff;
    padding: 6px;
    display: flex;
    align-items: center;
    justify-content: center;
    box-shadow: 0 3px 10px rgba(15, 23, 42, 0.06);
}
.pay-upi-qr-frame svg {
    width: 100%;
    height: 100%;
    display: block;
}
.pay-upi-qr-empty {
    text-align: center;
    color: var(--slate-400);
    font-size: 11px;
    font-weight: 600;
    padding: 6px;
    line-height: 1.3;
}
.pay-upi-qr-empty i {
    display: block;
    font-size: 28px;
    color: var(--slate-400);
    margin-bottom: 4px;
}
.pay-upi-qr-amt {
    font-size: 11.5px;
    font-weight: 800;
    color: var(--navy-900);
    background: #eff6ff;
    border: 1px solid #bfdbfe;
    padding: 3px 9px;
    border-radius: 999px;
    white-space: nowrap;
}
.pay-upi-details {
    width: 100%;
    display: flex;
    flex-direction: column;
    gap: 6px;
    min-width: 0;
}
.pay-upi-amt-row {
    display: flex;
    align-items: center;
    gap: 6px;
}
.pay-upi-amt-input {
    flex: 1;
    min-width: 0;
    -moz-appearance: textfield;
    appearance: textfield;
    text-align: right;
    font-family: var(--font-mono);
    font-weight: 700;
}
.pay-upi-action-btn {
    height: 32px;
    padding: 0 10px;
    border-radius: 8px;
    font-size: 11.5px;
    font-weight: 700;
    cursor: pointer;
    display: inline-flex;
    align-items: center;
    justify-content: center;
    white-space: nowrap;
    transition: all 0.15s ease;
}
.pay-upi-action-btn.is-full {
    border: 1px solid #bfdbfe;
    background: #eff6ff;
    color: #1d4ed8;
}
.pay-upi-action-btn.is-full:hover {
    border-color: var(--blue-600);
    background: #dbeafe;
    color: var(--navy-900);
}
.pay-upi-action-btn.is-clear {
    border: 1px solid var(--slate-200);
    background: #ffffff;
    color: var(--slate-600);
}
.pay-upi-action-btn.is-clear:hover {
    border-color: #94a3b8;
    background: #f1f5f9;
    color: var(--slate-900);
}
.pay-upi-amt-input::-webkit-inner-spin-button,
.pay-upi-amt-input::-webkit-outer-spin-button {
    -webkit-appearance: none;
    margin: 0;
}
.pay-upi-confirm-chk {
    display: inline-flex;
    align-items: center;
    justify-content: center;
    gap: 7px;
    font-size: 12px;
    font-weight: 700;
    color: var(--navy-900);
    cursor: pointer;
    user-select: none;
    padding-top: 2px;
}
.pay-upi-confirm-chk.is-disabled {
    opacity: 0.5;
    cursor: not-allowed;
}
.pay-upi-confirm-chk input {
    width: 15px;
    height: 15px;
    accent-color: var(--blue-600);
    cursor: pointer;
}
.pay-cash-panel {
    position: relative;
    display: flex;
    flex-direction: column;
    transition: opacity 0.18s ease;
}
.pay-cash-panel.is-locked {
    opacity: 0.48;
    pointer-events: none;
    user-select: none;
}
.pay-cash-lock-note {
    display: none;
    font-size: 11px;
    font-weight: 700;
    color: #166534;
    background: #dcfce7;
    border: 1px solid #86efac;
    border-radius: 6px;
    padding: 3px 8px;
    margin-bottom: 6px;
    text-align: center;
}
.pay-cash-panel.is-locked .pay-cash-lock-note {
    display: block;
}
.pay-denom-table-wrap {
    border: 1px solid var(--slate-200);
    border-radius: 9px;
    background: #ffffff;
    overflow: hidden;
    flex: 1;
}
@media (max-width: 760px) {
    .pay-unified-grid {
        grid-template-columns: 1fr;
    }
}
.pay-denom-table {
    width: 100%;
    table-layout: fixed;
    border-collapse: collapse;
    font-size: 12px;
}
.pay-denom-table thead th {
    background: #f8fafc;
    border-bottom: 1px solid var(--slate-200);
    padding: 6px 8px;
    font-size: 11px;
    font-weight: 700;
    color: var(--navy-900);
    text-align: center;
    white-space: nowrap;
}
.pay-denom-table thead th:first-child {
    text-align: left;
    padding-left: 11px;
}
.pay-denom-table tbody td {
    padding: 3px 6px;
    border-bottom: 1px solid #f1f5f9;
    vertical-align: middle;
}
.pay-denom-table tbody tr:last-child td {
    border-bottom: none;
}
.pay-denom-table tfoot td {
    background: #f8fafc;
    border-top: 1px solid var(--slate-200);
    padding: 6px 8px;
    font-weight: 800;
    font-size: 12px;
    color: var(--navy-900);
}
.pay-denom-note {
    font-weight: 700;
    color: var(--navy-900);
    padding-left: 5px;
    white-space: nowrap;
}
.pay-denom-input {
    width: 100%;
    height: 24px;
    padding: 1px 6px;
    border: 1px solid var(--slate-200);
    border-radius: 5px;
    font-size: 12px;
    font-weight: 700;
    color: var(--navy-900);
    text-align: right;
    background: #ffffff;
    -moz-appearance: textfield;
    appearance: textfield;
}
.pay-denom-input::-webkit-inner-spin-button,
.pay-denom-input::-webkit-outer-spin-button {
    -webkit-appearance: none;
    margin: 0;
}
.pay-denom-input:focus {
    outline: none;
    border-color: var(--blue-500);
    box-shadow: 0 0 0 2px rgba(37, 99, 235, 0.12);
}
.pay-denom-line-total {
    text-align: right;
    font-weight: 700;
    color: var(--slate-600);
    font-size: 11.5px;
    white-space: nowrap;
}
.pay-mini-btn {
    border: 1px solid var(--slate-200);
    background: #ffffff;
    color: var(--slate-600);
    border-radius: 4px;
    padding: 1px 6px;
    font-size: 10px;
    font-weight: 700;
    cursor: pointer;
    margin-left: 4px;
}
.pay-mini-btn:hover {
    border-color: var(--blue-500);
    color: var(--blue-700);
}
.pay-calc-summary {
    border: 1px solid var(--slate-200);
    border-radius: 9px;
    background: #f8fafc;
    padding: 8px 12px;
    margin-bottom: 10px;
    display: grid;
    grid-template-columns: repeat(2, 1fr);
    gap: 5px 16px;
}
.pay-calc-row {
    display: flex;
    align-items: center;
    justify-content: space-between;
    font-size: 12px;
    color: var(--slate-600);
    font-weight: 600;
}
.pay-calc-row strong {
    font-size: 12.5px;
    font-weight: 800;
    color: var(--navy-900);
}
.pay-calc-row.full-span {
    grid-column: 1 / -1;
    padding-top: 5px;
    border-top: 1px dashed #cbd5e1;
}
.pay-calc-badge {
    display: inline-flex;
    align-items: center;
    gap: 4px;
    padding: 2px 8px;
    border-radius: 999px;
    font-size: 11px;
    font-weight: 700;
}
.pay-calc-badge.ok {
    background: #dcfce7;
    color: #166534;
}
.pay-calc-badge.warn {
    background: #fef3c7;
    color: #92400e;
}
.pay-calc-badge.bad {
    background: #fee2e2;
    color: #991b1b;
}
.pay-footer-bar {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 12px;
    flex-wrap: wrap;
    margin-top: 10px;
}
.pay-crdr-group {
    display: inline-flex;
    align-items: center;
    gap: 8px;
    flex-wrap: wrap;
}
.pay-crdr-pill {
    display: inline-flex;
    align-items: center;
    gap: 7px;
    padding: 6px 12px;
    border-radius: 9px;
    border: 1.5px solid var(--slate-200);
    background: #f8fafc;
    font-size: 12.5px;
    font-weight: 700;
    color: var(--slate-600);
    transition: border-color 0.2s ease, background-color 0.2s ease, color 0.2s ease;
}
.pay-crdr-lbl {
    font-size: 11px;
    font-weight: 800;
    letter-spacing: 0.04em;
    text-transform: uppercase;
}
.pay-crdr-val {
    font-weight: 800;
    color: var(--navy-900);
}
.pay-crdr-pill.is-cr {
    background: #fef2f2;
    border-color: #fca5a5;
    color: #b91c1c;
}
.pay-crdr-pill.is-cr .pay-crdr-val {
    color: #991b1b;
}
.pay-crdr-pill.is-dr {
    background: #ecfdf5;
    border-color: #6ee7b7;
    color: #047857;
}
.pay-crdr-pill.is-dr .pay-crdr-val {
    color: #065f46;
}
.pay-phone-dialog {
    max-width: 460px;
    width: min(460px, calc(100vw - 28px));
    background: #ffffff;
    border-radius: 18px;
    overflow: hidden;
    box-shadow: 0 28px 60px -15px rgba(7, 30, 73, 0.5);
    opacity: 0;
    transform: translateY(14px) scale(0.96);
    transition: opacity 0.22s ease, transform 0.3s var(--ease-fluid);
}
.job-modal-overlay.open .pay-phone-dialog {
    opacity: 1;
    transform: translateY(0) scale(1);
}
.pay-phone-body {
    padding: 16px 20px 18px;
    display: flex;
    flex-direction: column;
    gap: 12px;
}
.pay-phone-summary {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 8px;
    flex-wrap: wrap;
    padding: 8px 11px;
    border-radius: 10px;
    background: #f8fbff;
    border: 1px solid #dbe6f5;
    font-size: 12px;
    font-weight: 700;
    color: var(--navy-900);
}
.pay-phone-input-row {
    display: flex;
    align-items: center;
    gap: 8px;
}
.pay-phone-find-btn {
    height: 36px;
    padding: 0 13px;
    border-radius: 9px;
    border: 1.5px solid #bfdbfe;
    background: #eff6ff;
    color: #165bc9;
    font-size: 12.5px;
    font-weight: 700;
    cursor: pointer;
    display: inline-flex;
    align-items: center;
    gap: 5px;
    white-space: nowrap;
}
.pay-phone-find-btn:hover {
    background: #dbeafe;
    border-color: var(--blue-600);
}
.pay-phone-label-row {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 8px;
    min-height: 22px;
    margin-bottom: 5px;
}
.pay-phone-status-chip {
    display: inline-flex;
    align-items: center;
    gap: 5px;
    padding: 2px 9px;
    border-radius: 999px;
    font-size: 11px;
    font-weight: 700;
    line-height: 1.4;
    opacity: 0;
    transform: translateY(2px);
    transition: opacity 0.2s ease, transform 0.2s ease, background-color 0.2s ease, color 0.2s ease, border-color 0.2s ease;
    pointer-events: none;
}
.pay-phone-status-chip.is-visible {
    opacity: 1;
    transform: translateY(0);
}
.pay-phone-status-chip.is-checking {
    background: #f1f5f9;
    color: #475569;
    border: 1px solid #cbd5e1;
}
.pay-phone-status-chip.is-new {
    background: #f0f9ff;
    color: #0369a1;
    border: 1px solid #bae6fd;
}
.pay-phone-status-chip.is-settled {
    background: #ecfdf5;
    color: #047857;
    border: 1px solid #a7f3d0;
}
.pay-phone-status-chip.is-crdr {
    background: #eff6ff;
    color: #165bc9;
    border: 1px solid #bfdbfe;
}
.pay-phone-status-chip.is-error {
    background: #fef2f2;
    color: #b91c1c;
    border: 1px solid #fecaca;
}
.pay-phone-history-collapse {
    display: grid;
    grid-template-rows: 0fr;
    opacity: 0;
    margin-top: -6px;
    transition: grid-template-rows 0.32s var(--ease-fluid), opacity 0.24s ease, margin-top 0.32s var(--ease-fluid);
}
.pay-phone-history-collapse.is-open {
    grid-template-rows: 1fr;
    opacity: 1;
    margin-top: 0;
}
.pay-phone-history-inner {
    min-height: 0;
    overflow: hidden;
}
.pay-phone-history {
    padding: 11px 13px;
    border-radius: 12px;
    border: 1px solid #bfdbfe;
    background: linear-gradient(180deg, #f8fbff 0%, #eff6ff 100%);
    font-size: 12px;
    color: var(--navy-900);
    line-height: 1.45;
}
.pay-phone-history-head {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 8px;
    margin-bottom: 8px;
    flex-wrap: wrap;
}
.pay-phone-history-title {
    font-size: 12px;
    font-weight: 800;
    color: var(--navy-900);
}
.pay-phone-history-sub {
    font-size: 11px;
    font-weight: 600;
    color: var(--slate-600);
}
.pay-phone-history-foot {
    margin-top: 8px;
    padding-top: 7px;
    border-top: 1px dashed #cbdcf7;
    font-size: 11.5px;
    color: var(--slate-700);
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 8px;
    flex-wrap: wrap;
}
.pay-crdr-table-wrap {
    max-height: 155px;
    overflow-y: auto;
    border: 1px solid #d5e3f8;
    border-radius: 9px;
    background: #ffffff;
}
.pay-crdr-table {
    width: 100%;
    border-collapse: collapse;
    font-size: 11.5px;
}
.pay-crdr-table thead th {
    position: sticky;
    top: 0;
    z-index: 1;
    background: #f1f6fd;
    color: var(--navy-900);
    font-size: 10.5px;
    font-weight: 800;
    text-transform: uppercase;
    letter-spacing: 0.04em;
    padding: 6px 9px;
    border-bottom: 1px solid #d5e3f8;
    text-align: left;
}
.pay-crdr-table thead th.is-num,
.pay-crdr-table tbody td.is-num,
.pay-crdr-table tfoot td.is-num {
    text-align: right;
}
.pay-crdr-table tbody td {
    padding: 6px 9px;
    border-bottom: 1px solid #eef3fb;
    color: var(--slate-800);
    vertical-align: middle;
}
.pay-crdr-table tbody tr:last-child td {
    border-bottom: none;
}
.pay-crdr-table tfoot td {
    padding: 6px 9px;
    background: #f8fbff;
    border-top: 1px solid #d5e3f8;
    font-weight: 800;
    color: var(--navy-900);
}
.pay-crdr-cell-zero {
    color: var(--slate-400);
    font-weight: 600;
}
.pay-crdr-cell-cr {
    color: #b91c1c;
    font-weight: 800;
}
.pay-crdr-cell-dr {
    color: #047857;
    font-weight: 800;
}
.pay-phone-error {
    display: none;
    font-size: 12px;
    font-weight: 600;
    color: #b91c1c;
}
.pay-phone-error.show {
    display: block;
}
@media (max-width: 640px) {
    .pay-calc-summary {
        grid-template-columns: 1fr;
    }
}
</style>

<div id="jobPaymentModal" class="job-modal-overlay" style="z-index: 1250; overflow: hidden;">
    <section class="info-card job-modal-dialog pay-modal-dialog" role="dialog" aria-modal="true" aria-labelledby="jobPaymentModalTitle">
        <div class="approval-card-header">
            <h2 id="jobPaymentModalTitle"><i class="bi bi-wallet2"></i> Payment Details</h2>
            <button type="button" class="flash-close" style="color: #ffffff; font-size: 20px;" onclick="toggleJobPaymentModal(false)" aria-label="Close">&times;</button>
        </div>
        <div class="form-body pay-modal-body">
            <div class="pay-summary-strip">
                <div class="pay-summary-meta">
                    <span class="pay-summary-customer" id="payModalCustomerLabel">Walk-in Customer</span>
                    <span class="pay-summary-sub" id="payModalSubLabel">0 Jobs &bull; New Order</span>
                </div>
                <div class="pay-summary-total">
                    <span class="pay-summary-total-label">Total Payable</span>
                    <span class="pay-summary-total-val" id="payModalTotalVal">&#8377;0</span>
                </div>
            </div>

            <div class="pay-unified-grid">
                <div class="pay-upi-box" id="upiPaymentSection">
                    <div class="pay-upi-head">
                        <span><i class="bi bi-qr-code-scan" style="color: var(--blue-600);"></i> UPI Payment</span>
                    </div>

                    <div class="pay-upi-qr-card">
                        <div class="pay-upi-qr-frame" id="upiQrFrame">
                            <div class="pay-upi-qr-empty">
                                <i class="bi bi-qr-code"></i>
                                <span>Enter UPI ID &amp; amount</span>
                            </div>
                        </div>
                        <div class="pay-upi-qr-amt" id="upiQrAmountBadge">Scan &amp; Pay &#8377;0.00</div>
                    </div>

                    <div class="pay-upi-details">
                        <div class="form-group" style="margin-bottom: 0;">
                            <label class="form-label" for="upiVpaInput" style="font-size: 11px; margin-bottom: 2px;">Merchant UPI ID</label>
                            <input type="text" id="upiVpaInput" class="form-control" value="${shopUpiId ?: ''}" placeholder="e.g. shopname@okicici" oninput="renderUpiQrCode(); setPayValidationError('');" style="height: 30px; font-size: 12px;"/>
                        </div>

                        <div class="form-group" style="margin-bottom: 0;">
                            <label class="form-label" for="upiPaidAmountInput" style="font-size: 11px; margin-bottom: 2px;">UPI Amount (&#8377;)</label>
                            <div class="pay-upi-amt-row">
                                <input type="text" inputmode="decimal" id="upiPaidAmountInput" class="form-control pay-upi-amt-input" value="" placeholder="0.00" oninput="sanitizeUpiAmountInput(this); recalcUnifiedPayment();" style="height: 32px; font-size: 13px;"/>
                                <button type="button" class="pay-upi-action-btn is-full" onclick="fillFullUpiAmount()">Full</button>
                                <button type="button" class="pay-upi-action-btn is-clear" onclick="clearUpiAmount()">Clear</button>
                            </div>
                        </div>

                        <label class="pay-upi-confirm-chk is-disabled" id="upiConfirmLabel">
                            <input type="checkbox" id="upiPaymentConfirmedChk" disabled onchange="setPayValidationError('')"/>
                            <span>I confirm UPI payment is received</span>
                        </label>
                    </div>
                </div>

                <div class="pay-cash-panel" id="cashDenomSection">
                    <div class="pay-cash-lock-note" id="cashLockNote">
                        <i class="bi bi-check-circle-fill"></i> Paid in full via UPI &mdash; Cash notes not required
                    </div>
                    <div class="pay-denom-table-wrap">
                        <table class="pay-denom-table">
                            <thead>
                                <tr>
                                    <th style="width: 60px;">Notes</th>
                                    <th style="width: 98px;">
                                        Received
                                        <button type="button" class="pay-mini-btn" onclick="clearCashDenoms('in')">Clear</button>
                                    </th>
                                    <th style="width: 96px; text-align: right;">Rec. Amount</th>
                                    <th style="width: 98px;">
                                        Returned
                                        <button type="button" class="pay-mini-btn" onclick="clearCashDenoms('out')">Clear</button>
                                    </th>
                                    <th style="width: 96px; text-align: right; padding-right: 11px;">Ret. Amount</th>
                                </tr>
                            </thead>
                            <tbody id="cashDenomTableBody"></tbody>
                            <tfoot>
                                <tr>
                                    <td style="padding-left: 11px;">Total</td>
                                    <td style="text-align: center; color: #16a34a; font-size: 11px;">Cash In</td>
                                    <td style="text-align: right; color: #166534;" id="cashInTotalText">&#8377;0</td>
                                    <td style="text-align: center; color: #dc2626; font-size: 11px;">Balance Out</td>
                                    <td style="text-align: right; color: #b91c1c; padding-right: 11px;" id="cashOutTotalText">&#8377;0</td>
                                </tr>
                            </tfoot>
                        </table>
                    </div>
                </div>
            </div>

            <div class="pay-calc-summary" style="grid-template-columns: repeat(3, 1fr);">
                <div class="pay-calc-row">
                    <span>Total Payable</span>
                    <strong id="payCalcPayable">&#8377;0.00</strong>
                </div>
                <div class="pay-calc-row">
                    <span>UPI Paid</span>
                    <strong id="payCalcUpiPaid">&#8377;0.00</strong>
                </div>
                <div class="pay-calc-row">
                    <span>Cash Balance Due</span>
                    <strong id="payCalcCashDue">&#8377;0</strong>
                </div>
                <div class="pay-calc-row">
                    <span>Cash Received</span>
                    <strong id="payCalcReceived">&#8377;0</strong>
                </div>
                <div class="pay-calc-row">
                    <span>Balance Given</span>
                    <strong id="payCalcReturned">&#8377;0</strong>
                </div>
                <div class="pay-calc-row">
                    <span id="payCalcBalanceLabel">Balance to Return</span>
                    <strong id="payCalcBalanceVal">&#8377;0</strong>
                </div>
            </div>

            <div class="pay-footer-bar">
                <div class="pay-crdr-group" aria-label="CR and DR summary">
                    <span class="pay-crdr-pill" id="payCrPill">
                        <span class="pay-crdr-lbl">CR</span>
                        <span class="pay-crdr-val mono" id="payCrVal">&#8377;0.00</span>
                    </span>
                    <span class="pay-crdr-pill" id="payDrPill">
                        <span class="pay-crdr-lbl">DR</span>
                        <span class="pay-crdr-val mono" id="payDrVal">&#8377;0.00</span>
                    </span>
                </div>
                <div class="form-footer-actions" style="margin-top: 0;">
                    <button type="button" class="btn-cancel" onclick="toggleJobPaymentModal(false)">Cancel</button>
                    <button type="button" id="confirmDummyPaymentBtn" class="btn-save-job" onclick="confirmDummyPaymentAndSave()">
                        <i class="bi bi-check2-circle"></i> Confirm &amp; Save Order
                    </button>
                </div>
            </div>
        </div>
    </section>
</div>

<!-- Create Job Order Popup Modal (Job Order Details Item Selector / Edit) -->
<div class="job-modal-overlay" id="createJobOrderPanel" role="dialog" aria-modal="true" aria-labelledby="jobModalTitle">
    <section class="info-card job-modal-dialog">
        <div class="approval-card-header">
            <h2 id="jobModalTitle"><i class="bi bi-file-earmark-plus-fill"></i> Job Order Details</h2>
            <button type="button" class="flash-close" style="color: #ffffff; font-size: 20px;" onclick="toggleJobOrderForm(false)" aria-label="Close">&times;</button>
        </div>
        <form action="${createLink(controller: 'jobOrder', action: 'save')}" method="POST" class="form-body" id="createJobOrderForm">
            <g:if test="${!businessTypes}">
                <div class="empty-state" style="padding: 28px 16px;">
                    <div style="font-size: 28px; color: var(--slate-400); margin-bottom: 8px;"><i class="bi bi-sliders"></i></div>
                    <div style="font-weight: 700; color: var(--navy-900); font-size: 15px; margin-bottom: 4px;">No business type added</div>
                    <div style="font-size: 13px; color: var(--slate-500); margin-bottom: 16px;">Please configure at least one business type in Configuration before creating a job order.</div>
                    <a href="${createLink(controller: 'configuration', action: 'index')}" class="btn-save-job" style="display: inline-flex;">
                        <i class="bi bi-sliders"></i> Go to Configuration
                    </a>
                </div>
                <div class="form-footer-actions">
                    <button type="button" class="btn-cancel" onclick="toggleJobOrderForm(false)">Close</button>
                </div>
            </g:if>
            <g:else>
            <input type="hidden" name="orderMode" value="summary"/>
            <input type="hidden" id="jobOrderIdInput" name="id" value=""/>
            <input type="hidden" id="businessTypeInput" name="businessType" value="${defaultBusinessType ?: ''}"/>
            <input type="hidden" id="jobNameIdInput" name="jobNameId" value=""/>
            <input type="hidden" id="serviceNameInput" name="serviceName" value=""/>
            <div class="biz-type-section">
                <div class="biz-type-top">
                    <span class="form-label">Business Type <span class="req">*</span></span>
                    <div class="biz-search-wrap">
                        <i class="bi bi-search"></i>
                        <input type="text" id="bizTypeSearchInput" class="biz-search-input" placeholder="Search business type (e.g. book, photo, print)..."/>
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

            <div class="biz-type-section" id="jobNameSection">
                <div class="biz-type-top">
                    <span class="form-label">Job Name <span class="req">*</span></span>
                    <div class="biz-search-wrap">
                        <i class="bi bi-search"></i>
                        <input type="text" id="jobNameSearchInput" class="biz-search-input" placeholder="Search job name..."/>
                        <button type="button" id="jobNameSearchClear" class="biz-search-clear" aria-label="Clear job search">&times;</button>
                    </div>
                </div>
                <div class="biz-carousel-wrap">
                    <button type="button" id="jobPrevBtn" class="biz-nav-btn" aria-label="Previous job names" title="Scroll left">
                        <i class="bi bi-chevron-left"></i>
                    </button>
                    <div class="biz-type-carousel" id="jobNameSelector">
                        <div class="biz-type-empty" id="jobNameEmptyMsg">No job name added</div>
                    </div>
                    <button type="button" id="jobNextBtn" class="biz-nav-btn" aria-label="Next job names" title="Scroll right">
                        <i class="bi bi-chevron-right"></i>
                    </button>
                </div>
            </div>

            <div id="noJobNamesNotice" class="empty-state" style="display: none; padding: 18px 14px; border: 1px dashed var(--slate-200); border-radius: 12px; background: #f8fbff; margin-bottom: 12px;">
                <div style="font-weight: 700; color: var(--navy-900); font-size: 14px; margin-bottom: 4px;">No job name added for this business type</div>
                <div style="font-size: 12.5px; color: var(--slate-500); margin-bottom: 10px;">Add at least one Job Name in Configuration to enter job order details.</div>
                <a id="configureJobNamesLink" href="${createLink(controller: 'configuration', action: 'index')}" class="btn-save-job" style="display: inline-flex; font-size: 12.5px; padding: 7px 14px;">
                    <i class="bi bi-sliders"></i> Configure Job Names
                </a>
            </div>

            <div id="orderDetailsWrap">
                <div class="biz-type-section" style="margin-top: 2px;">
                    <div class="biz-type-top">
                        <span class="form-label">Party Name</span>
                        <div class="jo-inline-ro">
                            <span>Source Type</span>
                            <span class="jo-ro-chip" id="joSourceTypeDisplay">-</span>
                        </div>
                    </div>
                    <div class="biz-carousel-wrap">
                        <button type="button" id="partyPrevBtn" class="biz-nav-btn" aria-label="Previous party" title="Scroll left">
                            <i class="bi bi-chevron-left"></i>
                        </button>
                        <div class="biz-type-carousel jo-party-carousel" id="partyNameSelector">
                            <g:each in="${partyDetails}" var="pt">
                                <button type="button" class="biz-type-card" tabindex="-1"
                                        data-party-name="${pt.partyName}" data-party-type="${pt.mayyamType ?: 'OUTSOURCE'}">
                                    <span class="biz-type-icon"><i class="bi ${pt.mayyamType == 'INSOURCE' ? 'bi-shop' : 'bi-building'}"></i></span>
                                    <span class="biz-type-meta">
                                        <strong>${pt.partyName}</strong>
                                        <span>${pt.mayyamType == 'INSOURCE' ? 'Insource' : 'Outsource'}</span>
                                    </span>
                                </button>
                            </g:each>
                            <div class="biz-type-empty" id="partyNameEmptyMsg">No party assigned</div>
                        </div>
                        <button type="button" id="partyNextBtn" class="biz-nav-btn" aria-label="Next party" title="Scroll right">
                            <i class="bi bi-chevron-right"></i>
                        </button>
                    </div>
                </div>

                <div class="jo-3col-row">
                    <div class="form-group">
                        <label class="form-label" for="joPartyChargesVal">Party charges</label>
                        <input type="text" id="joPartyChargesVal" class="form-control jo-ro-input" value="&#8377;0.00" tabindex="-1" readonly/>
                    </div>
                    <div class="form-group">
                        <label class="form-label" for="joServiceChargeVal">Service charge</label>
                        <input type="text" id="joServiceChargeVal" class="form-control jo-ro-input" value="&#8377;0.00" tabindex="-1" readonly/>
                    </div>
                    <div class="form-group">
                        <label class="form-label" for="joUnitAmountVal">Amount</label>
                        <input type="text" id="joUnitAmountVal" class="form-control jo-ro-input" value="&#8377;0.00" tabindex="-1" readonly/>
                    </div>
                </div>

                <div class="jo-3col-row">
                    <div class="form-group">
                        <label class="form-label" for="joQtyInput">Qty</label>
                        <input type="number" id="joQtyInput" name="quantity" class="form-control jo-edit-input" min="1" step="1" value="1" required/>
                    </div>
                    <div class="form-group">
                        <label class="form-label" for="joServiceChargesVal">Total charges</label>
                        <input type="text" id="joServiceChargesVal" class="form-control jo-ro-input" value="&#8377;0.00" tabindex="-1" readonly/>
                    </div>
                    <div class="form-group">
                        <label class="form-label" for="joDiscountInput">Discount (%)</label>
                        <input type="number" id="joDiscountInput" name="discount" class="form-control jo-edit-input" min="0" max="100" step="0.01" value="0.00"/>
                    </div>
                </div>

                <div class="jo-bottom-split">
                    <div class="jo-left-totals">
                        <div class="form-group">
                            <label class="form-label" for="joTaxableAmtVal">Taxable Amt</label>
                            <input type="text" id="joTaxableAmtVal" class="form-control jo-ro-input" value="&#8377;0.00" tabindex="-1" readonly/>
                        </div>
                        <div class="jo-grand-box">
                            <span class="jo-grand-label">Grand Total</span>
                            <span class="jo-grand-val" id="joGrandTotalVal">&#8377;0.00</span>
                        </div>
                    </div>

                    <div class="jo-tax-card">
                        <div class="jo-tax-title">Tax Details</div>
                        <div class="jo-tax-row">
                            <span id="joCgstLabel">CGST</span>
                            <span class="jo-tax-amt" id="joCgstVal">&#8377;0.00</span>
                        </div>
                        <div class="jo-tax-row">
                            <span id="joSgstLabel">SGST</span>
                            <span class="jo-tax-amt" id="joSgstVal">&#8377;0.00</span>
                        </div>
                        <div class="jo-tax-row">
                            <span id="joIgstLabel">IGST</span>
                            <span class="jo-tax-amt" id="joIgstVal">&#8377;0.00</span>
                        </div>
                        <div class="jo-tax-row">
                            <span id="joCessLabel">Cess</span>
                            <span class="jo-tax-amt" id="joCessVal">&#8377;0.00</span>
                        </div>
                        <div id="joExtraTaxesWrap"></div>
                        <div class="jo-tax-total-row">
                            <span>Total Tax</span>
                            <span class="jo-tax-amt" id="joTotalTaxVal">&#8377;0.00</span>
                        </div>
                    </div>
                </div>
            </div>
            <div class="form-footer-actions">
                <button type="button" class="btn-cancel" onclick="toggleJobOrderForm(false)">Cancel</button>
                <button type="submit" id="submitJobOrderBtn" class="btn-save-job">
                    <i class="bi bi-check-lg"></i> Add
                </button>
            </div>
            </g:else>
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

<div class="error-toast hide" id="payToastAlert" role="alert" style="display: none; z-index: 2000;">
    <i class="bi bi-exclamation-triangle-fill"></i>
    <span id="payToastAlertText"></span>
    <button type="button" class="toast-close" onclick="setPayValidationError('')" aria-label="Dismiss">&times;</button>
</div>

<div class="job-modal-overlay" id="ajdDuplicateDialog" role="dialog" aria-modal="true" aria-labelledby="ajdDupDialogTitle" style="z-index: 1500;">
    <section class="info-card ajd-dup-dialog">
        <div class="approval-card-header">
            <h2 id="ajdDupDialogTitle"><i class="bi bi-exclamation-circle-fill"></i> Job Already Added</h2>
            <button type="button" class="flash-close" style="color: #ffffff; font-size: 20px;" onclick="closeAjdDuplicateDialog()" aria-label="Close">&times;</button>
        </div>
        <div class="ajd-dup-body">
            <div class="ajd-dup-content">
                <span class="ajd-dup-icon"><i class="bi bi-info-circle-fill"></i></span>
                <p class="ajd-dup-msg" id="ajdDupDialogMsg"></p>
            </div>
            <div class="ajd-dup-actions">
                <button type="button" id="ajdDupNoBtn" class="btn-cancel" onclick="closeAjdDuplicateDialog()">No</button>
                <button type="button" id="ajdDupYesBtn" class="btn-save-job" onclick="confirmAjdDuplicateEdit()">
                    <i class="bi bi-check-lg"></i> Yes
                </button>
            </div>
        </div>
    </section>
</div>

<div class="job-modal-overlay" id="payCustomerPhoneDialog" role="dialog" aria-modal="true" aria-labelledby="payPhoneDialogTitle" style="z-index: 1600;">
    <section class="info-card pay-phone-dialog">
        <div class="approval-card-header">
            <h2 id="payPhoneDialogTitle"><i class="bi bi-wallet2"></i> Save as Credit Remaining?</h2>
            <button type="button" class="flash-close" style="color: #ffffff; font-size: 20px;" onclick="closePayPhoneDialog()" aria-label="Close">&times;</button>
        </div>
        <div class="pay-phone-body">
            <div class="pay-phone-summary" style="flex-direction: column; align-items: stretch; gap: 8px;">
                <div style="display:flex; align-items:center; justify-content:space-between; gap:10px; flex-wrap:wrap;">
                    <span id="payPhoneDialogSummaryText" style="font-size: 13.5px; font-weight: 800; color: var(--navy-900);">Do you want to save this order as Credit Remaining?</span>
                    <div class="pay-crdr-group">
                        <span class="pay-crdr-pill" id="payDlgCrPill" style="padding: 3px 9px; font-size: 11.5px;">
                            <span class="pay-crdr-lbl">CR</span>
                            <span class="pay-crdr-val mono" id="payDlgCrVal">&#8377;0.00</span>
                        </span>
                        <span class="pay-crdr-pill" id="payDlgDrPill" style="padding: 3px 9px; font-size: 11.5px;">
                            <span class="pay-crdr-lbl">DR</span>
                            <span class="pay-crdr-val mono" id="payDlgDrVal">&#8377;0.00</span>
                        </span>
                    </div>
                </div>
            </div>

            <div class="form-group">
                <div class="pay-phone-label-row">
                    <label class="form-label" for="payPhoneInput" style="margin-bottom: 0;">Phone Number</label>
                    <span class="pay-phone-status-chip" id="payPhoneStatusChip" aria-live="polite"></span>
                </div>
                <div class="pay-phone-input-row">
                    <input type="tel" id="payPhoneInput" class="form-control mono" placeholder="Enter 10-digit mobile number" maxlength="15" oninput="onPayDialogPhoneInput(this)"/>
                    <button type="button" id="payPhoneFindBtn" class="pay-phone-find-btn" onclick="lookupCustomerCrDrByPhone()">
                        <i class="bi bi-search"></i> Find
                    </button>
                </div>
                <span class="pay-phone-error" id="payPhoneDialogError"></span>
            </div>

            <div class="pay-phone-history-collapse" id="payPhoneLookupCollapse">
                <div class="pay-phone-history-inner">
                    <div class="pay-phone-history" id="payPhoneLookupResult"></div>
                </div>
            </div>

            <div class="form-footer-actions" style="margin-top: 2px;">
                <button type="button" class="btn-cancel" onclick="closePayPhoneDialog()">No</button>
                <button type="button" id="payPhoneConfirmSaveBtn" class="btn-save-job" onclick="confirmPayPhoneDialogAndSave()">
                    <i class="bi bi-check2-circle"></i> Yes
                </button>
            </div>
        </div>
    </section>
</div>

<div class="ajd-tax-tooltip" id="ajdTaxTooltip" role="tooltip"></div>

<script type="application/json" id="txnEditDataJson">${raw((transactionEditMapJson ?: '{}').replace('</', '<\\/'))}</script>

<script src="${assetPath(src: 'qrcode.min.js')}"></script>

<script>
    function goBackPage() {
        if (window.history.length > 1) {
            window.history.back();
        } else {
            window.location.href = "${createLink(controller: 'home', action: 'dashboard')}";
        }
    }

    var modalCloseTimer = null;
    var ajdCloseTimer = null;
    var selectorMode = 'cart'; // 'cart' | 'direct-edit'
    var editingCartIndex = -1;
    var pendingJobCart = [];
    var lastCalculatedSummary = null;
    var TXN_EDIT_MAP = {};
    (function loadTxnEditMap() {
        var jsonEl = document.getElementById('txnEditDataJson');
        if (jsonEl && jsonEl.textContent) {
            try {
                TXN_EDIT_MAP = JSON.parse(jsonEl.textContent) || {};
            } catch (ignored) {
                TXN_EDIT_MAP = {};
            }
        }
    })();

    function showAjdTaxTooltip(triggerEl, taxBreakdown, totalTaxAmt) {
        var tip = document.getElementById('ajdTaxTooltip');
        if (!tip || !triggerEl) return;
        tip.innerHTML = '';

        var title = document.createElement('div');
        title.className = 'ajd-tax-tip-title';
        title.textContent = 'Applied Taxes';
        tip.appendChild(title);

        var rows = Array.isArray(taxBreakdown) ? taxBreakdown : [];
        if (rows.length === 0) {
            var emptyRow = document.createElement('div');
            emptyRow.className = 'ajd-tax-tip-row';
            var lblSpan = document.createElement('span');
            lblSpan.textContent = Number(totalTaxAmt || 0) > 0 ? 'Tax' : 'No tax applied';
            emptyRow.appendChild(lblSpan);
            if (Number(totalTaxAmt || 0) > 0) {
                var amtSpan = document.createElement('span');
                amtSpan.className = 'mono';
                amtSpan.textContent = fmtRupee(totalTaxAmt);
                emptyRow.appendChild(amtSpan);
            }
            tip.appendChild(emptyRow);
        } else {
            for (var t = 0; t < rows.length; t++) {
                var rDiv = document.createElement('div');
                rDiv.className = 'ajd-tax-tip-row';
                var lEl = document.createElement('span');
                lEl.textContent = rows[t].label || 'Tax';
                var aEl = document.createElement('span');
                aEl.className = 'mono';
                aEl.textContent = fmtRupee(rows[t].amount || 0);
                rDiv.appendChild(lEl);
                rDiv.appendChild(aEl);
                tip.appendChild(rDiv);
            }
        }

        tip.classList.add('open');
        var rect = triggerEl.getBoundingClientRect();
        var tipRect = tip.getBoundingClientRect();
        var left = rect.left + (rect.width / 2) - (tipRect.width / 2);
        if (left < 10) left = 10;
        if (left + tipRect.width > window.innerWidth - 10) {
            left = window.innerWidth - tipRect.width - 10;
        }
        var top = rect.top - tipRect.height - 8;
        if (top < 10) {
            top = rect.bottom + 8;
        }
        tip.style.left = Math.round(left) + 'px';
        tip.style.top = Math.round(top) + 'px';
    }

    function hideAjdTaxTooltip() {
        var tip = document.getElementById('ajdTaxTooltip');
        if (tip) tip.classList.remove('open');
    }

    function createAjdKv(label, val, isMono) {
        var row = document.createElement('div');
        row.className = 'ajd-kv';
        var kEl = document.createElement('span');
        kEl.className = 'ajd-k';
        kEl.textContent = label;
        var vEl = document.createElement('span');
        vEl.className = 'ajd-v' + (isMono ? ' mono' : '');
        vEl.textContent = val;
        row.appendChild(kEl);
        row.appendChild(vEl);
        return row;
    }

    var currentEditOrderStatus = 'PENDING';
    var isEditingCompletedOrder = false;
    var UPDATE_TXN_STATUS_URL = '${createLink(controller: "jobOrder", action: "updateTransactionStatus")}';

    function formatOrderStatusLabel(st) {
        var norm = String(st || 'PENDING').toUpperCase();
        if (norm === 'PAYMENT_IN_PROGRESS') return 'PAYMENT IN PROCESS';
        return norm.replace(/_/g, ' ');
    }

    function updateAjdDraftStatusPill(totalJobs) {
        var pill = document.getElementById('ajdDraftStatusPill');
        if (!pill) return;
        if (!totalJobs || totalJobs <= 0) {
            pill.style.display = 'none';
            return;
        }
        var norm = String(currentEditOrderStatus || 'PENDING').toUpperCase();
        pill.className = 'status-pill ' + norm.toLowerCase();
        pill.textContent = formatOrderStatusLabel(norm);
        pill.style.display = 'inline-flex';
    }

    function renderAjdCart() {
        var listEl = document.getElementById('ajdCartList');
        var emptyBox = document.getElementById('ajdEmptyPickerBox');
        var countBadge = document.getElementById('ajdItemCountBadge');
        var sumCount = document.getElementById('ajdSummaryCount');
        var grandEl = document.getElementById('ajdGrandTotalVal');
        var saveBtn = document.getElementById('saveBatchJobOrderBtn');
        var itemsInp = document.getElementById('ajdItemsJsonInput');

        var totalJobs = pendingJobCart.length;
        var totalGrand = 0;
        var payloadArr = [];

        if (listEl) {
            listEl.innerHTML = '';
            if (!listEl.dataset.tipBound) {
                listEl.addEventListener('scroll', hideAjdTaxTooltip);
                listEl.dataset.tipBound = 'true';
            }
        }

        for (var i = 0; i < totalJobs; i++) {
            (function(item, idx) {
                totalGrand += Number(item.grandTotal || 0);
                payloadArr.push({
                    id: item.id || null,
                    businessType: item.businessType,
                    jobNameId: item.jobNameId,
                    serviceName: item.serviceName,
                    quantity: item.quantity,
                    discount: item.discountPct
                });

                if (!listEl) return;
                var card = document.createElement('div');
                card.className = 'ajd-item-card';
                card.setAttribute('data-cart-idx', String(idx));

                var summaryHead = document.createElement('div');
                summaryHead.className = 'ajd-item-summary';

                var sumLeft = document.createElement('div');
                sumLeft.className = 'ajd-item-sum-left';
                var idxPill = document.createElement('span');
                idxPill.className = 'ajd-item-idx';
                idxPill.textContent = String(idx + 1);
                var titleSpan = document.createElement('span');
                titleSpan.className = 'ajd-item-title';
                titleSpan.textContent = item.serviceName || '';
                var bizTag = document.createElement('span');
                bizTag.className = 'biz-badge ' + String(item.businessType || '').toLowerCase();
                bizTag.style.marginBottom = '0';
                bizTag.textContent = item.businessLabel || item.businessType || '';
                var srcLabelText = item.sourceDisplay || 'Insource';
                var srcTag = document.createElement('span');
                srcTag.className = 'ajd-source-tag ' + (srcLabelText.toLowerCase() === 'outsource' ? 'is-outsource' : 'is-insource');
                srcTag.textContent = srcLabelText;
                var partyTag = document.createElement('span');
                partyTag.className = 'ajd-party-tag';
                partyTag.textContent = item.partyDisplay || '-';
                partyTag.title = item.partyDisplay || '-';
                sumLeft.appendChild(idxPill);
                sumLeft.appendChild(titleSpan);
                sumLeft.appendChild(bizTag);
                sumLeft.appendChild(srcTag);
                sumLeft.appendChild(partyTag);

                var sumRight = document.createElement('div');
                sumRight.className = 'ajd-item-sum-right';
                var qtySpan = document.createElement('span');
                qtySpan.className = 'ajd-item-qty';
                qtySpan.textContent = 'Qty ' + item.quantity + ' \u00D7 ' + fmtRupee(item.unitAmount || 0);
                var totSpan = document.createElement('span');
                totSpan.className = 'ajd-item-total';
                totSpan.textContent = fmtRupee(item.grandTotal || 0);
                sumRight.appendChild(qtySpan);
                sumRight.appendChild(totSpan);

                summaryHead.appendChild(sumLeft);
                summaryHead.appendChild(sumRight);

                var body = document.createElement('div');
                body.className = 'ajd-item-body';

                var col1 = document.createElement('div');
                col1.className = 'ajd-col';
                col1.appendChild(createAjdKv('Party Charge', fmtRupee(item.partyCharge || 0), true));
                col1.appendChild(createAjdKv('Total Charges', fmtRupee(item.serviceCharge || 0), true));

                var col2 = document.createElement('div');
                col2.className = 'ajd-col ajd-col-mid';
                col2.appendChild(createAjdKv('Amount', fmtRupee(item.unitAmount || 0), true));
                col2.appendChild(createAjdKv('Discount', Number(item.discountPct || 0).toFixed(2) + '% (' + fmtRupee(item.discountAmt || 0) + ')', true));

                var col3 = document.createElement('div');
                col3.className = 'ajd-col ajd-col-last';
                col3.appendChild(createAjdKv('Total charges', fmtRupee(item.taxableAmt || 0), true));

                var taxRow = document.createElement('div');
                taxRow.className = 'ajd-kv';
                var taxLblWrap = document.createElement('span');
                taxLblWrap.className = 'ajd-k ajd-tax-label-wrap';
                taxLblWrap.appendChild(document.createTextNode('Tax Amount'));
                var infoBtn = document.createElement('button');
                infoBtn.type = 'button';
                infoBtn.className = 'ajd-tax-info-btn';
                infoBtn.setAttribute('aria-label', 'View applied taxes');
                infoBtn.innerHTML = '<i class="bi bi-info"></i>';
                infoBtn.addEventListener('mouseenter', function() {
                    showAjdTaxTooltip(infoBtn, item.taxBreakdown, item.totalTax);
                });
                infoBtn.addEventListener('focus', function() {
                    showAjdTaxTooltip(infoBtn, item.taxBreakdown, item.totalTax);
                });
                infoBtn.addEventListener('mouseleave', hideAjdTaxTooltip);
                infoBtn.addEventListener('blur', hideAjdTaxTooltip);
                taxLblWrap.appendChild(infoBtn);
                var taxValEl = document.createElement('span');
                taxValEl.className = 'ajd-v mono';
                taxValEl.textContent = fmtRupee(item.totalTax || 0);
                taxRow.appendChild(taxLblWrap);
                taxRow.appendChild(taxValEl);
                col3.appendChild(taxRow);

                var col4 = document.createElement('div');
                col4.className = 'ajd-col-actions';
                if (!isEditingCompletedOrder) {
                    var editBtn = document.createElement('button');
                    editBtn.type = 'button';
                    editBtn.className = 'btn-mini edit is-icon-only';
                    editBtn.title = 'Edit';
                    editBtn.setAttribute('aria-label', 'Edit');
                    editBtn.innerHTML = '<i class="bi bi-pencil-square"></i>';
                    editBtn.addEventListener('click', function() {
                        openJobSelectorFromCart(idx);
                    });
                    var delBtn = document.createElement('button');
                    delBtn.type = 'button';
                    delBtn.className = 'btn-mini del is-icon-only';
                    delBtn.title = 'Remove';
                    delBtn.setAttribute('aria-label', 'Remove');
                    delBtn.innerHTML = '<i class="bi bi-trash3"></i>';
                    delBtn.addEventListener('click', function() {
                        removeCartJob(idx);
                    });
                    col4.appendChild(editBtn);
                    col4.appendChild(delBtn);
                } else {
                    col4.style.display = 'none';
                }

                body.appendChild(col1);
                body.appendChild(col2);
                body.appendChild(col3);
                body.appendChild(col4);

                card.appendChild(summaryHead);
                card.appendChild(body);
                listEl.appendChild(card);
            })(pendingJobCart[i], i);
        }

        if (emptyBox) emptyBox.style.display = totalJobs > 0 ? 'none' : 'flex';
        if (listEl) listEl.style.display = totalJobs > 0 ? 'flex' : 'none';
        if (countBadge) countBadge.textContent = String(totalJobs);
        if (sumCount) sumCount.textContent = String(totalJobs);
        if (grandEl) grandEl.textContent = fmtRupee(totalGrand);
        var savePendingBtn = document.getElementById('savePendingJobOrderBtn');
        var addJobTopBtn = document.getElementById('ajdAddJobBtn');
        var cancelBtn = document.getElementById('ajdCancelBtn');
        var custNameInp = document.getElementById('ajdCustomerName');
        var custMobInp = document.getElementById('ajdCustomerMobile');
        updateAjdDraftStatusPill(totalJobs);
        if (custNameInp) {
            custNameInp.readOnly = isEditingCompletedOrder;
            custNameInp.style.background = isEditingCompletedOrder ? '#f8fafc' : '';
        }
        if (custMobInp) {
            custMobInp.readOnly = isEditingCompletedOrder;
            custMobInp.style.background = isEditingCompletedOrder ? '#f8fafc' : '';
        }
        if (addJobTopBtn) {
            addJobTopBtn.style.display = isEditingCompletedOrder ? 'none' : '';
        }
        if (savePendingBtn) {
            savePendingBtn.disabled = (totalJobs === 0 || isEditingCompletedOrder);
            savePendingBtn.style.display = isEditingCompletedOrder ? 'none' : '';
        }
        if (saveBtn) {
            saveBtn.disabled = (totalJobs === 0 || isEditingCompletedOrder);
            saveBtn.style.display = isEditingCompletedOrder ? 'none' : '';
            saveBtn.title = isEditingCompletedOrder ? 'Cannot make payment for a completed job order' : '';
        }
        if (cancelBtn) {
            cancelBtn.textContent = isEditingCompletedOrder ? 'Close' : 'Cancel';
        }
        if (itemsInp) itemsInp.value = JSON.stringify(payloadArr);
    }

    function removeCartJob(idx) {
        if (isEditingCompletedOrder) return;
        if (idx >= 0 && idx < pendingJobCart.length) {
            pendingJobCart.splice(idx, 1);
            renderAjdCart();
        }
    }

    function updateAjdCrDrSummaryBadges(crAmt, drAmt) {
        var wrap = document.getElementById('ajdCrDrSummaryBadges');
        var crPill = document.getElementById('ajdSummaryCrPill');
        var crVal = document.getElementById('ajdSummaryCrVal');
        var drPill = document.getElementById('ajdSummaryDrPill');
        var drVal = document.getElementById('ajdSummaryDrVal');
        var cr = Math.max(0, Number(crAmt || 0));
        var dr = Math.max(0, Number(drAmt || 0));
        if (crVal) crVal.textContent = cr.toFixed(2);
        if (drVal) drVal.textContent = dr.toFixed(2);
        if (crPill) crPill.style.display = cr > 0 ? 'inline-flex' : 'none';
        if (drPill) drPill.style.display = dr > 0 ? 'inline-flex' : 'none';
        if (wrap) wrap.style.display = (cr > 0 || dr > 0) ? 'inline-flex' : 'none';
    }

    function openAddJobDetailsModal(reset) {
        if (reset) {
            pendingJobCart = [];
            currentEditOrderStatus = 'PENDING';
            isEditingCompletedOrder = false;
            var txnInp = document.getElementById('ajdTransactionNumberInput');
            var orderStInp = document.getElementById('ajdOrderStatusInput');
            var titleEl = document.getElementById('addJobDetailsTitle');
            var custInp = document.getElementById('ajdCustomerName');
            var mobInp = document.getElementById('ajdCustomerMobile');
            var crInp = document.getElementById('ajdCrAmountInput');
            var drInp = document.getElementById('ajdDrAmountInput');
            if (txnInp) txnInp.value = '';
            if (orderStInp) orderStInp.value = 'PENDING';
            if (titleEl) titleEl.innerHTML = '<i class="bi bi-layers-fill"></i> Add Job Details';
            if (custInp) custInp.value = '';
            if (mobInp) mobInp.value = '';
            if (crInp) crInp.value = '0.00';
            if (drInp) drInp.value = '0.00';
            updateAjdCrDrSummaryBadges(0, 0);
        }
        renderAjdCart();
        toggleAddJobDetailsModal(true);
    }

    function openEditTransactionModal(btnEl) {
        if (!btnEl) return;
        var txnNo = (btnEl.dataset.txnNo || '').trim();
        var txnData = TXN_EDIT_MAP[txnNo];
        if (!txnData || !Array.isArray(txnData.items) || txnData.items.length === 0) {
            openEditJobOrderModal(btnEl);
            return;
        }
        var txnInp = document.getElementById('ajdTransactionNumberInput');
        var orderStInp = document.getElementById('ajdOrderStatusInput');
        var titleEl = document.getElementById('addJobDetailsTitle');
        var custInp = document.getElementById('ajdCustomerName');
        var mobInp = document.getElementById('ajdCustomerMobile');
        var crInp = document.getElementById('ajdCrAmountInput');
        var drInp = document.getElementById('ajdDrAmountInput');
        if (txnInp) txnInp.value = txnNo;
        currentEditOrderStatus = String(txnData.overallStatus || btnEl.dataset.status || 'PENDING').toUpperCase();
        isEditingCompletedOrder = (currentEditOrderStatus === 'COMPLETED');
        if (orderStInp) orderStInp.value = currentEditOrderStatus;
        if (titleEl) {
            titleEl.textContent = '';
            var iconEl = document.createElement('i');
            iconEl.className = isEditingCompletedOrder ? 'bi bi-eye-fill' : 'bi bi-pencil-square';
            titleEl.appendChild(iconEl);
            titleEl.appendChild(document.createTextNode((isEditingCompletedOrder ? ' View Job Details (' : ' Edit Job Details (') + txnNo + ')'));
        }
        if (custInp) custInp.value = txnData.customerName || '';
        if (mobInp) mobInp.value = txnData.customerMobile || '';
        var editCr = Number(txnData.crAmount || 0);
        var editDr = Number(txnData.drAmount || 0);
        if (crInp) crInp.value = editCr.toFixed(2);
        if (drInp) drInp.value = editDr.toFixed(2);
        updateAjdCrDrSummaryBadges(editCr, editDr);

        pendingJobCart = [];
        for (var i = 0; i < txnData.items.length; i++) {
            pendingJobCart.push(Object.assign({}, txnData.items[i]));
        }
        renderAjdCart();
        toggleAddJobDetailsModal(true);
    }

    function toggleAddJobDetailsModal(open) {
        var panel = document.getElementById('addJobDetailsPanel');
        if (!panel) return;
        var willOpen = (typeof open === 'boolean') ? open : !panel.classList.contains('open');
        closeAllEosSelects();
        if (ajdCloseTimer) {
            clearTimeout(ajdCloseTimer);
            ajdCloseTimer = null;
        }
        if (willOpen) {
            panel.style.display = 'flex';
            panel.offsetHeight;
            panel.classList.add('open');
            document.documentElement.style.overflow = 'hidden';
            document.body.style.overflow = 'hidden';
        } else {
            hideAjdTaxTooltip();
            closeAjdDuplicateDialog();
            panel.classList.remove('open');
            var selectorPanel = document.getElementById('createJobOrderPanel');
            if (!selectorPanel || !selectorPanel.classList.contains('open')) {
                document.documentElement.style.overflow = '';
                document.body.style.overflow = '';
            }
            ajdCloseTimer = setTimeout(function() {
                if (!panel.classList.contains('open')) {
                    panel.style.display = '';
                }
            }, 280);
        }
    }

    function applySelectorModalValues(bizCode, svcName, qtyVal, discVal, jobNameId) {
        if (typeof selectBusinessType === 'function' && bizCode) {
            selectBusinessType(bizCode);
        }
        var cfg = (typeof BUSINESS_CONFIG !== 'undefined') ? BUSINESS_CONFIG[bizCode || currentBizKey] : null;
        if (cfg && Array.isArray(cfg.jobNames)) {
            var matchedJob = null;
            for (var i = 0; i < cfg.jobNames.length; i++) {
                if ((jobNameId && String(cfg.jobNames[i].id) === String(jobNameId)) ||
                    (svcName && (cfg.jobNames[i].name || '').trim() === svcName)) {
                    matchedJob = cfg.jobNames[i];
                    break;
                }
            }
            if (matchedJob && typeof selectJobName === 'function') {
                selectJobName(matchedJob.id);
            }
        }
        var qtyInp = document.getElementById('joQtyInput');
        var discInp = document.getElementById('joDiscountInput');
        if (qtyInp) qtyInp.value = String(Math.max(1, parseInt(qtyVal, 10) || 1));
        if (discInp) discInp.value = Number(discVal || 0).toFixed(2);
        if (typeof recalculateJobOrderSummary === 'function') {
            recalculateJobOrderSummary();
        }
    }

    function openJobSelectorFromCart(cartIdx) {
        if (isEditingCompletedOrder) return;
        selectorMode = 'cart';
        editingCartIndex = (typeof cartIdx === 'number' && cartIdx >= 0 && cartIdx < pendingJobCart.length) ? cartIdx : -1;
        var idInp = document.getElementById('jobOrderIdInput');
        if (idInp) idInp.value = '';
        var titleEl = document.getElementById('jobModalTitle');
        var submitBtn = document.getElementById('submitJobOrderBtn');

        if (editingCartIndex >= 0) {
            var item = pendingJobCart[editingCartIndex];
            if (titleEl) titleEl.innerHTML = '<i class="bi bi-pencil-square"></i> Update Job Details';
            if (submitBtn) {
                submitBtn.innerHTML = '<i class="bi bi-check-lg"></i> Update';
                submitBtn.dataset.origHtml = submitBtn.innerHTML;
            }
            applySelectorModalValues(item.businessType, item.serviceName, item.quantity, item.discountPct, item.jobNameId);
            toggleJobOrderForm(true, true);
        } else {
            if (titleEl) titleEl.innerHTML = '<i class="bi bi-file-earmark-plus-fill"></i> Job Order Details';
            if (submitBtn) {
                submitBtn.innerHTML = '<i class="bi bi-check-lg"></i> Add';
                submitBtn.dataset.origHtml = submitBtn.innerHTML;
            }
            toggleJobOrderForm(true, false);
        }
    }

    function resetCreateJobOrderModal() {
        var idInp = document.getElementById('jobOrderIdInput');
        if (idInp) idInp.value = '';
        var titleEl = document.getElementById('jobModalTitle');
        if (titleEl) titleEl.innerHTML = '<i class="bi bi-file-earmark-plus-fill"></i> Job Order Details';
        var submitBtn = document.getElementById('submitJobOrderBtn');
        if (submitBtn) {
            submitBtn.innerHTML = '<i class="bi bi-check-lg"></i> Add';
            submitBtn.dataset.origHtml = submitBtn.innerHTML;
        }
        var qtyInp = document.getElementById('joQtyInput');
        var discInp = document.getElementById('joDiscountInput');
        if (qtyInp) qtyInp.value = '1';
        if (discInp) discInp.value = '0.00';
        if (typeof selectBusinessType === 'function') {
            selectBusinessType('${defaultBusinessType ?: ""}');
        }
    }

    function toggleJobOrderForm(open, preserveEditState) {
        var panel = document.getElementById('createJobOrderPanel');
        if (!panel) return;
        var willOpen = (typeof open === 'boolean') ? open : !panel.classList.contains('open');
        closeAllEosSelects();
        if (modalCloseTimer) {
            clearTimeout(modalCloseTimer);
            modalCloseTimer = null;
        }
        if (willOpen) {
            if (!preserveEditState) {
                resetCreateJobOrderModal();
            }
            panel.style.display = 'flex';
            panel.offsetHeight;
            panel.classList.add('open');
            document.documentElement.style.overflow = 'hidden';
            document.body.style.overflow = 'hidden';
            refreshAllModalCarouselArrows();
            if (typeof requestAnimationFrame === 'function') {
                requestAnimationFrame(refreshAllModalCarouselArrows);
            }
            setTimeout(refreshAllModalCarouselArrows, 360);
            var firstInput = document.getElementById('joQtyInput') || document.getElementById('bizTypeSearchInput');
            if (firstInput && firstInput.offsetParent !== null) firstInput.focus();
        } else {
            hideAjdTaxTooltip();
            closeAjdDuplicateDialog();
            panel.classList.remove('open');
            var ajdPanel = document.getElementById('addJobDetailsPanel');
            if (!ajdPanel || !ajdPanel.classList.contains('open')) {
                document.documentElement.style.overflow = '';
                document.body.style.overflow = '';
            }
            modalCloseTimer = setTimeout(function() {
                if (!panel.classList.contains('open')) {
                    panel.style.display = '';
                }
            }, 280);
        }
    }

    function openEditJobOrderModal(btnEl) {
        if (!btnEl) return;
        selectorMode = 'direct-edit';
        editingCartIndex = -1;
        var idInp = document.getElementById('jobOrderIdInput');
        if (idInp) idInp.value = btnEl.dataset.id || '';
        var titleEl = document.getElementById('jobModalTitle');
        if (titleEl) titleEl.innerHTML = '<i class="bi bi-pencil-square"></i> Edit Job Order';
        var submitBtn = document.getElementById('submitJobOrderBtn');
        if (submitBtn) {
            submitBtn.innerHTML = '<i class="bi bi-check-lg"></i> Save';
            submitBtn.dataset.origHtml = submitBtn.innerHTML;
        }

        applySelectorModalValues(
            btnEl.dataset.bizType || '',
            (btnEl.dataset.serviceName || '').trim(),
            btnEl.dataset.qty || '1',
            btnEl.dataset.discount || '0.00',
            null
        );
        toggleJobOrderForm(true, true);
    }

    var ajdModalEl = document.getElementById('addJobDetailsPanel');
    if (ajdModalEl) {
        if (ajdModalEl.classList.contains('open')) {
            ajdModalEl.style.display = 'flex';
            document.documentElement.style.overflow = 'hidden';
            document.body.style.overflow = 'hidden';
            if (window.history && typeof window.history.replaceState === 'function' && window.location.search.indexOf('showForm=true') !== -1) {
                window.history.replaceState({}, document.title, window.location.pathname);
            }
        }
    }

    var jobModalEl = document.getElementById('createJobOrderPanel');
    if (jobModalEl) {
        if (jobModalEl.classList.contains('open')) {
            jobModalEl.style.display = 'flex';
            document.documentElement.style.overflow = 'hidden';
            document.body.style.overflow = 'hidden';
            if (window.history && typeof window.history.replaceState === 'function' && window.location.search.indexOf('showForm=true') !== -1) {
                window.history.replaceState({}, document.title, window.location.pathname);
            }
            if (typeof requestAnimationFrame === 'function') {
                requestAnimationFrame(function() {
                    if (typeof refreshAllModalCarouselArrows === 'function') refreshAllModalCarouselArrows();
                });
            }
            setTimeout(function() {
                if (typeof refreshAllModalCarouselArrows === 'function') refreshAllModalCarouselArrows();
            }, 120);
        }
    }

    var ajdDupDialogTimer = null;
    var ajdDupHighlightTimer = null;
    var ajdPendingDupIdx = -1;

    function openAjdDuplicateDialog(dupIdx) {
        var dlg = document.getElementById('ajdDuplicateDialog');
        var msgEl = document.getElementById('ajdDupDialogMsg');
        if (!dlg || !msgEl) return;
        ajdPendingDupIdx = (typeof dupIdx === 'number') ? dupIdx : -1;
        msgEl.textContent = 'This job with the selected business type is already added. Do you want to edit that?';
        if (ajdDupDialogTimer) {
            clearTimeout(ajdDupDialogTimer);
            ajdDupDialogTimer = null;
        }
        dlg.style.display = 'flex';
        dlg.offsetHeight;
        dlg.classList.add('open');
        var yesBtn = document.getElementById('ajdDupYesBtn');
        if (yesBtn) yesBtn.focus();
    }

    function closeAjdDuplicateDialog() {
        var dlg = document.getElementById('ajdDuplicateDialog');
        if (!dlg) return;
        if (ajdDupDialogTimer) {
            clearTimeout(ajdDupDialogTimer);
            ajdDupDialogTimer = null;
        }
        dlg.classList.remove('open');
        ajdDupDialogTimer = setTimeout(function() {
            if (!dlg.classList.contains('open')) {
                dlg.style.display = '';
            }
        }, 240);
    }

    function highlightDuplicateCartJob(targetIdx) {
        var listEl = document.getElementById('ajdCartList');
        if (!listEl || targetIdx < 0) return;
        var prevCards = listEl.querySelectorAll('.ajd-item-card.is-dup-highlight');
        for (var p = 0; p < prevCards.length; p++) {
            prevCards[p].classList.remove('is-dup-highlight');
        }
        if (ajdDupHighlightTimer) {
            clearTimeout(ajdDupHighlightTimer);
            ajdDupHighlightTimer = null;
        }
        var targetCard = listEl.querySelector('.ajd-item-card[data-cart-idx="' + targetIdx + '"]');
        if (!targetCard) return;

        var listRect = listEl.getBoundingClientRect();
        var cardRect = targetCard.getBoundingClientRect();
        var desiredOffset = Math.max(12, Math.round((listEl.clientHeight - targetCard.offsetHeight) / 2));
        var targetScrollTop = listEl.scrollTop + (cardRect.top - listRect.top) - desiredOffset;
        targetScrollTop = Math.max(0, Math.min(Math.max(0, listEl.scrollHeight - listEl.clientHeight), targetScrollTop));
        if (typeof listEl.scrollTo === 'function') {
            listEl.scrollTo({ top: targetScrollTop, behavior: 'smooth' });
        } else {
            listEl.scrollTop = targetScrollTop;
        }

        targetCard.offsetWidth;
        targetCard.classList.add('is-dup-highlight');
        ajdDupHighlightTimer = setTimeout(function() {
            targetCard.classList.remove('is-dup-highlight');
        }, 3500);
    }

    function confirmAjdDuplicateEdit() {
        var targetIdx = ajdPendingDupIdx;
        ajdPendingDupIdx = -1;
        closeAjdDuplicateDialog();
        toggleJobOrderForm(false);
        setTimeout(function() {
            highlightDuplicateCartJob(targetIdx);
        }, 120);
    }

    function findDuplicateCartIndex(bizKey, jobCfg, ignoreIdx) {
        var targetBiz = String(bizKey || '').trim().toUpperCase();
        var targetJobId = (jobCfg && jobCfg.id != null && String(jobCfg.id).trim() !== '') ? String(jobCfg.id).trim() : '';
        var targetJobName = String((jobCfg && jobCfg.name) || '').trim().toLowerCase();
        for (var i = 0; i < pendingJobCart.length; i++) {
            if (i === ignoreIdx) continue;
            var item = pendingJobCart[i];
            if (!item) continue;
            var itemBiz = String(item.businessType || '').trim().toUpperCase();
            if (itemBiz !== targetBiz) continue;
            var itemJobId = (item.jobNameId != null && String(item.jobNameId).trim() !== '') ? String(item.jobNameId).trim() : '';
            var itemJobName = String(item.serviceName || '').trim().toLowerCase();
            if ((targetJobId && itemJobId && itemJobId === targetJobId) || (targetJobName && itemJobName === targetJobName)) {
                return i;
            }
        }
        return -1;
    }

    var createJobOrderFormEl = document.getElementById('createJobOrderForm');
    if (createJobOrderFormEl) {
        createJobOrderFormEl.addEventListener('submit', function(e) {
            if (selectorMode !== 'cart') return;
            e.preventDefault();
            if (!currentJobCfg) {
                var sb = document.getElementById('submitJobOrderBtn');
                if (sb) sb.disabled = true;
                return;
            }
            var cfg = (typeof BUSINESS_CONFIG !== 'undefined') ? BUSINESS_CONFIG[currentBizKey] : null;
            var dupIdx = findDuplicateCartIndex(currentBizKey, currentJobCfg, editingCartIndex);
            if (dupIdx !== -1) {
                openAjdDuplicateDialog(dupIdx);
                return;
            }
            if (typeof recalculateJobOrderSummary === 'function') {
                recalculateJobOrderSummary();
            }
            var rMode = ((currentJobCfg.routingType) || 'INSOURCE').toUpperCase();
            var srcLabel = (rMode === 'OUTSOURCE') ? 'Outsource' : 'Insource';
            var partyDisp = (currentJobCfg.partyName && currentJobCfg.partyName.trim() && !(srcLabel === 'Insource' && (currentJobCfg.partyName.trim() === 'In-House Store' || currentJobCfg.partyName.trim() === 'In-House Shop')))
                ? currentJobCfg.partyName.trim()
                : (srcLabel === 'Insource' ? ((typeof JO_STORE_NAME !== 'undefined' && JO_STORE_NAME) ? JO_STORE_NAME : 'E-Sevai Store') : 'Unassigned');
            var s = lastCalculatedSummary || {};
            var existingItemId = (editingCartIndex >= 0 && editingCartIndex < pendingJobCart.length) ? pendingJobCart[editingCartIndex].id : null;
            var entry = {
                id: existingItemId,
                businessType: currentBizKey,
                businessLabel: (cfg && cfg.label) ? cfg.label : currentBizKey,
                jobNameId: currentJobCfg.id,
                serviceName: currentJobCfg.name,
                sourceDisplay: srcLabel,
                partyDisplay: partyDisp,
                partyCharge: s.partyCharge || 0,
                serviceCharge: s.serviceCharge || 0,
                unitAmount: s.unitAmount || 0,
                quantity: s.qty || 1,
                serviceChargesTotal: s.serviceChargesTotal || 0,
                discountPct: s.discountPct || 0,
                discountAmt: s.discountAmt || 0,
                taxableAmt: s.taxableAmt || 0,
                totalTax: s.totalTax || 0,
                taxBreakdown: Array.isArray(s.taxBreakdown) ? s.taxBreakdown : [],
                grandTotal: s.grandTotal || 0
            };
            var isNewAppend = (editingCartIndex < 0);
            if (editingCartIndex >= 0 && editingCartIndex < pendingJobCart.length) {
                pendingJobCart[editingCartIndex] = entry;
            } else {
                pendingJobCart.push(entry);
            }
            editingCartIndex = -1;
            renderAjdCart();
            if (isNewAppend) {
                var ajdList = document.getElementById('ajdCartList');
                if (ajdList) ajdList.scrollTop = ajdList.scrollHeight;
            }
            toggleJobOrderForm(false);
        });
    }

    var addJobDetailsFormEl = document.getElementById('addJobDetailsForm');
    if (addJobDetailsFormEl) {
        addJobDetailsFormEl.addEventListener('submit', function(e) {
            if (pendingJobCart.length === 0) {
                e.preventDefault();
                return;
            }
            renderAjdCart();
        });
    }

    var CASH_DENOMINATIONS = [500, 200, 100, 50, 20, 10, 5, 2, 1];
    var payModalPayableAmount = 0;
    var payModalExactPayableAmount = 0;

    function buildCashDenomTable() {
        var tbody = document.getElementById('cashDenomTableBody');
        if (!tbody) return;
        tbody.innerHTML = CASH_DENOMINATIONS.map(function(note) {
            return '<tr>' +
                '<td class="pay-denom-note">\u20b9' + note + '</td>' +
                '<td><input type="text" inputmode="numeric" pattern="[0-9]*" value="" placeholder="0" class="pay-denom-input" data-side="in" data-denom="' + note + '" oninput="sanitizeDenomInput(this); recalcUnifiedPayment()"></td>' +
                '<td class="pay-denom-line-total" id="denomTotal_in_' + note + '">\u20b90</td>' +
                '<td><input type="text" inputmode="numeric" pattern="[0-9]*" value="" placeholder="0" class="pay-denom-input" data-side="out" data-denom="' + note + '" oninput="sanitizeDenomInput(this); recalcUnifiedPayment()"></td>' +
                '<td class="pay-denom-line-total" style="padding-right: 11px;" id="denomTotal_out_' + note + '">\u20b90</td>' +
                '</tr>';
        }).join('');
    }
    buildCashDenomTable();

    window.sanitizeDenomInput = function(inp) {
        if (!inp) return;
        inp.value = String(inp.value || '').replace(/[^0-9]/g, '').replace(/^0+/, '');
    };

    function getDenomTotals(side) {
        var counts = {};
        var total = 0;
        document.querySelectorAll('.pay-denom-input[data-side="' + side + '"]').forEach(function(inp) {
            var note = parseInt(inp.getAttribute('data-denom'), 10) || 0;
            var cnt = parseInt(inp.value, 10);
            if (isNaN(cnt) || cnt < 0) cnt = 0;
            counts[note] = cnt;
            var lineAmt = note * cnt;
            total += lineAmt;
            var lineEl = document.getElementById('denomTotal_' + side + '_' + note);
            if (lineEl) lineEl.textContent = '\u20b9' + lineAmt;
        });
        return { counts: counts, total: total };
    }

    window.clearCashDenoms = function(side) {
        document.querySelectorAll('.pay-denom-input[data-side="' + side + '"]').forEach(function(inp) {
            inp.value = '';
        });
        recalcUnifiedPayment();
    };

    window.sanitizeUpiAmountInput = function(inp) {
        if (!inp) return;
        var raw = String(inp.value || '').replace(/[^0-9.]/g, '');
        var parts = raw.split('.');
        if (parts.length > 2) {
            raw = parts[0] + '.' + parts.slice(1).join('');
            parts = raw.split('.');
        }
        if (parts[1] && parts[1].length > 2) {
            raw = parts[0] + '.' + parts[1].slice(0, 2);
        }
        inp.value = raw;
    };

    window.fillFullUpiAmount = function() {
        var inp = document.getElementById('upiPaidAmountInput');
        if (inp) {
            inp.value = Number(payModalExactPayableAmount || 0).toFixed(2);
        }
        recalcUnifiedPayment();
    };

    window.clearUpiAmount = function() {
        var inp = document.getElementById('upiPaidAmountInput');
        if (inp) inp.value = '';
        var chk = document.getElementById('upiPaymentConfirmedChk');
        if (chk) chk.checked = false;
        recalcUnifiedPayment();
    };

    function getParsedUpiAmount() {
        var inp = document.getElementById('upiPaidAmountInput');
        var v = inp ? parseFloat(inp.value) : 0;
        if (isNaN(v) || v < 0) v = 0;
        return Number(v.toFixed(2));
    }

    var payToastTimer = null;
    function setPayValidationError(msg) {
        var box = document.getElementById('payToastAlert');
        var txt = document.getElementById('payToastAlertText');
        if (!box || !txt) return;
        if (payToastTimer) {
            clearTimeout(payToastTimer);
            payToastTimer = null;
        }
        if (msg) {
            txt.textContent = msg;
            box.style.display = 'flex';
            box.classList.remove('hide');
            payToastTimer = setTimeout(function() {
                setPayValidationError('');
            }, 4000);
        } else {
            box.classList.add('hide');
            box.style.display = 'none';
            txt.textContent = '';
        }
    }

    window.recalcUnifiedPayment = function() {
        setPayValidationError('');
        var exactPayable = Math.max(0, Number((payModalExactPayableAmount || 0).toFixed(2)));
        var upiPaid = getParsedUpiAmount();
        var isFullUpi = (exactPayable > 0) ? (upiPaid + 0.001 >= exactPayable) : true;
        var cashDue = isFullUpi ? 0 : Math.max(0, Math.round(exactPayable - upiPaid));

        var cashSection = document.getElementById('cashDenomSection');
        if (cashSection) {
            cashSection.classList.toggle('is-locked', isFullUpi);
            cashSection.querySelectorAll('.pay-denom-input, .pay-mini-btn').forEach(function(el) {
                el.disabled = isFullUpi;
                if (isFullUpi && el.classList.contains('pay-denom-input')) {
                    el.value = '';
                }
            });
        }

        var upiChk = document.getElementById('upiPaymentConfirmedChk');
        var upiLbl = document.getElementById('upiConfirmLabel');
        if (upiChk) {
            upiChk.disabled = (upiPaid <= 0);
            if (upiPaid <= 0) upiChk.checked = false;
        }
        if (upiLbl) {
            upiLbl.classList.toggle('is-disabled', upiPaid <= 0);
        }

        var inRes = getDenomTotals('in');
        var outRes = getDenomTotals('out');
        var received = isFullUpi ? 0 : Math.round(inRes.total);
        var returned = isFullUpi ? 0 : Math.round(outRes.total);
        var crDr = computePaymentCrDr(exactPayable, upiPaid, isFullUpi, cashDue, received, returned);

        var inTotalEl = document.getElementById('cashInTotalText');
        if (inTotalEl) inTotalEl.textContent = '\u20b9' + received;
        var outTotalEl = document.getElementById('cashOutTotalText');
        if (outTotalEl) outTotalEl.textContent = '\u20b9' + returned;

        var calcPayEl = document.getElementById('payCalcPayable');
        if (calcPayEl) calcPayEl.textContent = '\u20b9' + exactPayable.toFixed(2);
        var calcUpiEl = document.getElementById('payCalcUpiPaid');
        if (calcUpiEl) calcUpiEl.textContent = '\u20b9' + upiPaid.toFixed(2);
        var calcCashDueEl = document.getElementById('payCalcCashDue');
        if (calcCashDueEl) calcCashDueEl.textContent = '\u20b9' + cashDue;
        var calcRecEl = document.getElementById('payCalcReceived');
        if (calcRecEl) calcRecEl.textContent = '\u20b9' + received;
        var calcRetEl = document.getElementById('payCalcReturned');
        if (calcRetEl) calcRetEl.textContent = '\u20b9' + returned;

        var crValEl = document.getElementById('payCrVal');
        var crPillEl = document.getElementById('payCrPill');
        if (crValEl) crValEl.textContent = '\u20b9' + crDr.crAmount.toFixed(2);
        if (crPillEl) crPillEl.classList.toggle('is-cr', crDr.crAmount > 0);
        var drValEl = document.getElementById('payDrVal');
        var drPillEl = document.getElementById('payDrPill');
        if (drValEl) drValEl.textContent = '\u20b9' + crDr.drAmount.toFixed(2);
        if (drPillEl) drPillEl.classList.toggle('is-dr', crDr.drAmount > 0);

        var balLbl = document.getElementById('payCalcBalanceLabel');
        var balVal = document.getElementById('payCalcBalanceVal');
        var diffFromCashDue = received - cashDue;
        var remainingToReturn = Math.round(diffFromCashDue - returned);
        if (isFullUpi) {
            if (upiPaid > exactPayable + 0.001) {
                if (balLbl) balLbl.textContent = 'Extra Paid';
                if (balVal) {
                    balVal.textContent = '\u20b9' + (upiPaid - exactPayable).toFixed(2);
                    balVal.style.color = '#1d4ed8';
                }
            } else {
                if (balLbl) balLbl.textContent = 'Balance to Return';
                if (balVal) {
                    balVal.textContent = '\u20b90';
                    balVal.style.color = '#166534';
                }
            }
        } else if (diffFromCashDue < 0) {
            if (balLbl) balLbl.textContent = 'Pending Amount';
            if (balVal) {
                balVal.textContent = '\u20b9' + Math.round(Math.abs(remainingToReturn));
                balVal.style.color = '#b91c1c';
            }
        } else if (remainingToReturn > 0) {
            if (balLbl) balLbl.textContent = 'Balance to Return';
            if (balVal) {
                balVal.textContent = '\u20b9' + remainingToReturn;
                balVal.style.color = '#b45309';
            }
        } else if (remainingToReturn === 0) {
            if (balLbl) balLbl.textContent = 'Balance to Return';
            if (balVal) {
                balVal.textContent = '\u20b90';
                balVal.style.color = '#166534';
            }
        } else {
            if (balLbl) balLbl.textContent = 'Excess Returned';
            if (balVal) {
                balVal.textContent = '\u20b9' + Math.abs(remainingToReturn);
                balVal.style.color = '#b91c1c';
            }
        }

        renderUpiQrCode();
    };

    function computePaymentCrDr(exactPayable, upiPaid, isFullUpi, cashDue, received, returned) {
        var upiNum = Math.max(0, Number((upiPaid || 0).toFixed(2)));
        var crAmount = 0;
        var drAmount = 0;
        if (isFullUpi) {
            if (upiNum > exactPayable + 0.001) {
                drAmount = Number((upiNum - exactPayable).toFixed(2));
            }
        } else if (upiNum <= 0 && received <= 0 && returned <= 0 && exactPayable > 0) {
            crAmount = Number(exactPayable.toFixed(2));
        } else {
            var netCash = Math.max(0, received - returned);
            var diff = netCash - cashDue;
            if (diff < 0) {
                crAmount = Number(Math.abs(diff).toFixed(2));
            } else if (diff > 0) {
                drAmount = Number(diff.toFixed(2));
            }
        }
        return { crAmount: crAmount, drAmount: drAmount };
    }
    window.recalcCashPayment = window.recalcUnifiedPayment;

    var payModalCloseTimer = null;
    window.toggleJobPaymentModal = function(show) {
        var modal = document.getElementById('jobPaymentModal');
        if (!modal) return;
        if (payModalCloseTimer) {
            clearTimeout(payModalCloseTimer);
            payModalCloseTimer = null;
        }
        if (show) {
            modal.style.display = 'flex';
            modal.offsetHeight;
            modal.classList.add('open');
            document.documentElement.style.overflow = 'hidden';
            document.body.style.overflow = 'hidden';
        } else {
            modal.classList.remove('open');
            var ajdPanel = document.getElementById('addJobDetailsPanel');
            var selectorPanel = document.getElementById('createJobOrderPanel');
            if ((!ajdPanel || !ajdPanel.classList.contains('open')) && (!selectorPanel || !selectorPanel.classList.contains('open'))) {
                document.documentElement.style.overflow = '';
                document.body.style.overflow = '';
            }
            payModalCloseTimer = setTimeout(function() {
                if (!modal.classList.contains('open')) {
                    modal.style.display = '';
                }
            }, 280);
        }
    };

    var UPI_PAYEE_NAME = "${raw((storeName ?: 'E-Sevai Store').replace('\\', '\\\\').replace('"', '\\"'))}";

    function isValidUpiVpa(vpa) {
        return /^[a-zA-Z0-9.\-_]{2,}@[a-zA-Z0-9]{2,}$/.test((vpa || '').trim());
    }

    window.renderUpiQrCode = function() {
        var vpaInput = document.getElementById('upiVpaInput');
        var qrFrame = document.getElementById('upiQrFrame');
        var amtBadge = document.getElementById('upiQrAmountBadge');
        var hiddenUpi = document.getElementById('ajdUpiIdInput');
        var vpa = vpaInput ? vpaInput.value.trim() : '';
        if (hiddenUpi) hiddenUpi.value = vpa;

        var upiAmt = getParsedUpiAmount();
        var qrAmt = upiAmt > 0 ? upiAmt : Math.max(0, Number((payModalExactPayableAmount || 0).toFixed(2)));
        var qrAmtStr = qrAmt.toFixed(2);
        if (amtBadge) {
            amtBadge.textContent = (upiAmt > 0 ? 'Scan & Pay ' : 'QR (Full): ') + '\u20b9' + qrAmtStr;
        }
        if (!qrFrame) return;

        if (!isValidUpiVpa(vpa)) {
            qrFrame.innerHTML = '<div class="pay-upi-qr-empty"><i class="bi bi-qr-code"></i><span>Enter valid UPI ID (e.g. name@bank) to generate QR</span></div>';
            return;
        }
        if (typeof window.qrcode !== 'function') {
            qrFrame.innerHTML = '<div class="pay-upi-qr-empty"><i class="bi bi-exclamation-triangle"></i><span>QR library unavailable</span></div>';
            return;
        }

        var txnEl = document.getElementById('ajdTransactionNumberInput');
        var txnLabel = (txnEl && txnEl.value.trim()) ? txnEl.value.trim() : 'JobOrder';
        var upiUri = 'upi://pay?pa=' + encodeURIComponent(vpa) +
            '&pn=' + encodeURIComponent(UPI_PAYEE_NAME || 'E-Sevai Store') +
            '&am=' + qrAmtStr +
            '&cu=INR' +
            '&tn=' + encodeURIComponent('Order ' + txnLabel);

        var qr = window.qrcode(0, 'M');
        qr.addData(upiUri);
        qr.make();
        qrFrame.innerHTML = qr.createSvgTag({ cellSize: 4, margin: 2, scalable: true });
    };

    window.openPaymentFromOrderRow = function(btnEl) {
        if (!btnEl) return;
        var txnNo = (btnEl.getAttribute('data-txn-no') || (btnEl.dataset ? btnEl.dataset.txnNo : '') || '').trim();
        var txnData = (typeof TXN_EDIT_MAP === 'object' && TXN_EDIT_MAP && txnNo) ? TXN_EDIT_MAP[txnNo] : null;
        if (!txnData || !Array.isArray(txnData.items) || txnData.items.length === 0) {
            var fallbackStatus = String(btnEl.getAttribute('data-status') || 'PENDING').toUpperCase();
            if (fallbackStatus === 'COMPLETED' || fallbackStatus === 'CANCELLED') return;
            var bizCode = (btnEl.getAttribute('data-biz-type') || '').trim();
            var svcName = (btnEl.getAttribute('data-service-name') || '').trim();
            var qtyVal = parseInt(btnEl.getAttribute('data-qty') || '1', 10) || 1;
            var discVal = parseFloat(btnEl.getAttribute('data-discount') || '0') || 0;
            var jobIdAttr = parseInt(btnEl.getAttribute('data-id') || '0', 10) || null;
            if (!svcName) return;
            txnData = {
                transactionNumber: txnNo,
                overallStatus: fallbackStatus,
                customerName: '',
                customerMobile: '',
                items: [{
                    id: jobIdAttr,
                    businessType: bizCode,
                    businessLabel: bizCode,
                    serviceName: svcName,
                    quantity: qtyVal,
                    discountPct: discVal,
                    grandTotal: 0
                }]
            };
        }
        var st = String(txnData.overallStatus || 'PENDING').toUpperCase();
        if (st === 'COMPLETED' || st === 'CANCELLED') return;

        var txnInp = document.getElementById('ajdTransactionNumberInput');
        var orderStInp = document.getElementById('ajdOrderStatusInput');
        var custInp = document.getElementById('ajdCustomerName');
        var mobInp = document.getElementById('ajdCustomerMobile');
        if (txnInp) txnInp.value = txnNo;
        if (custInp) custInp.value = txnData.customerName || '';
        if (mobInp) mobInp.value = txnData.customerMobile || '';

        pendingJobCart = [];
        for (var i = 0; i < txnData.items.length; i++) {
            pendingJobCart.push(Object.assign({}, txnData.items[i]));
        }
        isEditingCompletedOrder = false;
        currentEditOrderStatus = st;
        if (orderStInp) orderStInp.value = st;
        renderAjdCart();
        openJobPaymentModal();
    };

    window.saveJobOrderAsPaymentPending = function() {
        if (isEditingCompletedOrder || !addJobDetailsFormEl || !Array.isArray(pendingJobCart) || pendingJobCart.length === 0) return;
        var orderStInp = document.getElementById('ajdOrderStatusInput');
        var modeInput = document.getElementById('ajdPaymentModeInput');
        var statusInput = document.getElementById('ajdPaymentStatusInput');
        var paidInput = document.getElementById('ajdPaidAmountInput');
        var notesInput = document.getElementById('ajdPaymentNotesInput');
        var breakdownInput = document.getElementById('ajdCashBreakdownInput');
        var crInput = document.getElementById('ajdCrAmountInput');
        var drInput = document.getElementById('ajdDrAmountInput');

        if (isEditingCompletedOrder) {
            if (orderStInp) orderStInp.value = 'COMPLETED';
        } else {
            if (orderStInp) orderStInp.value = 'PAYMENT_PENDING';
            if (modeInput) modeInput.value = 'PENDING';
            if (statusInput) statusInput.value = 'PENDING';
            if (paidInput) paidInput.value = '0';
            if (crInput) crInput.value = '0.00';
            if (drInput) drInput.value = '0.00';
            if (notesInput) notesInput.value = 'Saved as Payment Pending';
            if (breakdownInput) breakdownInput.value = '';
        }

        renderAjdCart();
        toggleAddJobDetailsModal(false);
        addJobDetailsFormEl.submit();
    };

    window.openJobPaymentModal = function() {
        if (isEditingCompletedOrder || !Array.isArray(pendingJobCart) || pendingJobCart.length === 0) return;
        var custNameEl = document.getElementById('ajdCustomerName');
        var custMobEl = document.getElementById('ajdCustomerMobile');
        var txnEl = document.getElementById('ajdTransactionNumberInput');

        var rawPayableSum = pendingJobCart.reduce(function(sum, item) {
            return sum + (parseFloat(item.grandTotal) || 0);
        }, 0);
        payModalExactPayableAmount = Number(rawPayableSum.toFixed(2));
        payModalPayableAmount = Math.round(rawPayableSum);

        var custName = (custNameEl && custNameEl.value.trim()) ? custNameEl.value.trim() : 'Walk-in Customer';
        var custMob = (custMobEl && custMobEl.value.trim()) ? custMobEl.value.trim() : '';
        var txnNo = (txnEl && txnEl.value.trim()) ? txnEl.value.trim() : 'New Order';
        var jobWord = pendingJobCart.length === 1 ? 'Job' : 'Jobs';

        var modalCust = document.getElementById('payModalCustomerLabel');
        if (modalCust) modalCust.textContent = custMob ? (custName + ' (' + custMob + ')') : custName;
        var modalSub = document.getElementById('payModalSubLabel');
        if (modalSub) modalSub.textContent = pendingJobCart.length + ' ' + jobWord + ' \u2022 ' + txnNo;
        var modalTotal = document.getElementById('payModalTotalVal');
        if (modalTotal) modalTotal.textContent = '\u20b9' + payModalExactPayableAmount.toFixed(2);

        var upiAmtInp = document.getElementById('upiPaidAmountInput');
        if (upiAmtInp) upiAmtInp.value = '';
        var upiChk = document.getElementById('upiPaymentConfirmedChk');
        if (upiChk) upiChk.checked = false;
        document.querySelectorAll('.pay-denom-input').forEach(function(inp) {
            inp.value = '';
        });
        setPayValidationError('');
        recalcUnifiedPayment();
        toggleJobPaymentModal(true);
    };

    var pendingCrDrPayPayload = null;
    var payLookupDebounceTimer = null;

    function executePaymentOrderSave(payload) {
        if (!addJobDetailsFormEl || !payload) return;
        var orderStInp = document.getElementById('ajdOrderStatusInput');
        var modeInput = document.getElementById('ajdPaymentModeInput');
        var statusInput = document.getElementById('ajdPaymentStatusInput');
        var paidInput = document.getElementById('ajdPaidAmountInput');
        var notesInput = document.getElementById('ajdPaymentNotesInput');
        var breakdownInput = document.getElementById('ajdCashBreakdownInput');
        var upiHiddenInput = document.getElementById('ajdUpiIdInput');
        var crInput = document.getElementById('ajdCrAmountInput');
        var drInput = document.getElementById('ajdDrAmountInput');

        var hasCr = payload.crAmount > 0;
        var finalOrderStatus = hasCr ? 'PAYMENT_PENDING' : 'COMPLETED';
        var finalPayStatus = hasCr ? (payload.totalPaidAmt > 0 ? 'PARTIAL' : 'PENDING') : 'PAID';

        if (orderStInp) orderStInp.value = finalOrderStatus;
        if (modeInput) modeInput.value = payload.finalMode;
        if (statusInput) statusInput.value = finalPayStatus;
        if (paidInput) paidInput.value = String(payload.totalPaidAmt);
        if (upiHiddenInput) upiHiddenInput.value = payload.hasUpi ? payload.vpa : '';
        if (crInput) crInput.value = payload.crAmount.toFixed(2);
        if (drInput) drInput.value = payload.drAmount.toFixed(2);

        var noteParts = [];
        if (payload.hasUpi) noteParts.push('UPI (' + payload.vpa + '): \u20b9' + payload.upiPaid.toFixed(2));
        if (!payload.isFullUpi && payload.cashDue > 0 && (payload.received > 0 || payload.returned > 0)) {
            noteParts.push('Cash Received: \u20b9' + payload.received + ', Balance Returned: \u20b9' + payload.returned);
        }
        if (payload.crAmount > 0) noteParts.push('CR (Credit Remaining): \u20b9' + payload.crAmount.toFixed(2));
        if (payload.drAmount > 0) noteParts.push('DR (Advance): \u20b9' + payload.drAmount.toFixed(2));
        if (notesInput) notesInput.value = noteParts.join(' | ');

        if (breakdownInput) {
            breakdownInput.value = JSON.stringify({
                mode: payload.finalMode,
                upiAmount: payload.upiPaid,
                upiId: payload.hasUpi ? payload.vpa : '',
                cashDue: payload.cashDue,
                received: payload.inCounts,
                returned: payload.outCounts,
                receivedTotal: payload.received,
                returnedTotal: payload.returned,
                netCashPaid: payload.netCashPaid,
                totalPaid: payload.totalPaidAmt,
                crAmount: payload.crAmount,
                drAmount: payload.drAmount
            });
        }

        setPayValidationError('');
        pendingCrDrPayPayload = null;
        closePayPhoneDialog();
        renderAjdCart();
        toggleAddJobDetailsModal(false);
        var ajdPanelEl = document.getElementById('addJobDetailsPanel');
        if (ajdPanelEl) ajdPanelEl.style.display = 'none';
        toggleJobPaymentModal(false);
        addJobDetailsFormEl.submit();
    }

    function setPayPhoneDialogError(msg) {
        var errEl = document.getElementById('payPhoneDialogError');
        if (!errEl) return;
        errEl.textContent = msg || '';
        errEl.style.display = msg ? 'block' : 'none';
    }

    function setPayPhoneStatusChip(variant, html) {
        var chip = document.getElementById('payPhoneStatusChip');
        if (!chip) return;
        chip.className = 'pay-phone-status-chip';
        if (!variant || !html) {
            chip.innerHTML = '';
            return;
        }
        chip.classList.add('is-' + variant, 'is-visible');
        chip.innerHTML = html;
    }

    function resetPayPhoneLookupUi() {
        var collapseEl = document.getElementById('payPhoneLookupCollapse');
        var resultEl = document.getElementById('payPhoneLookupResult');
        if (collapseEl) collapseEl.classList.remove('is-open');
        if (resultEl) resultEl.innerHTML = '';
        setPayPhoneStatusChip('', '');
    }

    window.closePayPhoneDialog = function() {
        var dlg = document.getElementById('payCustomerPhoneDialog');
        if (dlg) dlg.classList.remove('open');
        setPayPhoneDialogError('');
        resetPayPhoneLookupUi();
    };

    window.openPayPhoneDialog = function(payload) {
        pendingCrDrPayPayload = payload;
        var dlg = document.getElementById('payCustomerPhoneDialog');
        if (!dlg) return;

        var titleEl = document.getElementById('payPhoneDialogTitle');
        var summaryEl = document.getElementById('payPhoneDialogSummaryText');
        var hasCr = payload.crAmount > 0;
        var hasDr = payload.drAmount > 0;
        if (hasCr && !hasDr) {
            if (titleEl) titleEl.innerHTML = '<i class="bi bi-wallet2"></i> Save as Credit Remaining?';
            if (summaryEl) summaryEl.textContent = 'Do you want to save this order as Credit Remaining?';
        } else if (!hasCr && hasDr) {
            if (titleEl) titleEl.innerHTML = '<i class="bi bi-wallet2"></i> Save Advance (DR)?';
            if (summaryEl) summaryEl.textContent = 'Do you want to save the extra amount as DR (Advance)?';
        } else {
            if (titleEl) titleEl.innerHTML = '<i class="bi bi-wallet2"></i> Save CR / DR Balance?';
            if (summaryEl) summaryEl.textContent = 'Do you want to save this order with Credit Remaining & Advance?';
        }

        var crValEl = document.getElementById('payDlgCrVal');
        var crPillEl = document.getElementById('payDlgCrPill');
        if (crValEl) crValEl.textContent = '\u20b9' + payload.crAmount.toFixed(2);
        if (crPillEl) crPillEl.classList.toggle('is-cr', hasCr);

        var drValEl = document.getElementById('payDlgDrVal');
        var drPillEl = document.getElementById('payDlgDrPill');
        if (drValEl) drValEl.textContent = '\u20b9' + payload.drAmount.toFixed(2);
        if (drPillEl) drPillEl.classList.toggle('is-dr', hasDr);

        var formMobileEl = document.getElementById('ajdCustomerMobile');
        var dlgPhoneEl = document.getElementById('payPhoneInput');

        if (dlgPhoneEl) dlgPhoneEl.value = formMobileEl ? formMobileEl.value.trim() : '';
        setPayPhoneDialogError('');
        resetPayPhoneLookupUi();

        dlg.classList.add('open');
        if (dlgPhoneEl) {
            setTimeout(function() { dlgPhoneEl.focus(); }, 60);
            var existingDigits = dlgPhoneEl.value.replace(/\D/g, '');
            if (existingDigits.length >= 10) {
                lookupCustomerCrDrByPhone();
            }
        }
    };

    window.onPayDialogPhoneInput = function(inp) {
        if (!inp) return;
        setPayPhoneDialogError('');
        if (payLookupDebounceTimer) clearTimeout(payLookupDebounceTimer);
        var digits = (inp.value || '').replace(/\D/g, '');
        if (digits.length < 10) {
            resetPayPhoneLookupUi();
            return;
        }
        payLookupDebounceTimer = setTimeout(function() {
            lookupCustomerCrDrByPhone();
        }, 250);
    };

    function escapeHtml(str) {
        return String(str == null ? '' : str)
            .replace(/&/g, '&amp;')
            .replace(/</g, '&lt;')
            .replace(/>/g, '&gt;')
            .replace(/"/g, '&quot;')
            .replace(/'/g, '&#39;');
    }

    window.lookupCustomerCrDrByPhone = function() {
        if (payLookupDebounceTimer) {
            clearTimeout(payLookupDebounceTimer);
            payLookupDebounceTimer = null;
        }
        var dlgPhoneEl = document.getElementById('payPhoneInput');
        var collapseEl = document.getElementById('payPhoneLookupCollapse');
        var resultEl = document.getElementById('payPhoneLookupResult');
        var findBtn = document.getElementById('payPhoneFindBtn');
        var digits = dlgPhoneEl ? dlgPhoneEl.value.replace(/\D/g, '') : '';
        if (digits.length < 10) {
            resetPayPhoneLookupUi();
            setPayPhoneDialogError('Please enter a valid 10-digit phone number to search.');
            if (dlgPhoneEl) dlgPhoneEl.focus();
            return;
        }
        setPayPhoneDialogError('');
        if (findBtn) {
            findBtn.disabled = true;
            findBtn.innerHTML = '<i class="bi bi-hourglass-split"></i> Checking...';
        }
        setPayPhoneStatusChip('checking', '<i class="bi bi-hourglass-split"></i> Checking...');

        var txnIdEl = document.getElementById('ajdTransactionNumberInput');
        var excludeTxn = txnIdEl ? txnIdEl.value.trim() : '';
        var lookupUrl = '${createLink(controller: "jobOrder", action: "lookupCustomerCrDr")}' +
            '?mobile=' + encodeURIComponent(digits) +
            (excludeTxn ? ('&excludeTxn=' + encodeURIComponent(excludeTxn)) : '');

        fetch(lookupUrl, { credentials: 'same-origin', headers: { 'Accept': 'application/json' } })
            .then(function(res) {
                if (!res.ok) throw new Error('HTTP ' + res.status);
                return res.json();
            })
            .then(function(data) {
                if (!data || !data.success) {
                    if (collapseEl) collapseEl.classList.remove('is-open');
                    setPayPhoneStatusChip('error', '<i class="bi bi-exclamation-circle"></i> Check failed');
                    return;
                }
                var prevCr = Number(data.totalCr || 0);
                var prevDr = Number(data.totalDr || 0);
                var hasBalance = (prevCr > 0 || prevDr > 0);
                if (!data.found) {
                    if (collapseEl) collapseEl.classList.remove('is-open');
                    if (resultEl) resultEl.innerHTML = '';
                    setPayPhoneStatusChip('new', '<i class="bi bi-person-plus"></i> New mobile number');
                    return;
                }
                if (!hasBalance) {
                    if (collapseEl) collapseEl.classList.remove('is-open');
                    if (resultEl) resultEl.innerHTML = '';
                    setPayPhoneStatusChip('settled', '<i class="bi bi-check-circle"></i> Existing customer &bull; No CR / DR');
                    return;
                }

                var curCr = pendingCrDrPayPayload ? Number(pendingCrDrPayPayload.crAmount || 0) : 0;
                var curDr = pendingCrDrPayPayload ? Number(pendingCrDrPayPayload.drAmount || 0) : 0;
                var crOrdersCount = Number(data.recordCount || data.orderCount || 0);
                var recentRows = Array.isArray(data.recentRecords) ? data.recentRecords : [];
                var tableRowsHtml = '';
                for (var i = 0; i < recentRows.length; i++) {
                    var rec = recentRows[i];
                    var rCr = Number(rec.crAmount || 0);
                    var rDr = Number(rec.drAmount || 0);
                    tableRowsHtml += '<tr>' +
                        '<td>' +
                            '<span class="mono" style="font-weight:700;color:#0f172a;">' + escapeHtml(rec.txnNumber || '-') + '</span>' +
                            (rec.dateLabel ? ('<span style="display:block;font-size:10px;color:#64748b;">' + escapeHtml(rec.dateLabel) + '</span>') : '') +
                        '</td>' +
                        '<td class="is-num mono ' + (rCr > 0 ? 'pay-crdr-cell-cr' : 'pay-crdr-cell-zero') + '">\u20b9' + rCr.toFixed(2) + '</td>' +
                        '<td class="is-num mono ' + (rDr > 0 ? 'pay-crdr-cell-dr' : 'pay-crdr-cell-zero') + '">\u20b9' + rDr.toFixed(2) + '</td>' +
                    '</tr>';
                }
                if (!tableRowsHtml) {
                    tableRowsHtml = '<tr>' +
                        '<td style="font-weight:600;color:#475569;">Prior Balance</td>' +
                        '<td class="is-num mono ' + (prevCr > 0 ? 'pay-crdr-cell-cr' : 'pay-crdr-cell-zero') + '">\u20b9' + prevCr.toFixed(2) + '</td>' +
                        '<td class="is-num mono ' + (prevDr > 0 ? 'pay-crdr-cell-dr' : 'pay-crdr-cell-zero') + '">\u20b9' + prevDr.toFixed(2) + '</td>' +
                    '</tr>';
                }

                if (resultEl) {
                    resultEl.innerHTML =
                        '<div class="pay-phone-history-head">' +
                            '<span class="pay-phone-history-title">' +
                                (data.customerName ? (escapeHtml(data.customerName) + ' &bull; ') : '') +
                                crOrdersCount + ' CR/DR order' + (crOrdersCount === 1 ? '' : 's') +
                            '</span>' +
                            '<span class="pay-phone-history-sub">Existing Records</span>' +
                        '</div>' +
                        '<div class="pay-crdr-table-wrap">' +
                            '<table class="pay-crdr-table">' +
                                '<thead>' +
                                    '<tr>' +
                                        '<th>Order</th>' +
                                        '<th class="is-num">CR</th>' +
                                        '<th class="is-num">DR</th>' +
                                    '</tr>' +
                                '</thead>' +
                                '<tbody>' + tableRowsHtml + '</tbody>' +
                                '<tfoot>' +
                                    '<tr>' +
                                        '<td>Total</td>' +
                                        '<td class="is-num mono ' + (prevCr > 0 ? 'pay-crdr-cell-cr' : 'pay-crdr-cell-zero') + '">\u20b9' + prevCr.toFixed(2) + '</td>' +
                                        '<td class="is-num mono ' + (prevDr > 0 ? 'pay-crdr-cell-dr' : 'pay-crdr-cell-zero') + '">\u20b9' + prevDr.toFixed(2) + '</td>' +
                                    '</tr>' +
                                '</tfoot>' +
                            '</table>' +
                        '</div>' +
                        '<div class="pay-phone-history-foot">' +
                            '<span>After this order:</span>' +
                            '<span class="mono">Total CR <strong>\u20b9' + (prevCr + curCr).toFixed(2) + '</strong> &bull; Total DR <strong>\u20b9' + (prevDr + curDr).toFixed(2) + '</strong></span>' +
                        '</div>';
                }
                setPayPhoneStatusChip('crdr', '<i class="bi bi-wallet2"></i> CR / DR found');
                if (collapseEl) collapseEl.classList.add('is-open');
            })
            .catch(function() {
                if (collapseEl) collapseEl.classList.remove('is-open');
                setPayPhoneStatusChip('error', '<i class="bi bi-wifi-off"></i> Lookup unavailable');
            })
            .finally(function() {
                if (findBtn) {
                    findBtn.disabled = false;
                    findBtn.innerHTML = '<i class="bi bi-search"></i> Find';
                }
            });
    };

    window.confirmPayPhoneDialogAndSave = function() {
        if (!pendingCrDrPayPayload) return;
        var dlgPhoneEl = document.getElementById('payPhoneInput');
        var rawPhone = dlgPhoneEl ? dlgPhoneEl.value.trim() : '';
        var formMobileEl = document.getElementById('ajdCustomerMobile');
        if (formMobileEl) formMobileEl.value = rawPhone;
        executePaymentOrderSave(pendingCrDrPayPayload);
    };

    window.confirmDummyPaymentAndSave = function() {
        if (!addJobDetailsFormEl || pendingJobCart.length === 0 || isEditingCompletedOrder) return;

        var exactPayable = Math.max(0, Number((payModalExactPayableAmount || 0).toFixed(2)));
        var upiPaid = getParsedUpiAmount();

        var hasUpi = (upiPaid > 0);
        var isFullUpi = (exactPayable > 0) ? (upiPaid + 0.001 >= exactPayable) : true;
        var cashDue = isFullUpi ? 0 : Math.max(0, Math.round(exactPayable - upiPaid));
        var vpaInput = document.getElementById('upiVpaInput');
        var upiChk = document.getElementById('upiPaymentConfirmedChk');
        var vpa = vpaInput ? vpaInput.value.trim() : '';

        if (hasUpi) {
            if (!isValidUpiVpa(vpa)) {
                setPayValidationError('Please enter a valid UPI ID (e.g. name@bank) to generate the QR.');
                return;
            }
            if (!upiChk || !upiChk.checked) {
                setPayValidationError('Please confirm UPI payment is received before completing the order.');
                return;
            }
        }

        var received = 0;
        var returned = 0;
        var inRes = { counts: {}, total: 0 };
        var outRes = { counts: {}, total: 0 };

        if (!isFullUpi && cashDue > 0) {
            inRes = getDenomTotals('in');
            outRes = getDenomTotals('out');
            received = Math.round(inRes.total);
            returned = Math.round(outRes.total);
            if (returned > received) {
                setPayValidationError('Balance Given (\u20b9' + returned + ') cannot exceed Cash Received (\u20b9' + received + ').');
                return;
            }
        }

        var crDr = computePaymentCrDr(exactPayable, upiPaid, isFullUpi, cashDue, received, returned);
        var netCashPaid = Math.max(0, received - returned);
        var finalMode = (hasUpi && !isFullUpi) ? 'UPI_CASH' : (hasUpi ? 'UPI' : (crDr.crAmount > 0 && netCashPaid === 0 ? 'PENDING' : 'CASH'));
        var totalPaidAmt = Number((upiPaid + netCashPaid).toFixed(2));

        var payload = {
            exactPayable: exactPayable,
            upiPaid: upiPaid,
            hasUpi: hasUpi,
            isFullUpi: isFullUpi,
            cashDue: cashDue,
            vpa: vpa,
            received: received,
            returned: returned,
            inCounts: inRes.counts,
            outCounts: outRes.counts,
            netCashPaid: netCashPaid,
            finalMode: finalMode,
            totalPaidAmt: totalPaidAmt,
            crAmount: crDr.crAmount,
            drAmount: crDr.drAmount
        };

        setPayValidationError('');
        if (crDr.crAmount > 0 || crDr.drAmount > 0) {
            openPayPhoneDialog(payload);
            return;
        }
        executePaymentOrderSave(payload);
    };

    document.addEventListener('keydown', function(e) {
        if (e.key === 'Escape') {
            if (typeof window.closeJobSearchSuggestions === 'function' && window.closeJobSearchSuggestions()) return;
            if (closeAllEosSelects()) return;
            var phoneDlg = document.getElementById('payCustomerPhoneDialog');
            if (phoneDlg && phoneDlg.classList.contains('open')) {
                closePayPhoneDialog();
                return;
            }
            var dupModal = document.getElementById('ajdDuplicateDialog');
            if (dupModal && dupModal.classList.contains('open')) {
                closeAjdDuplicateDialog();
                return;
            }
            var payModal = document.getElementById('jobPaymentModal');
            if (payModal && payModal.classList.contains('open')) {
                toggleJobPaymentModal(false);
                return;
            }
            var panel = document.getElementById('createJobOrderPanel');
            if (panel && panel.classList.contains('open')) {
                toggleJobOrderForm(false);
                return;
            }
            var ajdPanel = document.getElementById('addJobDetailsPanel');
            if (ajdPanel && ajdPanel.classList.contains('open')) {
                toggleAddJobDetailsModal(false);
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
    var CONFIG_BASE_URL = "${createLink(controller: 'configuration', action: 'index')}";
    var currentBizKey = '';
    var currentJobCfg = null;

    var bizCarousel = document.getElementById('businessTypeSelector');
    var bizPrevBtn = document.getElementById('bizPrevBtn');
    var bizNextBtn = document.getElementById('bizNextBtn');
    var bizSearchInput = document.getElementById('bizTypeSearchInput');
    var bizSearchClear = document.getElementById('bizTypeSearchClear');
    var bizTypeEmptyMsg = document.getElementById('bizTypeEmptyMsg');

    var jobCarousel = document.getElementById('jobNameSelector');
    var jobPrevBtn = document.getElementById('jobPrevBtn');
    var jobNextBtn = document.getElementById('jobNextBtn');
    var jobSearchInput = document.getElementById('jobNameSearchInput');
    var jobSearchClear = document.getElementById('jobNameSearchClear');
    var jobNameEmptyMsg = document.getElementById('jobNameEmptyMsg');

    var partyCarousel = document.getElementById('partyNameSelector');
    var partyPrevBtn = document.getElementById('partyPrevBtn');
    var partyNextBtn = document.getElementById('partyNextBtn');
    var partyNameEmptyMsg = document.getElementById('partyNameEmptyMsg');
    var JO_STORE_NAME = '${(storeName ?: "Our Store")?.encodeAsJavaScript()}';

    function updatePartyCarouselArrows() {
        updateCarouselArrows(partyCarousel, partyPrevBtn, partyNextBtn);
    }

    function updateCarouselArrows(carouselEl, prevBtn, nextBtn) {
        if (!carouselEl) return;
        if (carouselEl.clientWidth <= 0) {
            if (prevBtn) prevBtn.disabled = true;
            if (nextBtn) nextBtn.disabled = false;
            return;
        }
        var maxScroll = Math.max(0, carouselEl.scrollWidth - carouselEl.clientWidth);
        if (prevBtn) prevBtn.disabled = carouselEl.scrollLeft <= 2;
        if (nextBtn) nextBtn.disabled = (maxScroll <= 2) || (carouselEl.scrollLeft >= maxScroll - 2);
    }

    function updateBizCarouselArrows() {
        updateCarouselArrows(bizCarousel, bizPrevBtn, bizNextBtn);
    }

    function updateJobCarouselArrows() {
        updateCarouselArrows(jobCarousel, jobPrevBtn, jobNextBtn);
    }

    function refreshAllModalCarouselArrows() {
        updateBizCarouselArrows();
        updateJobCarouselArrows();
        updatePartyCarouselArrows();
    }

    function scrollCarousel(carouselEl, direction, updateFn) {
        if (!carouselEl) return;
        var maxScroll = Math.max(0, carouselEl.scrollWidth - carouselEl.clientWidth);
        var step = Math.max(220, Math.round(carouselEl.clientWidth * 0.65));
        var targetLeft = Math.max(0, Math.min(maxScroll, carouselEl.scrollLeft + (direction * step)));
        if (typeof carouselEl.scrollTo === 'function') {
            carouselEl.scrollTo({ left: targetLeft, behavior: 'smooth' });
        } else {
            carouselEl.scrollLeft = targetLeft;
        }
        setTimeout(updateFn, 340);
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

    function roundMoney(v) {
        return Math.round((Number(v || 0) + Number.EPSILON) * 100) / 100;
    }

    function fmtRupee(v) {
        return '\u20B9' + roundMoney(v).toFixed(2);
    }

    function selectFetchedPartyCard(partyName, routingType) {
        if (!partyCarousel) return;
        var extra = partyCarousel.querySelector('.jo-dynamic-party-card');
        if (extra) extra.remove();

        var targetName = (partyName || '').trim();
        if (!targetName) {
            targetName = (routingType === 'OUTSOURCE') ? '' : JO_STORE_NAME;
        }
        var cards = partyCarousel.querySelectorAll('.biz-type-card');
        var matchedCard = null;
        var lowTarget = targetName.toLowerCase();
        for (var i = 0; i < cards.length; i++) {
            var pName = (cards[i].getAttribute('data-party-name') || '').trim();
            var isMatch = !!lowTarget && pName.toLowerCase() === lowTarget;
            cards[i].classList.toggle('active', isMatch);
            if (isMatch && !matchedCard) matchedCard = cards[i];
        }

        if (!matchedCard && targetName) {
            var dynCard = document.createElement('button');
            dynCard.type = 'button';
            dynCard.tabIndex = -1;
            dynCard.className = 'biz-type-card active jo-dynamic-party-card';
            dynCard.setAttribute('data-party-name', targetName);
            var icWrap = document.createElement('span');
            icWrap.className = 'biz-type-icon';
            var ic = document.createElement('i');
            ic.className = (routingType === 'OUTSOURCE') ? 'bi bi-building' : 'bi bi-shop';
            icWrap.appendChild(ic);
            var meta = document.createElement('span');
            meta.className = 'biz-type-meta';
            var st = document.createElement('strong');
            st.textContent = targetName;
            var sp = document.createElement('span');
            sp.textContent = (routingType === 'OUTSOURCE') ? 'Outsource' : 'Insource';
            meta.appendChild(st);
            meta.appendChild(sp);
            dynCard.appendChild(icWrap);
            dynCard.appendChild(meta);
            partyCarousel.insertBefore(dynCard, partyNameEmptyMsg);
            matchedCard = dynCard;
        }

        var totalCards = partyCarousel.querySelectorAll('.biz-type-card').length;
        if (partyNameEmptyMsg) {
            partyNameEmptyMsg.style.display = totalCards === 0 ? 'block' : 'none';
        }
        if (matchedCard && typeof matchedCard.scrollIntoView === 'function') {
            matchedCard.scrollIntoView({ behavior: 'smooth', block: 'nearest', inline: 'center' });
        }
        setTimeout(updatePartyCarouselArrows, 180);
    }

    function recalculateJobOrderSummary() {
        var partyValEl = document.getElementById('joPartyChargesVal');
        var svcValEl = document.getElementById('joServiceChargeVal');
        var unitValEl = document.getElementById('joUnitAmountVal');
        var qtyInp = document.getElementById('joQtyInput');
        var svcTotalEl = document.getElementById('joServiceChargesVal');
        var discInp = document.getElementById('joDiscountInput');
        var taxableEl = document.getElementById('joTaxableAmtVal');
        var cgstLbl = document.getElementById('joCgstLabel');
        var sgstLbl = document.getElementById('joSgstLabel');
        var igstLbl = document.getElementById('joIgstLabel');
        var cessLbl = document.getElementById('joCessLabel');
        var cgstValEl = document.getElementById('joCgstVal');
        var sgstValEl = document.getElementById('joSgstVal');
        var igstValEl = document.getElementById('joIgstVal');
        var cessValEl = document.getElementById('joCessVal');
        var extraTaxesWrap = document.getElementById('joExtraTaxesWrap');
        var totalTaxEl = document.getElementById('joTotalTaxVal');
        var grandTotalEl = document.getElementById('joGrandTotalVal');

        var job = currentJobCfg || {};
        var isOut = (job.routingType || 'INSOURCE').toUpperCase() === 'OUTSOURCE';
        var partyCharge = isOut ? roundMoney(job.partyCharge || 0) : 0;
        var serviceCharge = roundMoney(job.serviceCharge !== undefined ? job.serviceCharge : (job.price || 0));
        var unitAmount = roundMoney(partyCharge + serviceCharge);

        var qty = parseInt(qtyInp ? qtyInp.value : '1', 10);
        if (isNaN(qty) || qty < 1) qty = 1;

        var serviceChargesTotal = roundMoney(unitAmount * qty);
        var discountPct = parseFloat(discInp ? discInp.value : '0');
        if (isNaN(discountPct) || discountPct < 0) discountPct = 0;
        if (discountPct > 100) discountPct = 100;
        var discountAmt = roundMoney(serviceChargesTotal * discountPct / 100);
        if (discountAmt > serviceChargesTotal) discountAmt = serviceChargesTotal;

        var taxableAmt = roundMoney(Math.max(0, serviceChargesTotal - discountAmt));

        if (partyValEl) partyValEl.value = fmtRupee(partyCharge);
        if (svcValEl) svcValEl.value = fmtRupee(serviceCharge);
        if (unitValEl) unitValEl.value = fmtRupee(unitAmount);
        if (svcTotalEl) svcTotalEl.value = fmtRupee(serviceChargesTotal);
        if (taxableEl) taxableEl.value = fmtRupee(taxableAmt);

        var gstOn = !!job.gstApplied;
        var normalTaxes = Array.isArray(job.normalTaxes) ? job.normalTaxes : [];
        var showGst = gstOn && (normalTaxes.length === 0 || Number(job.sgstPercent || 0) > 0 || Number(job.cgstPercent || 0) > 0 || Number(job.igstPercent || 0) > 0);

        var cgstPct = showGst ? Math.max(0, Number(job.cgstPercent || 0)) : 0;
        var sgstPct = showGst ? Math.max(0, Number(job.sgstPercent || 0)) : 0;
        var igstPct = showGst ? Math.max(0, Number(job.igstPercent || 0)) : 0;

        var cgstAmt = gstOn ? roundMoney(taxableAmt * cgstPct / 100) : 0;
        var sgstAmt = gstOn ? roundMoney(taxableAmt * sgstPct / 100) : 0;
        var igstAmt = gstOn ? roundMoney(taxableAmt * igstPct / 100) : 0;

        var cessPct = 0;
        var cessAmt = 0;
        var otherNormals = [];
        for (var n = 0; n < normalTaxes.length; n++) {
            var nt = normalTaxes[n];
            var nPct = gstOn ? Math.max(0, Number(nt.taxPercent || 0)) : 0;
            var nAmt = gstOn ? roundMoney(taxableAmt * nPct / 100) : 0;
            if ((nt.name || '').toLowerCase().indexOf('cess') !== -1) {
                cessPct += nPct;
                cessAmt = roundMoney(cessAmt + nAmt);
            } else {
                otherNormals.push({ name: nt.name || 'Tax', pct: nPct, amt: nAmt });
            }
        }

        if (cgstLbl) cgstLbl.textContent = cgstPct > 0 ? ('CGST (' + cgstPct + '%)') : 'CGST';
        if (sgstLbl) sgstLbl.textContent = sgstPct > 0 ? ('SGST (' + sgstPct + '%)') : 'SGST';
        if (igstLbl) igstLbl.textContent = igstPct > 0 ? ('IGST (' + igstPct + '%)') : 'IGST';
        if (cessLbl) cessLbl.textContent = cessPct > 0 ? ('Cess (' + cessPct + '%)') : 'Cess';
        if (cgstValEl) cgstValEl.textContent = fmtRupee(cgstAmt);
        if (sgstValEl) sgstValEl.textContent = fmtRupee(sgstAmt);
        if (igstValEl) igstValEl.textContent = fmtRupee(igstAmt);
        if (cessValEl) cessValEl.textContent = fmtRupee(cessAmt);

        var extraTaxSum = 0;
        if (extraTaxesWrap) {
            extraTaxesWrap.innerHTML = '';
            for (var e = 0; e < otherNormals.length; e++) {
                var row = document.createElement('div');
                row.className = 'jo-tax-row';
                var lbl = document.createElement('span');
                lbl.textContent = otherNormals[e].pct > 0 ? (otherNormals[e].name + ' (' + otherNormals[e].pct + '%)') : otherNormals[e].name;
                var val = document.createElement('span');
                val.className = 'jo-tax-amt';
                val.textContent = fmtRupee(otherNormals[e].amt);
                row.appendChild(lbl);
                row.appendChild(val);
                extraTaxesWrap.appendChild(row);
                extraTaxSum = roundMoney(extraTaxSum + otherNormals[e].amt);
            }
        }

        var totalTax = roundMoney(cgstAmt + sgstAmt + igstAmt + cessAmt + extraTaxSum);
        var grandTotal = roundMoney(taxableAmt + totalTax);

        var taxBreakdown = [];
        if (gstOn) {
            if (cgstPct > 0 || cgstAmt > 0) taxBreakdown.push({ label: 'CGST (' + cgstPct + '%)', amount: cgstAmt });
            if (sgstPct > 0 || sgstAmt > 0) taxBreakdown.push({ label: 'SGST (' + sgstPct + '%)', amount: sgstAmt });
            if (igstPct > 0 || igstAmt > 0) taxBreakdown.push({ label: 'IGST (' + igstPct + '%)', amount: igstAmt });
            if (cessPct > 0 || cessAmt > 0) taxBreakdown.push({ label: 'Cess (' + cessPct + '%)', amount: cessAmt });
            for (var ob = 0; ob < otherNormals.length; ob++) {
                if (otherNormals[ob].pct > 0 || otherNormals[ob].amt > 0) {
                    taxBreakdown.push({ label: otherNormals[ob].name + ' (' + otherNormals[ob].pct + '%)', amount: otherNormals[ob].amt });
                }
            }
        }

        lastCalculatedSummary = {
            partyCharge: partyCharge,
            serviceCharge: serviceCharge,
            unitAmount: unitAmount,
            qty: qty,
            serviceChargesTotal: serviceChargesTotal,
            discountPct: discountPct,
            discountAmt: discountAmt,
            taxableAmt: taxableAmt,
            totalTax: totalTax,
            taxBreakdown: taxBreakdown,
            grandTotal: grandTotal
        };

        if (totalTaxEl) totalTaxEl.textContent = fmtRupee(totalTax);
        if (grandTotalEl) grandTotalEl.textContent = fmtRupee(grandTotal);
    }

    function applyJobSummaryFields(jobCfg) {
        var qtyInp = document.getElementById('joQtyInput');
        var discInp = document.getElementById('joDiscountInput');
        if (qtyInp && (!qtyInp.value || parseInt(qtyInp.value, 10) < 1)) qtyInp.value = '1';
        if (discInp && discInp.value === '') discInp.value = '0.00';

        var rMode = ((jobCfg && jobCfg.routingType) || 'INSOURCE').toUpperCase();
        var srcBadge = document.getElementById('joSourceTypeDisplay');
        if (srcBadge) {
            srcBadge.textContent = (rMode === 'OUTSOURCE') ? 'Outsource' : 'Insource';
            srcBadge.classList.toggle('is-outsource', rMode === 'OUTSOURCE');
            srcBadge.classList.toggle('is-insource', rMode !== 'OUTSOURCE');
        }
        selectFetchedPartyCard(jobCfg ? jobCfg.partyName : '', rMode);
        recalculateJobOrderSummary();
    }

    var joQtyInpEl = document.getElementById('joQtyInput');
    var joDiscInpEl = document.getElementById('joDiscountInput');
    if (joQtyInpEl) joQtyInpEl.addEventListener('input', recalculateJobOrderSummary);
    if (joDiscInpEl) joDiscInpEl.addEventListener('input', recalculateJobOrderSummary);

    window.selectJobName = function(jobId) {
        var cfg = BUSINESS_CONFIG[currentBizKey];
        if (!cfg || !cfg.jobNames || cfg.jobNames.length === 0) return;

        var matched = null;
        for (var i = 0; i < cfg.jobNames.length; i++) {
            if (String(cfg.jobNames[i].id) === String(jobId)) {
                matched = cfg.jobNames[i];
                break;
            }
        }
        if (!matched) matched = cfg.jobNames[0];
        currentJobCfg = matched;

        var jobIdInput = document.getElementById('jobNameIdInput');
        var svcInput = document.getElementById('serviceNameInput');
        if (jobIdInput) jobIdInput.value = matched.id;
        if (svcInput) svcInput.value = matched.name;

        if (jobCarousel) {
            var jCards = jobCarousel.querySelectorAll('.biz-type-card');
            for (var j = 0; j < jCards.length; j++) {
                var isAct = jCards[j].getAttribute('data-job-id') === String(matched.id);
                jCards[j].classList.toggle('active', isAct);
                if (isAct && typeof jCards[j].scrollIntoView === 'function') {
                    jCards[j].scrollIntoView({ behavior: 'smooth', block: 'nearest', inline: 'center' });
                }
            }
            setTimeout(updateJobCarouselArrows, 320);
        }

        applyJobSummaryFields(matched);
    };

    function renderJobNameCarousel(cfg) {
        if (!jobCarousel) return;
        var oldCards = jobCarousel.querySelectorAll('.biz-type-card');
        for (var c = 0; c < oldCards.length; c++) {
            oldCards[c].remove();
        }
        if (jobSearchInput) jobSearchInput.value = '';
        if (jobSearchClear) jobSearchClear.classList.remove('show');

        var jobs = (cfg && cfg.jobNames) ? cfg.jobNames : [];
        var noJobsNotice = document.getElementById('noJobNamesNotice');
        var orderWrap = document.getElementById('orderDetailsWrap');
        var submitBtn = document.getElementById('submitJobOrderBtn');
        var cfgLink = document.getElementById('configureJobNamesLink');

        if (cfgLink && cfg && cfg.id) {
            cfgLink.href = CONFIG_BASE_URL + '?bizId=' + encodeURIComponent(cfg.id);
        }

        if (jobs.length === 0) {
            currentJobCfg = null;
            var jIdInput = document.getElementById('jobNameIdInput');
            var sInput = document.getElementById('serviceNameInput');
            if (jIdInput) jIdInput.value = '';
            if (sInput) sInput.value = '';

            if (jobNameEmptyMsg) {
                jobNameEmptyMsg.textContent = 'No job name added';
                jobNameEmptyMsg.style.display = 'block';
            }
            if (noJobsNotice) noJobsNotice.style.display = '';
            if (orderWrap) orderWrap.style.display = 'none';
            if (submitBtn) submitBtn.disabled = true;
            updateJobCarouselArrows();
            return;
        }

        if (jobNameEmptyMsg) {
            jobNameEmptyMsg.textContent = 'No matching job name';
            jobNameEmptyMsg.style.display = 'none';
        }
        if (noJobsNotice) noJobsNotice.style.display = 'none';
        if (orderWrap) orderWrap.style.display = '';
        if (submitBtn) submitBtn.disabled = false;

        for (var i = 0; i < jobs.length; i++) {
            (function(jn, isFirst) {
                var btn = document.createElement('button');
                btn.type = 'button';
                btn.className = 'biz-type-card' + (isFirst ? ' active' : '');
                btn.setAttribute('data-job-id', String(jn.id));
                btn.setAttribute('data-label', jn.name || '');

                var icSpan = document.createElement('span');
                icSpan.className = 'biz-type-icon';
                var ic = document.createElement('i');
                ic.className = 'bi bi-file-earmark-text';
                icSpan.appendChild(ic);

                var meta = document.createElement('span');
                meta.className = 'biz-type-meta';
                var st = document.createElement('strong');
                st.textContent = jn.name || '';
                var unitP = Number(jn.partyCharge || 0) + Number(jn.serviceCharge !== undefined ? jn.serviceCharge : (jn.price || 0));
                var sp = document.createElement('span');
                sp.textContent = '\u20B9' + unitP.toFixed(2);
                meta.appendChild(st);
                meta.appendChild(sp);

                btn.appendChild(icSpan);
                btn.appendChild(meta);
                btn.addEventListener('click', function() {
                    selectJobName(jn.id);
                });
                jobCarousel.insertBefore(btn, jobNameEmptyMsg);
            })(jobs[i], i === 0);
        }

        jobCarousel.scrollLeft = 0;
        updateJobCarouselArrows();
        selectJobName(jobs[0].id);
    }

    window.selectBusinessType = function(bizKey) {
        var firstKey = Object.keys(BUSINESS_CONFIG)[0] || '';
        var cfg = BUSINESS_CONFIG[bizKey] || BUSINESS_CONFIG[firstKey];
        if (!cfg) return;
        if (!BUSINESS_CONFIG[bizKey]) bizKey = firstKey;
        currentBizKey = bizKey;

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
        setTimeout(updateBizCarouselArrows, 320);

        renderJobNameCarousel(cfg);
    };

    var enhanceTargets = document.querySelectorAll('.eos-enhance-select');
    for (var s = 0; s < enhanceTargets.length; s++) {
        initEosSelect(enhanceTargets[s]);
    }
    selectBusinessType('${defaultBusinessType ?: ""}');

    function filterCarouselCards(carouselEl, searchEl, clearBtnEl, emptyMsgEl, emptyDefaultText) {
        if (!carouselEl) return;
        var query = searchEl ? searchEl.value : '';
        var hasQuery = !!(query && query.trim().length > 0);
        if (clearBtnEl) clearBtnEl.classList.toggle('show', hasQuery);

        var cards = carouselEl.querySelectorAll('.biz-type-card');
        var visible = 0;
        for (var i = 0; i < cards.length; i++) {
            var card = cards[i];
            var label = card.getAttribute('data-label') || '';
            var alias = card.getAttribute('data-search-alias') || '';
            var match = matchesBusinessStartPrefix(label, alias, query);
            card.classList.toggle('is-hidden', !match);
            if (match) visible++;
        }
        if (emptyMsgEl) {
            if (cards.length === 0) {
                emptyMsgEl.textContent = emptyDefaultText;
                emptyMsgEl.style.display = 'block';
            } else {
                emptyMsgEl.textContent = cards.length === 0 ? emptyDefaultText : 'No matching item';
                emptyMsgEl.style.display = visible === 0 ? 'block' : 'none';
            }
        }
        carouselEl.scrollLeft = 0;
    }

    function filterBusinessCards() {
        filterCarouselCards(bizCarousel, bizSearchInput, bizSearchClear, bizTypeEmptyMsg, 'No business type added');
        updateBizCarouselArrows();
    }

    function filterJobNameCards() {
        filterCarouselCards(jobCarousel, jobSearchInput, jobSearchClear, jobNameEmptyMsg, 'No job name added');
        updateJobCarouselArrows();
    }

    if (bizPrevBtn && bizCarousel) {
        bizPrevBtn.addEventListener('click', function(e) {
            e.preventDefault();
            e.stopPropagation();
            scrollCarousel(bizCarousel, -1, updateBizCarouselArrows);
        });
    }
    if (bizNextBtn && bizCarousel) {
        bizNextBtn.addEventListener('click', function(e) {
            e.preventDefault();
            e.stopPropagation();
            scrollCarousel(bizCarousel, 1, updateBizCarouselArrows);
        });
    }
    if (bizCarousel) {
        bizCarousel.addEventListener('scroll', updateBizCarouselArrows);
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

    if (jobPrevBtn && jobCarousel) {
        jobPrevBtn.addEventListener('click', function(e) {
            e.preventDefault();
            e.stopPropagation();
            scrollCarousel(jobCarousel, -1, updateJobCarouselArrows);
        });
    }
    if (jobNextBtn && jobCarousel) {
        jobNextBtn.addEventListener('click', function(e) {
            e.preventDefault();
            e.stopPropagation();
            scrollCarousel(jobCarousel, 1, updateJobCarouselArrows);
        });
    }
    if (jobCarousel) {
        jobCarousel.addEventListener('scroll', updateJobCarouselArrows);
    }
    if (jobSearchInput) {
        jobSearchInput.addEventListener('input', filterJobNameCards);
    }
    if (jobSearchClear && jobSearchInput) {
        jobSearchClear.addEventListener('click', function() {
            jobSearchInput.value = '';
            filterJobNameCards();
            jobSearchInput.focus();
        });
    }
    if (partyPrevBtn && partyCarousel) {
        partyPrevBtn.addEventListener('click', function(e) {
            e.preventDefault();
            e.stopPropagation();
            scrollCarousel(partyCarousel, -1, updatePartyCarouselArrows);
        });
    }
    if (partyNextBtn && partyCarousel) {
        partyNextBtn.addEventListener('click', function(e) {
            e.preventDefault();
            e.stopPropagation();
            scrollCarousel(partyCarousel, 1, updatePartyCarouselArrows);
        });
    }
    if (partyCarousel) {
        partyCarousel.addEventListener('scroll', updatePartyCarouselArrows);
    }
    window.addEventListener('resize', refreshAllModalCarouselArrows);
    refreshAllModalCarouselArrows();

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
    var clearFiltersBtn = document.getElementById('clearJobFiltersBtn');
    function toggleJobOrderCard(triggerBtn) {
        if (!triggerBtn) return;
        var card = triggerBtn.closest('.jo-order-card');
        if (!card) return;
        var willExpand = !card.classList.contains('is-expanded');
        card.classList.toggle('is-expanded', willExpand);
        triggerBtn.setAttribute('aria-expanded', willExpand ? 'true' : 'false');
    }

    var jobCountBadge = document.getElementById('jobCountBadge');
    var jobRows = document.querySelectorAll('#jobsTableWrap .jo-order-card');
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

        var map = {};
        for (var r = 0; r < jobRows.length; r++) {
            var row = jobRows[r];
            var rowStatus = (row.getAttribute('data-status') || '').toUpperCase();
            if (rowStatus !== 'PENDING' && rowStatus !== 'IN_PROGRESS' && rowStatus !== 'PAYMENT_PENDING' && rowStatus !== 'PAYMENT_IN_PROGRESS' && rowStatus !== 'COMPLETED') continue;
            if (statusFilter !== 'ALL' && rowStatus !== statusFilter) continue;

            var rowBiz = row.getAttribute('data-business') || 'E_SEVAI';
            var rowBizList = rowBiz.split(',');
            var rowService = row.getAttribute('data-service') || '';
            if (bizType !== 'ALL' && rowBizList.indexOf(bizType) === -1) continue;

            var jobNo = row.getAttribute('data-job-number') || '';
            var customer = row.getAttribute('data-customer') || '';
            var mobile = row.getAttribute('data-mobile') || '';
            var bizLabel = row.getAttribute('data-business-label') || '';
            var paperSize = row.getAttribute('data-paper-size') || '';

            var fields = [
                { kind: 'Customer', value: customer, sub: (jobNo ? jobNo + ' • ' : '') + rowService },
                { kind: 'Job No', value: jobNo, sub: (customer ? customer + ' • ' : '') + rowService },
                { kind: 'Mobile', value: mobile, sub: customer + (jobNo ? ' • ' + jobNo : '') },
                { kind: 'Sheet', value: paperSize, sub: rowService }
            ];
            var svcParts = rowService ? rowService.split(/\s*,\s*/) : [];
            for (var sp = 0; sp < svcParts.length; sp++) {
                if (svcParts[sp]) {
                    fields.push({ kind: 'Service', value: svcParts[sp], sub: (jobNo ? jobNo + ' • ' : '') + customer });
                }
            }
            var bizParts = bizLabel ? bizLabel.split(/\s*,\s*/) : [];
            for (var bp = 0; bp < bizParts.length; bp++) {
                if (bizParts[bp]) {
                    fields.push({ kind: 'Type', value: bizParts[bp], sub: 'Business Type' });
                }
            }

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
                        txnNumbers: [],
                        statuses: { PENDING: 0, IN_PROGRESS: 0, PAYMENT_PENDING: 0, PAYMENT_IN_PROGRESS: 0, COMPLETED: 0 }
                    };
                }
                if (jobNo && map[key].txnNumbers.indexOf(jobNo) === -1) {
                    map[key].txnNumbers.push(jobNo);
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

    function selectJobSuggestion(value, item) {
        if (!searchInput) return;
        searchInput.value = value;
        closeJobSearchSuggestions();
        applyJobFilters();
        var targetTxns = (item && Array.isArray(item.txnNumbers)) ? item.txnNumbers : null;
        var firstOpened = null;
        for (var r = 0; r < jobRows.length; r++) {
            var row = jobRows[r];
            if (row.style.display === 'none') continue;
            var rowTxn = row.getAttribute('data-job-number') || '';
            if (targetTxns && targetTxns.length > 0 && targetTxns.indexOf(rowTxn) === -1) continue;
            row.classList.add('is-expanded');
            var trig = row.querySelector('.jo-order-summary');
            if (trig) trig.setAttribute('aria-expanded', 'true');
            if (!firstOpened) firstOpened = row;
        }
        if (firstOpened && typeof firstOpened.scrollIntoView === 'function') {
            firstOpened.scrollIntoView({ behavior: 'smooth', block: 'nearest' });
        }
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
        if (typeof closeDateRangeMenu === 'function') closeDateRangeMenu();
        if (typeof window.closeNotifMenu === 'function') window.closeNotifMenu();
        if (typeof window.closeProfileMenu === 'function') window.closeProfileMenu();

        var statusFilter = statusSelect ? statusSelect.value : 'ALL';
        var scopeLabel = statusFilter === 'PENDING'
            ? 'Pending Data'
            : (statusFilter === 'PAYMENT_PENDING'
                ? 'Payment Pending Data'
                : (statusFilter === 'COMPLETED' ? 'Completed Data' : 'Pending / Payment Pending / Completed'));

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
                { key: 'PAYMENT_PENDING', label: 'Payment Pending', cls: 'payment_pending' },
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
                        selectJobSuggestion(item.value, item);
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

    var TODAY_DATE_STR = '${todayDateStr ?: ""}';
    var HAS_DATE_FILTER_SELECTED = ${hasDateFilterSelected ? 'true' : 'false'};
    var JOB_ORDER_INDEX_URL = '${createLink(controller: "jobOrder", action: "index")}';
    var dateRangeWrapEl = document.getElementById('jobDateRangeWrap');
    var dateRangeBtnEl = document.getElementById('jobDateRangeFilterBtn');
    var fromDateInput = document.getElementById('jobFromDateFilter');
    var toDateInput = document.getElementById('jobToDateFilter');
    var dateRangeErrorEl = document.getElementById('jobDateRangeError');

    function setDateRangeError(msg) {
        if (!dateRangeErrorEl) return;
        if (msg) {
            dateRangeErrorEl.textContent = msg;
            dateRangeErrorEl.classList.add('show');
        } else {
            dateRangeErrorEl.textContent = '';
            dateRangeErrorEl.classList.remove('show');
        }
    }

    function formatIsoLocal(dt) {
        var y = dt.getFullYear();
        var m = String(dt.getMonth() + 1).padStart(2, '0');
        var d = String(dt.getDate()).padStart(2, '0');
        return y + '-' + m + '-' + d;
    }

    function parseIsoLocalDate(isoStr) {
        if (!/^\d{4}-\d{2}-\d{2}$/.test(isoStr || '')) return null;
        var p = isoStr.split('-');
        var yr = parseInt(p[0], 10);
        var mo = parseInt(p[1], 10) - 1;
        var dy = parseInt(p[2], 10);
        var dt = new Date(yr, mo, dy);
        if (dt.getFullYear() !== yr || dt.getMonth() !== mo || dt.getDate() !== dy) return null;
        return dt;
    }

    function validateDateRangeValues(fVal, tVal) {
        if (!fVal || !tVal) {
            return 'Please select both From Date and To Date.';
        }
        if (!parseIsoLocalDate(fVal) || !parseIsoLocalDate(tVal)) {
            return 'Please enter valid From Date and To Date.';
        }
        if (TODAY_DATE_STR && fVal > TODAY_DATE_STR) {
            return 'From Date cannot be greater than current date.';
        }
        if (TODAY_DATE_STR && tVal > TODAY_DATE_STR) {
            return 'To Date cannot be greater than current date.';
        }
        if (fVal > tVal) {
            return 'From Date cannot be greater than To Date.';
        }
        return '';
    }

    function syncDatePickerBounds() {
        var fVal = fromDateInput ? fromDateInput.value : '';
        var tVal = toDateInput ? toDateInput.value : '';
        if (fromDateInput) {
            fromDateInput.max = (tVal && TODAY_DATE_STR && tVal <= TODAY_DATE_STR) ? tVal : TODAY_DATE_STR;
        }
        if (toDateInput) {
            toDateInput.min = (fVal && (!TODAY_DATE_STR || fVal <= TODAY_DATE_STR)) ? fVal : '';
            toDateInput.max = TODAY_DATE_STR;
        }
        if (fVal || tVal) {
            setDateRangeError(validateDateRangeValues(fVal, tVal));
        } else {
            setDateRangeError('');
        }
    }

    if (fromDateInput) {
        fromDateInput.addEventListener('input', syncDatePickerBounds);
        fromDateInput.addEventListener('change', syncDatePickerBounds);
    }
    if (toDateInput) {
        toDateInput.addEventListener('input', syncDatePickerBounds);
        toDateInput.addEventListener('change', syncDatePickerBounds);
    }
    syncDatePickerBounds();

    function closeDateRangeMenu() {
        if (dateRangeWrapEl) dateRangeWrapEl.classList.remove('open');
        if (dateRangeBtnEl) dateRangeBtnEl.setAttribute('aria-expanded', 'false');
    }

    function toggleDateRangeMenu(e) {
        if (e) e.stopPropagation();
        if (!dateRangeWrapEl) return;
        closeAllEosSelects();
        if (typeof window.closeJobSearchSuggestions === 'function') window.closeJobSearchSuggestions();
        var willOpen = !dateRangeWrapEl.classList.contains('open');
        if (willOpen) syncDatePickerBounds();
        dateRangeWrapEl.classList.toggle('open', willOpen);
        if (dateRangeBtnEl) dateRangeBtnEl.setAttribute('aria-expanded', willOpen ? 'true' : 'false');
    }

    function resetJobDateRangeToToday() {
        window.location.href = JOB_ORDER_INDEX_URL;
    }

    function clearDateRangeFilter() {
        if (fromDateInput) fromDateInput.value = TODAY_DATE_STR;
        if (toDateInput) toDateInput.value = TODAY_DATE_STR;
        if (fromDateInput) fromDateInput.max = TODAY_DATE_STR;
        if (toDateInput) {
            toDateInput.min = '';
            toDateInput.max = TODAY_DATE_STR;
        }
        setDateRangeError('');
        if (HAS_DATE_FILTER_SELECTED) {
            resetJobDateRangeToToday();
        }
    }

    function applyDatePreset(presetKey) {
        var base = parseIsoLocalDate(TODAY_DATE_STR) || new Date();
        var fDt = new Date(base.getTime());
        var tDt = new Date(base.getTime());
        if (presetKey === 'yesterday') {
            fDt.setDate(fDt.getDate() - 1);
            tDt.setDate(tDt.getDate() - 1);
        } else if (presetKey === 'last7') {
            fDt.setDate(fDt.getDate() - 6);
        } else if (presetKey === 'last30') {
            fDt.setDate(fDt.getDate() - 29);
        } else if (presetKey === 'month') {
            fDt = new Date(base.getFullYear(), base.getMonth(), 1);
        } else {
            resetJobDateRangeToToday();
            return;
        }
        if (fromDateInput) fromDateInput.value = formatIsoLocal(fDt);
        if (toDateInput) toDateInput.value = formatIsoLocal(tDt);
        syncDatePickerBounds();
        navigateWithDateRange();
    }

    function navigateWithDateRange() {
        var fVal = fromDateInput ? (fromDateInput.value || '').trim() : '';
        var tVal = toDateInput ? (toDateInput.value || '').trim() : '';
        var errMsg = validateDateRangeValues(fVal, tVal);
        if (errMsg) {
            setDateRangeError(errMsg);
            return;
        }
        setDateRangeError('');
        var qs = [];
        qs.push('fromDate=' + encodeURIComponent(fVal));
        qs.push('toDate=' + encodeURIComponent(tVal));
        var bizVal = businessSelect ? businessSelect.value : 'ALL';
        var stVal = statusSelect ? statusSelect.value : 'ALL';
        var qVal = searchInput ? searchInput.value.trim() : '';
        if (bizVal && bizVal !== 'ALL') qs.push('biz=' + encodeURIComponent(bizVal));
        if (stVal && stVal !== 'ALL') qs.push('status=' + encodeURIComponent(stVal));
        if (qVal) qs.push('q=' + encodeURIComponent(qVal));
        window.location.href = JOB_ORDER_INDEX_URL + (qs.length ? ('?' + qs.join('&')) : '');
    }

    document.addEventListener('click', function(e) {
        if (dateRangeWrapEl && !dateRangeWrapEl.contains(e.target)) {
            closeDateRangeMenu();
        }
    });
    document.addEventListener('keydown', function(e) {
        if (e.key === 'Escape') {
            closeDateRangeMenu();
        }
    });

    function applyJobFilters() {
        var bizType = businessSelect ? businessSelect.value : 'ALL';
        var status = statusSelect ? statusSelect.value : 'ALL';
        var rawQuery = searchInput ? searchInput.value : '';
        var query = rawQuery.trim().toLowerCase();
        var fVal = fromDateInput ? (fromDateInput.value || TODAY_DATE_STR) : TODAY_DATE_STR;
        var tVal = toDateInput ? (toDateInput.value || TODAY_DATE_STR) : TODAY_DATE_STR;
        var hasCustomDate = (fVal !== TODAY_DATE_STR) || (tVal !== TODAY_DATE_STR);
        var isFiltered = bizType !== 'ALL' || status !== 'ALL' || query.length > 0;

        if (jobSearchClearBtn) {
            jobSearchClearBtn.classList.toggle('show', rawQuery.length > 0);
        }
        if (clearFiltersBtn) {
            clearFiltersBtn.disabled = !(isFiltered || hasCustomDate);
        }

        var visibleCount = 0;
        var sumCompleted = 0;
        var sumPending = 0;
        var sumPaid = 0;
        var sumUnpaid = 0;
        var sumLoss = 0;
        for (var r = 0; r < jobRows.length; r++) {
            var row = jobRows[r];
            var rowBiz = row.getAttribute('data-business') || 'E_SEVAI';
            var rowBizList = rowBiz.split(',');
            var rowStatus = row.getAttribute('data-status') || '';
            var rowText = (row.textContent || '').toLowerCase();

            var matchesBiz = (bizType === 'ALL' || rowBizList.indexOf(bizType) !== -1);
            var matchesStatus = (status === 'ALL' || rowStatus === status);
            var matchesSearch = (!query || rowText.indexOf(query) !== -1);

            var showRow = matchesBiz && matchesStatus && matchesSearch;
            row.style.display = showRow ? '' : 'none';
            if (showRow) {
                visibleCount++;
                sumCompleted += parseInt(row.getAttribute('data-completed-count') || '0', 10) || 0;
                sumPending += parseInt(row.getAttribute('data-pending-count') || '0', 10) || 0;
                sumPaid += parseFloat(row.getAttribute('data-paid-amt') || '0') || 0;
                sumUnpaid += parseFloat(row.getAttribute('data-unpaid-amt') || '0') || 0;
                sumLoss += parseFloat(row.getAttribute('data-loss-amt') || '0') || 0;
            }
        }

        var statCompEl = document.getElementById('joStatCompletedCount');
        var statPendEl = document.getElementById('joStatPendingCount');
        var statPaidEl = document.getElementById('joStatPaidAmount');
        var statUnpaidEl = document.getElementById('joStatUnpaidAmount');
        var statLossEl = document.getElementById('joStatLossAmount');
        if (statCompEl) statCompEl.textContent = String(sumCompleted);
        if (statPendEl) statPendEl.textContent = String(sumPending);
        if (statPaidEl) statPaidEl.textContent = '\u20B9' + (Math.round(sumPaid * 100) / 100).toFixed(2);
        if (statUnpaidEl) statUnpaidEl.textContent = '\u20B9' + (Math.round(sumUnpaid * 100) / 100).toFixed(2);
        if (statLossEl) statLossEl.textContent = '\u20B9' + (Math.round(sumLoss * 100) / 100).toFixed(2);

        if (jobCountBadge) {
            jobCountBadge.textContent = isFiltered
                ? (visibleCount + ' / ' + jobRows.length)
                : String(jobRows.length);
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
            var fVal = fromDateInput ? (fromDateInput.value || TODAY_DATE_STR) : TODAY_DATE_STR;
            var tVal = toDateInput ? (toDateInput.value || TODAY_DATE_STR) : TODAY_DATE_STR;
            if (fVal !== TODAY_DATE_STR || tVal !== TODAY_DATE_STR) {
                resetJobDateRangeToToday();
                return;
            }
            if (businessSelect) {
                businessSelect.value = 'ALL';
                businessSelect.dispatchEvent(new Event('change', { bubbles: true }));
            }
            if (statusSelect) {
                statusSelect.value = 'ALL';
                statusSelect.dispatchEvent(new Event('change', { bubbles: true }));
            }
            if (searchInput) searchInput.value = '';
            closeJobSearchSuggestions();
            applyJobFilters();
        });
    }

    (function restoreQueryFiltersOnLoad() {
        if (typeof URLSearchParams === 'undefined') return;
        var sp = new URLSearchParams(window.location.search || '');
        var restored = false;
        var bParam = sp.get('biz');
        if (bParam && businessSelect) {
            businessSelect.value = bParam;
            businessSelect.dispatchEvent(new Event('change', { bubbles: true }));
            restored = true;
        }
        var sParam = sp.get('status');
        if (sParam && statusSelect) {
            statusSelect.value = sParam;
            statusSelect.dispatchEvent(new Event('change', { bubbles: true }));
            restored = true;
        }
        var qParam = sp.get('q');
        if (qParam && searchInput) {
            searchInput.value = qParam;
            restored = true;
        }
        applyJobFilters();
    })();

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
