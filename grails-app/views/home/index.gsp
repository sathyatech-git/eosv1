<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1"/>
    <title>EOS | e-Seva and Online Services</title>
    <link rel="icon" href="${assetPath(src: 'eos-logo.png')}" type="image/png"/>
    <link rel="preload" as="image" href="${assetPath(src: 'esevai-hero-banner.jpg')}" fetchpriority="high"/>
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
            --navy-800: #113a82;
            --blue-600: #1254c4;
            --blue-700: #0d43a3;
            --sky-bg: #eef4fc;
            --sky-soft: #dcebff;
            --orange-500: #f97316;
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

        input, button { font-family: var(--font-sans); }
        a { text-decoration: none; color: inherit; }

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
        .brand-logo {
            height: 54px;
            width: auto;
            object-fit: contain;
            flex-shrink: 0;
            transition: transform 0.3s var(--ease-fluid);
        }
        .brand:hover .brand-logo {
            transform: scale(1.03);
        }

        .header-right {
            display: flex;
            align-items: center;
            gap: 12px;
        }
        .btn-hdr-outline {
            padding: 8px 16px;
            border-radius: 10px;
            border: 1.5px solid var(--slate-200);
            background: #ffffff;
            color: var(--navy-900);
            font-size: 13px;
            font-weight: 600;
            display: inline-flex;
            align-items: center;
            gap: 6px;
            transition: all 0.2s var(--ease-fluid);
        }
        .btn-hdr-outline:hover {
            border-color: var(--blue-600);
            color: var(--blue-600);
        }
        .btn-hdr-dashboard {
            height: 42px;
            padding: 0 16px;
            border-radius: 999px;
            border: 1px solid var(--slate-200);
            background: #f8fbff;
            color: var(--navy-900);
            font-size: 13px;
            font-weight: 600;
            display: inline-flex;
            align-items: center;
            gap: 7px;
            transition: border-color 0.2s, background 0.2s, color 0.2s;
        }
        .btn-hdr-dashboard i {
            font-size: 15px;
            color: var(--blue-600);
        }
        .btn-hdr-dashboard:hover {
            border-color: #93b8f3;
            background: #ffffff;
            color: var(--blue-600);
        }
        .btn-hdr-primary {
            padding: 8.5px 16px;
            border-radius: 10px;
            background: linear-gradient(135deg, var(--blue-600), var(--navy-900));
            color: #ffffff;
            font-size: 13px;
            font-weight: 600;
            display: inline-flex;
            align-items: center;
            gap: 6px;
            box-shadow: 0 6px 14px -6px rgba(18, 84, 196, 0.55);
            transition: all 0.2s var(--ease-fluid);
        }
        .btn-hdr-primary:hover {
            transform: translateY(-1px);
            filter: brightness(1.06);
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
        .user-welcome-text {
            line-height: 1.15;
            font-size: 12px;
            text-align: left;
            min-width: 0;
        }
        .user-welcome-text span {
            display: block;
            color: var(--slate-500);
            font-size: 10.5px;
        }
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

        /* 2. App Shell (Left Sidebar + Main Content) */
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
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            box-shadow: 4px 0 18px rgba(7, 30, 73, 0.14);
        }
        .sidebar-menu {
            list-style: none;
            margin: 0;
            padding: 0 10px;
            display: flex;
            flex-direction: column;
            gap: 4px;
        }
        .sidebar-item a {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 11px 14px;
            border-radius: 11px;
            font-size: 13.5px;
            font-weight: 500;
            color: #dbeafe;
            border-left: none;
            transition: all 0.22s var(--ease-fluid);
        }
        .sidebar-item a i {
            font-size: 16.5px;
            width: 20px;
            text-align: center;
            color: #93c5fd;
            transition: transform 0.2s var(--ease-fluid), color 0.2s;
        }
        .sidebar-item a:hover {
            background: rgba(255, 255, 255, 0.1);
            color: #ffffff;
            transform: translateX(3px);
        }
        .sidebar-item a:hover i {
            color: #ffffff;
        }
        .sidebar-item a.active {
            background: linear-gradient(90deg, #1b64db 0%, #0f4ab0 100%);
            color: #ffffff;
            font-weight: 700;
            box-shadow: 0 8px 18px -6px rgba(6, 26, 62, 0.65), inset 0 1px 0 rgba(255, 255, 255, 0.24);
        }
        .sidebar-item a.active:hover {
            transform: none;
        }
        .sidebar-item a.active i {
            color: #ffffff;
        }
        .sidebar-item.is-disabled a {
            opacity: 0.92;
        }

        /* Main Canvas */
        .main-canvas {
            flex: 1;
            min-width: 0;
            padding: 20px 24px 26px;
            display: flex;
            flex-direction: column;
            gap: 20px;
        }

        /* 3. Hero Welcome Banner */
        .hero-banner {
            position: relative;
            border-radius: 18px;
            overflow: hidden;
            min-height: 238px;
            background-color: #dfecff;
            background-image: linear-gradient(95deg, #eef6ff 0%, #e4f0ff 42%, rgba(228, 240, 255, 0.88) 54%, rgba(228, 240, 255, 0.15) 75%, rgba(228, 240, 255, 0) 100%),
                              url('${assetPath(src: "esevai-hero-banner.jpg")}');
            background-size: cover;
            background-position: right center;
            border: 1px solid #c9ddf7;
            box-shadow: 0 16px 36px -14px rgba(11, 46, 107, 0.18), inset 0 1px 0 rgba(255, 255, 255, 0.85);
            padding: 28px 34px;
            display: flex;
            align-items: center;
            animation: fadeUp 0.52s var(--ease-fluid) backwards;
        }
        @keyframes fadeUp {
            from { opacity: 0; transform: translateY(14px); }
            to { opacity: 1; transform: translateY(0); }
        }
        .hero-content {
            max-width: 530px;
            width: 100%;
            position: relative;
            z-index: 2;
        }
        .hero-content h1 {
            margin: 0 0 6px 0;
            font-size: clamp(26px, 3vw, 36px);
            font-weight: 800;
            color: var(--navy-900);
            line-height: 1.12;
        }
        .hero-subtitle {
            margin: 0 0 18px 0;
            font-size: clamp(16px, 1.7vw, 20px);
            font-weight: 700;
            color: #163a75;
            line-height: 1.28;
        }
        .hero-search {
            display: flex;
            align-items: center;
            background: rgba(255, 255, 255, 0.96);
            border: 1.5px solid #cbd9ee;
            border-radius: 12px;
            padding: 4px;
            box-shadow: 0 10px 24px -10px rgba(11, 46, 107, 0.24);
            margin-bottom: 14px;
            transition: border-color 0.2s, box-shadow 0.25s var(--ease-fluid);
        }
        .hero-search:focus-within {
            border-color: var(--blue-600);
            box-shadow: 0 12px 26px -10px rgba(18, 84, 196, 0.32), 0 0 0 4px rgba(18, 84, 196, 0.12);
        }
        .hero-search i {
            color: var(--slate-500);
            font-size: 16px;
            margin: 0 10px 0 12px;
        }
        .hero-search input {
            flex: 1;
            border: none;
            outline: none;
            background: transparent;
            font-size: 14px;
            color: var(--navy-900);
            padding: 9px 4px;
            min-width: 0;
        }
        .hero-search input::placeholder {
            color: var(--slate-400);
        }
        .hero-search button {
            background: linear-gradient(135deg, #1a64db, #0e449e);
            color: #ffffff;
            border: none;
            border-radius: 9px;
            padding: 10px 24px;
            font-size: 14px;
            font-weight: 700;
            cursor: pointer;
            box-shadow: 0 6px 14px -6px rgba(14, 68, 158, 0.55);
            transition: transform 0.2s var(--ease-fluid), filter 0.2s;
        }
        .hero-search button:hover {
            filter: brightness(1.08);
            transform: translateY(-1px);
        }
        .hero-motto {
            display: flex;
            align-items: center;
            gap: 12px;
            font-size: 13.5px;
            font-weight: 700;
            color: var(--navy-900);
        }
        .hero-motto::before,
        .hero-motto::after {
            content: '';
            flex: 1;
            height: 1px;
            background: rgba(11, 46, 107, 0.28);
        }

        /* 4. Quick Services Section (6 Cards) */
        .section-top {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 12px;
            gap: 12px;
        }
        .section-title {
            display: flex;
            align-items: center;
            gap: 8px;
            margin: 0;
            font-size: 18px;
            font-weight: 800;
            color: var(--navy-900);
        }
        .section-title i {
            color: #eab308;
            font-size: 19px;
        }
        .view-all-link {
            font-size: 13px;
            font-weight: 700;
            color: var(--blue-600);
            display: inline-flex;
            align-items: center;
            gap: 4px;
        }
        .view-all-link:hover { text-decoration: underline; }

        .quick-grid {
            display: grid;
            grid-template-columns: repeat(6, 1fr);
            gap: 14px;
        }
        .quick-card {
            background: linear-gradient(180deg, #ffffff 0%, #fafcff 100%);
            border: 1px solid var(--slate-200);
            border-radius: 16px;
            padding: 20px 12px 17px;
            text-align: center;
            box-shadow: var(--shadow-card);
            cursor: pointer;
            transition: transform 0.34s var(--ease-fluid), box-shadow 0.34s var(--ease-fluid), border-color 0.25s ease;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            gap: 12px;
            position: relative;
            animation: fadeUp 0.56s var(--ease-fluid) backwards;
        }
        .quick-card:hover {
            transform: translateY(-5px);
            border-color: #93c5fd;
            box-shadow: 0 18px 34px -12px rgba(11, 46, 107, 0.22);
        }
        .quick-card:active {
            transform: translateY(-2px) scale(0.985);
        }
        .quick-card.is-hidden { display: none; }
        .quick-circle {
            width: 54px;
            height: 54px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 22px;
            color: #ffffff;
            transition: transform 0.28s var(--ease-fluid), box-shadow 0.28s var(--ease-fluid);
        }
        .quick-card:hover .quick-circle {
            transform: scale(1.08) translateY(-1px);
        }
        .qc-blue { background: linear-gradient(135deg, #2563eb, #1d4ed8); box-shadow: 0 10px 18px -6px rgba(37, 99, 235, 0.5), 0 0 0 4px rgba(37, 99, 235, 0.1); }
        .qc-green { background: linear-gradient(135deg, #22c55e, #15803d); box-shadow: 0 10px 18px -6px rgba(22, 163, 74, 0.45), 0 0 0 4px rgba(34, 197, 94, 0.12); }
        .qc-purple { background: linear-gradient(135deg, #8b5cf6, #6d28d9); box-shadow: 0 10px 18px -6px rgba(124, 58, 237, 0.48), 0 0 0 4px rgba(139, 92, 246, 0.12); }
        .qc-orange { background: linear-gradient(135deg, #fb923c, #ea580c); box-shadow: 0 10px 18px -6px rgba(234, 88, 12, 0.48), 0 0 0 4px rgba(249, 115, 22, 0.12); }
        .qc-teal { background: linear-gradient(135deg, #2dd4bf, #0d9488); box-shadow: 0 10px 18px -6px rgba(13, 148, 136, 0.45), 0 0 0 4px rgba(20, 184, 166, 0.12); }
        .qc-emerald { background: linear-gradient(135deg, #16a34a, #166534); box-shadow: 0 10px 18px -6px rgba(22, 101, 52, 0.45), 0 0 0 4px rgba(22, 163, 74, 0.12); }
        .quick-label {
            font-size: 13px;
            font-weight: 700;
            color: var(--navy-900);
            line-height: 1.3;
        }

        /* 5. Bottom 3-Column Info Row */
        .info-grid {
            display: grid;
            grid-template-columns: 1.05fr 1.05fr 0.9fr;
            gap: 16px;
        }
        .info-card {
            background: #ffffff;
            border: 1px solid var(--slate-200);
            border-radius: 16px;
            overflow: hidden;
            box-shadow: var(--shadow-card);
            display: flex;
            flex-direction: column;
            transition: box-shadow 0.32s var(--ease-fluid), border-color 0.26s ease, transform 0.32s var(--ease-fluid);
            animation: fadeUp 0.62s var(--ease-fluid) backwards;
        }
        .info-card:hover {
            border-color: #c2d7f3;
            transform: translateY(-2px);
            box-shadow: 0 16px 32px -12px rgba(11, 46, 107, 0.16);
        }
        .info-card-header {
            background: linear-gradient(90deg, #0b2e6b 0%, #1248a3 100%);
            color: #ffffff;
            padding: 11px 16px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 10px;
        }
        .info-card-header h3 {
            margin: 0;
            font-size: 14.5px;
            font-weight: 700;
            display: flex;
            align-items: center;
            gap: 8px;
        }
        .info-card-header a {
            font-size: 12px;
            font-weight: 600;
            color: #dbeafe;
        }
        .info-card-header a:hover { color: #ffffff; text-decoration: underline; }

        .info-card-body {
            padding: 10px 16px 14px;
            flex: 1;
        }
        .announce-item {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 10px;
            padding: 10px 8px;
            margin: 0 -8px;
            border-radius: 9px;
            border-bottom: 1px solid var(--slate-100);
            font-size: 13px;
            transition: background 0.2s;
        }
        .announce-item:hover { background: #f8fbff; }
        .announce-item:last-child { border-bottom: none; }
        .announce-title {
            display: flex;
            align-items: center;
            gap: 9px;
            font-weight: 600;
            color: var(--text-dark);
        }
        .announce-dot {
            width: 7px;
            height: 7px;
            border-radius: 50%;
            background: var(--blue-600);
            flex-shrink: 0;
        }
        .announce-date {
            font-size: 12px;
            color: var(--slate-500);
            white-space: nowrap;
        }

        .activity-item {
            display: flex;
            align-items: flex-start;
            gap: 11px;
            padding: 9px 8px;
            margin: 0 -8px;
            border-radius: 9px;
            border-bottom: 1px solid var(--slate-100);
            transition: background 0.2s;
        }
        .activity-item:hover { background: #f8fbff; }
        .activity-item:last-child { border-bottom: none; }
        .activity-check {
            width: 22px;
            height: 22px;
            border-radius: 50%;
            background: #16a34a;
            color: #ffffff;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            font-size: 12px;
            flex-shrink: 0;
            margin-top: 2px;
            box-shadow: 0 0 0 3px #dcfce7;
        }
        .activity-title {
            font-size: 13px;
            font-weight: 700;
            color: var(--text-dark);
        }
        .activity-meta {
            font-size: 11.5px;
            color: var(--slate-500);
            margin-top: 2px;
        }

        .help-body {
            padding: 16px;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            text-align: center;
            gap: 11px;
            flex: 1;
        }
        .help-body p {
            margin: 0;
            font-size: 13px;
            color: var(--slate-600);
            font-weight: 500;
        }
        .btn-support {
            width: 100%;
            padding: 9px 14px;
            border-radius: 10px;
            border: 1.5px solid #cbd9ee;
            background: #f8fbff;
            color: var(--navy-900);
            font-size: 13.5px;
            font-weight: 700;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
            cursor: pointer;
            transition: all 0.2s;
        }
        .btn-support:hover {
            border-color: var(--blue-600);
            color: var(--blue-600);
            background: #ffffff;
        }
        .help-contact {
            font-size: 13px;
            color: var(--navy-900);
            font-weight: 600;
            display: flex;
            flex-direction: column;
            gap: 4px;
        }
        .help-contact span {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 7px;
        }
        .help-contact i { color: var(--blue-600); }

        /* 6. Bottom Dark Navy Footer */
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
        .footer-links {
            display: flex;
            align-items: center;
            gap: 12px;
        }
        .footer-links a:hover { color: #ffffff; text-decoration: underline; }

        /* Subtle Non-Workable Toast */
        .preview-toast {
            position: fixed;
            bottom: 58px;
            right: 24px;
            background: var(--navy-900);
            color: #ffffff;
            padding: 10px 16px;
            border-radius: 12px;
            font-size: 13px;
            font-weight: 600;
            box-shadow: 0 14px 30px rgba(7, 30, 73, 0.35);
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

        @media (prefers-reduced-motion: reduce) {
            *, *::before, *::after {
                animation-duration: 0.01ms !important;
                animation-iteration-count: 1 !important;
                transition-duration: 0.01ms !important;
            }
        }

        @media (max-width: 1180px) {
            .quick-grid { grid-template-columns: repeat(3, 1fr); }
            .info-grid { grid-template-columns: 1fr 1fr; }
        }
        @media (max-width: 900px) {
            .info-grid { grid-template-columns: 1fr; }
        }
        @media (max-width: 760px) {
            .top-header { padding: 6px 14px; min-height: 60px; gap: 10px; }
            .header-left { gap: 10px; min-width: 0; }
            .brand-logo { height: 42px; }
            .header-right { gap: 8px; flex-shrink: 0; }
            .btn-hdr-outline, .btn-hdr-primary { padding: 7px 11px; font-size: 12.5px; }
            .btn-hdr-dashboard { height: 38px; padding: 0 13px; font-size: 12.5px; }
        }
        @media (max-width: 600px) {
            .quick-grid { grid-template-columns: repeat(2, 1fr); }
            .hero-banner {
                padding: 22px 18px;
                background-image: linear-gradient(180deg, rgba(238, 246, 255, 0.94) 0%, rgba(220, 235, 255, 0.92) 100%),
                                  url('${assetPath(src: "esevai-hero-banner.jpg")}');
            }
            .main-canvas { padding: 16px; }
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
            .notif-dropdown {
                right: -136px;
                width: min(328px, calc(100vw - 24px));
                transform-origin: calc(100% - 155px) 19px;
            }
        }
    </style>
</head>
<body>

<!-- 1. Top White Header -->
<header class="top-header">
    <div class="header-left">
        <a href="${createLink(uri: '/')}" class="brand">
            <img src="${assetPath(src: 'eos-logo.png')}" alt="EOS - eSeva and Online Services - Access, Apply, Track, Get Service" class="brand-logo"/>
        </a>
    </div>

    <div class="header-right">
        <g:render template="/shared/headerNotifications"/>

        <g:if test="${loggedInUser}">
            <a href="${createLink(controller: 'home', action: 'dashboard')}" class="btn-hdr-dashboard">
                <i class="bi bi-speedometer2"></i> Dashboard
            </a>
            <div class="profile-menu-wrap" id="profileMenuWrap">
                <button type="button" class="profile-menu-trigger" id="profileMenuBtn" aria-haspopup="true" aria-expanded="false" onclick="toggleProfileMenu(event)">
                    <span class="profile-menu-trigger-left">
                        <span class="user-avatar-circle">${loggedInUser.fullName ? loggedInUser.fullName.substring(0, 1).toUpperCase() : 'U'}</span>
                        <span class="user-welcome-text">
                            <span>Welcome,</span>
                            <strong>${loggedInUser.fullName ?: loggedInUser.username}</strong>
                        </span>
                    </span>
                    <i class="bi bi-chevron-down profile-caret"></i>
                </button>

                <div class="profile-dropdown" id="profileDropdown" role="menu">
                    <button type="button" class="profile-dropdown-header-btn" onclick="closeProfileMenu()" aria-label="Close profile menu">
                        <span class="profile-dropdown-header-left">
                            <span class="user-avatar-circle">${loggedInUser.fullName ? loggedInUser.fullName.substring(0, 1).toUpperCase() : 'U'}</span>
                            <span class="profile-dropdown-header-text">
                                <strong>${loggedInUser.fullName ?: loggedInUser.username}</strong>
                                <span>${loggedInUser.email ?: loggedInUser.username}</span>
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
        </g:if>
        <g:else>
            <a href="${createLink(controller: 'auth', action: 'login')}" class="btn-hdr-outline">
                <i class="bi bi-person"></i> Login
            </a>
            <a href="${createLink(controller: 'user', action: 'register')}" class="btn-hdr-primary">
                <i class="bi bi-shop"></i> Register
            </a>
        </g:else>
    </div>
</header>

<!-- 2. Main App Shell (No Sidebar on Home Page) -->
<div class="app-shell">
    <!-- Main Content Area -->
    <main class="main-canvas">
        <!-- Welcome Banner -->
        <section class="hero-banner">
            <div class="hero-content">
                <h1>Welcome to EOS</h1>
                <p class="hero-subtitle">Your One-Stop Portal for<br/>Online Services</p>

                <form class="hero-search" onsubmit="filterQuickServices(event)">
                    <i class="bi bi-search"></i>
                    <input type="text" id="serviceSearchInput" placeholder="Search for services..." oninput="filterQuickServices()"/>
                    <button type="submit">Search</button>
                </form>

                <div class="hero-motto">Fast. Secure. Convenient.</div>
            </div>
        </section>

        <!-- Quick Services (6 Cards) -->
        <section>
            <div class="section-top">
                <h2 class="section-title"><i class="bi bi-star-fill"></i> Quick Services</h2>
                <a href="javascript:void(0)" onclick="resetQuickFilter(); showPreviewToast('View All Services')" class="view-all-link">
                    View All Services <i class="bi bi-arrow-right"></i>
                </a>
            </div>

            <div class="quick-grid" id="quickGrid">
                <div class="quick-card" onclick="showPreviewToast('Apply for Certificate')">
                    <div class="quick-circle qc-blue"><i class="bi bi-file-earmark-text"></i></div>
                    <div class="quick-label">Apply for<br/>Certificate</div>
                </div>
                <div class="quick-card" onclick="showPreviewToast('Update Profile')">
                    <div class="quick-circle qc-green"><i class="bi bi-person-vcard"></i></div>
                    <div class="quick-label">Update<br/>Profile</div>
                </div>
                <div class="quick-card" onclick="showPreviewToast('Track Application')">
                    <div class="quick-circle qc-purple"><i class="bi bi-calendar2-check"></i></div>
                    <div class="quick-label">Track<br/>Application</div>
                </div>
                <div class="quick-card" onclick="showPreviewToast('Make Payment')">
                    <div class="quick-circle qc-orange"><i class="bi bi-credit-card"></i></div>
                    <div class="quick-label">Make<br/>Payment</div>
                </div>
                <div class="quick-card" onclick="showPreviewToast('Grievance Redressal')">
                    <div class="quick-circle qc-teal"><i class="bi bi-headset"></i></div>
                    <div class="quick-label">Grievance<br/>Redressal</div>
                </div>
                <div class="quick-card" onclick="showPreviewToast('Download Documents')">
                    <div class="quick-circle qc-emerald"><i class="bi bi-download"></i></div>
                    <div class="quick-label">Download<br/>Documents</div>
                </div>
            </div>
        </section>

        <!-- Bottom 3-Column Row -->
        <section class="info-grid">
            <!-- Announcements -->
            <div class="info-card">
                <div class="info-card-header">
                    <h3><i class="bi bi-megaphone"></i> Announcements</h3>
                    <a href="javascript:void(0)" onclick="showPreviewToast('Announcements')">View All &rarr;</a>
                </div>
                <div class="info-card-body">
                    <div class="announce-item">
                        <span class="announce-title"><span class="announce-dot"></span> New Online Services Launched</span>
                        <span class="announce-date">Apr 28, 2025</span>
                    </div>
                    <div class="announce-item">
                        <span class="announce-title"><span class="announce-dot"></span> Extended Timings for Service Centers</span>
                        <span class="announce-date">Apr 20, 2025</span>
                    </div>
                    <div class="announce-item">
                        <span class="announce-title"><span class="announce-dot"></span> System Maintenance on Apr 30, 2025</span>
                        <span class="announce-date">Apr 18, 2025</span>
                    </div>
                </div>
            </div>

            <!-- Your Recent Activities -->
            <div class="info-card">
                <div class="info-card-header">
                    <h3><i class="bi bi-clock"></i> Your Recent Activities</h3>
                </div>
                <div class="info-card-body">
                    <div class="activity-item">
                        <span class="activity-check"><i class="bi bi-check-lg"></i></span>
                        <div>
                            <div class="activity-title">Application <span style="font-family: var(--font-mono);">#ESV2025001234</span> submitted</div>
                            <div class="activity-meta">Apr 28, 2025 &bull; 10:30 AM</div>
                        </div>
                    </div>
                    <div class="activity-item">
                        <span class="activity-check"><i class="bi bi-check-lg"></i></span>
                        <div>
                            <div class="activity-title">Profile Updated</div>
                            <div class="activity-meta">Apr 20, 2025 &bull; 02:15 PM</div>
                        </div>
                    </div>
                    <div class="activity-item">
                        <span class="activity-check"><i class="bi bi-check-lg"></i></span>
                        <div>
                            <div class="activity-title">Payment Successful</div>
                            <div class="activity-meta">Apr 18, 2025 &bull; 11:45 AM</div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Need Help? -->
            <div class="info-card">
                <div class="info-card-header">
                    <h3><i class="bi bi-headset"></i> Need Help?</h3>
                </div>
                <div class="help-body">
                    <p>Our support team is here to help you.</p>
                    <button type="button" class="btn-support" onclick="showPreviewToast('Contact Support')">
                        <i class="bi bi-headset"></i> Contact Support
                    </button>
                    <div class="help-contact">
                        <span><i class="bi bi-telephone-fill"></i> 1800-123-4567</span>
                        <span><i class="bi bi-envelope-fill"></i> support@esevai.gov.in</span>
                    </div>
                </div>
            </div>
        </section>
    </main>
</div>

<!-- 3. Bottom Navy Footer -->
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

<div class="preview-toast" id="previewToast">
    <i class="bi bi-info-circle-fill" style="color: #60a5fa;"></i>
    <span id="previewToastText">Coming soon</span>
</div>

<script>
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

    function filterQuickServices(e) {
        if (e) e.preventDefault();
        var q = (document.getElementById('serviceSearchInput').value || '').trim().toLowerCase();
        var cards = document.querySelectorAll('#quickGrid .quick-card');
        for (var i = 0; i < cards.length; i++) {
            var match = !q || cards[i].textContent.toLowerCase().indexOf(q) !== -1;
            cards[i].classList.toggle('is-hidden', !match);
        }
    }

    function resetQuickFilter() {
        var inp = document.getElementById('serviceSearchInput');
        if (inp) inp.value = '';
        filterQuickServices();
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
