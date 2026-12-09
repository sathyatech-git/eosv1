<style>
    .notif-menu-wrap { position: relative; }
    .notif-btn {
        position: relative;
        width: 38px;
        height: 38px;
        border-radius: 50%;
        border: 1px solid var(--slate-200, #dbe6f5);
        background: #f8fbff;
        color: var(--navy-900, #0b2e6b);
        display: inline-flex;
        align-items: center;
        justify-content: center;
        font-size: 17px;
        cursor: pointer;
        transition: background 0.22s ease, border-color 0.22s ease, transform 0.22s cubic-bezier(0.16, 1, 0.3, 1);
    }
    .notif-btn:hover {
        background: var(--sky-soft, #dcebff);
        border-color: var(--blue-600, #1254c4);
        transform: translateY(-1px);
    }
    .notif-btn:active {
        transform: scale(0.95);
    }
    .notif-btn[aria-expanded="true"] {
        background: #e8f1ff;
        border-color: #93b8f3;
        color: var(--blue-600, #1254c4);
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
        z-index: 2;
    }
    .notif-dropdown {
        position: absolute;
        top: 0;
        right: 0;
        width: min(340px, calc(100vw - 28px));
        background: #ffffff;
        border: 1px solid #cbd9ee;
        border-radius: 19px;
        box-shadow: 0 22px 48px -12px rgba(11, 46, 107, 0.22), 0 6px 16px -4px rgba(11, 46, 107, 0.08);
        overflow: hidden;
        opacity: 0;
        visibility: hidden;
        pointer-events: none;
        transform: scale(0.84) translateY(-6px);
        transform-origin: calc(100% - 19px) 19px;
        transition: opacity 0.22s cubic-bezier(0.16, 1, 0.3, 1),
                    transform 0.3s cubic-bezier(0.16, 1, 0.3, 1),
                    visibility 0.3s;
        will-change: transform, opacity;
        z-index: 95;
    }
    .notif-dropdown.open {
        opacity: 1;
        visibility: visible;
        pointer-events: auto;
        transform: scale(1) translateY(0);
    }
    .notif-dropdown-header {
        padding: 7px 8px 7px 14px;
        min-height: 44px;
        background: linear-gradient(180deg, #f8fbff 0%, #f1f6fd 100%);
        border-bottom: 1px solid #e2ebf8;
        display: flex;
        align-items: center;
        justify-content: space-between;
        gap: 10px;
    }
    .notif-header-title {
        display: inline-flex;
        align-items: center;
        gap: 8px;
    }
    .notif-header-icon {
        width: 26px;
        height: 26px;
        border-radius: 50%;
        background: #dcebff;
        color: var(--blue-600, #1254c4);
        display: inline-flex;
        align-items: center;
        justify-content: center;
        font-size: 13px;
        flex-shrink: 0;
    }
    .notif-header-actions {
        display: inline-flex;
        align-items: center;
        gap: 8px;
    }
    .notif-close-btn {
        width: 30px;
        height: 30px;
        border-radius: 50%;
        border: 1px solid #d5e2f5;
        background: #ffffff;
        color: var(--navy-900, #0b2e6b);
        display: inline-flex;
        align-items: center;
        justify-content: center;
        font-size: 12px;
        cursor: pointer;
        transition: background 0.16s, border-color 0.16s, color 0.16s;
    }
    .notif-close-btn:hover {
        background: #e8f1ff;
        border-color: #93b8f3;
        color: var(--blue-600, #1254c4);
    }
    .notif-dropdown-header strong {
        font-size: 13.5px;
        font-weight: 700;
        color: var(--navy-900, #0b2e6b);
    }
    .notif-mark-read {
        border: none;
        background: none;
        color: var(--blue-600, #1254c4);
        font-size: 11.5px;
        font-weight: 600;
        cursor: pointer;
        padding: 0;
    }
    .notif-mark-read:hover { text-decoration: underline; }
    .notif-list { max-height: 290px; overflow-y: auto; border-radius: 0 0 15px 15px; }
    .notif-item {
        padding: 11px 12px 11px 14px;
        border-bottom: 1px solid var(--slate-100, #f1f5f9);
        display: flex;
        align-items: flex-start;
        gap: 10px;
        transition: background 0.16s;
    }
    .notif-item:last-child { border-bottom: none; }
    .notif-item:hover { background: var(--sky-bg, #eef4fc); }
    .notif-item.unread { background: #f5f9ff; }
    .notif-item-icon {
        width: 30px;
        height: 30px;
        border-radius: 50%;
        background: var(--sky-soft, #dcebff);
        color: var(--blue-600, #1254c4);
        display: flex;
        align-items: center;
        justify-content: center;
        font-size: 14px;
        flex-shrink: 0;
        margin-top: 2px;
    }
    .notif-item-body { flex: 1; min-width: 0; }
    .notif-item-body strong {
        display: block;
        font-size: 12.5px;
        font-weight: 700;
        color: var(--navy-900, #0b2e6b);
    }
    .notif-item-body p {
        margin: 2px 0 3px;
        font-size: 12px;
        color: var(--slate-600, #475569);
        line-height: 1.4;
    }
    .notif-item-body span {
        font-size: 10.5px;
        color: var(--slate-400, #94a3b8);
        font-weight: 500;
    }
    .notif-item-close {
        width: 22px;
        height: 22px;
        border: none;
        background: transparent;
        color: var(--slate-400, #94a3b8);
        border-radius: 6px;
        font-size: 16px;
        line-height: 1;
        display: inline-flex;
        align-items: center;
        justify-content: center;
        cursor: pointer;
        flex-shrink: 0;
        transition: background 0.15s, color 0.15s;
    }
    .notif-item-close:hover {
        background: #e2e8f0;
        color: var(--navy-900, #0b2e6b);
    }
    .notif-empty {
        padding: 26px 16px;
        text-align: center;
        color: var(--slate-500, #64748b);
        font-size: 12.5px;
        font-weight: 500;
    }
    .notif-empty i {
        display: block;
        font-size: 22px;
        color: var(--slate-400, #94a3b8);
        margin-bottom: 6px;
    }
    @media (prefers-reduced-motion: reduce) {
        .notif-btn, .notif-dropdown, .notif-close-btn, .notif-item, .notif-item-close { transition: none !important; }
    }
</style>

<div class="notif-menu-wrap" id="notifMenuWrap">
    <button type="button" class="notif-btn" id="notifBtn" aria-haspopup="true" aria-expanded="false" onclick="toggleNotifMenu(event)" aria-label="Notifications">
        <i class="bi bi-bell"></i>
        <span class="notif-badge" id="notifBadge" style="display: none;">0</span>
    </button>

    <div class="notif-dropdown" id="notifDropdown" role="dialog" aria-label="Notifications">
        <div class="notif-dropdown-header">
            <span class="notif-header-title">
                <span class="notif-header-icon"><i class="bi bi-bell-fill"></i></span>
                <strong>Notifications</strong>
            </span>
            <span class="notif-header-actions">
                <button type="button" class="notif-mark-read" id="notifMarkReadBtn" onclick="markAllNotifsRead()">Mark all read</button>
                <button type="button" class="notif-close-btn" onclick="closeNotifMenu()" aria-label="Close notifications" title="Close">
                    <i class="bi bi-x-lg"></i>
                </button>
            </span>
        </div>
        <div class="notif-list" id="notifList"></div>
    </div>
</div>

<script>
(function() {
    var STORAGE_KEY = 'eos_notifications_state_v1';
    var DEFAULT_ITEMS = [
        {
            id: 'n1',
            icon: 'bi-stars',
            title: 'New Online Services Launched',
            message: 'Income, Community & Nativity certificate tracking is now live.',
            time: 'Just now'
        },
        {
            id: 'n2',
            icon: 'bi-tools',
            title: 'System Maintenance Notice',
            message: 'Scheduled portal maintenance on Sunday, 2:00 AM \u2013 4:00 AM.',
            time: '2 hours ago'
        },
        {
            id: 'n3',
            icon: 'bi-shield-check',
            title: 'Portal Security Active',
            message: 'Your EOS account is protected with inactivity session timeout.',
            time: 'Today'
        }
    ];

    function loadState() {
        try {
            var raw = sessionStorage.getItem(STORAGE_KEY);
            if (raw) {
                var parsed = JSON.parse(raw);
                return {
                    dismissed: Array.isArray(parsed.dismissed) ? parsed.dismissed : [],
                    read: Array.isArray(parsed.read) ? parsed.read : []
                };
            }
        } catch (ignored) {}
        return { dismissed: [], read: [] };
    }

    function saveState(state) {
        try {
            sessionStorage.setItem(STORAGE_KEY, JSON.stringify(state));
        } catch (ignored) {}
    }

    function renderNotifications() {
        var listEl = document.getElementById('notifList');
        var badgeEl = document.getElementById('notifBadge');
        var markReadBtn = document.getElementById('notifMarkReadBtn');
        if (!listEl) return;

        var state = loadState();
        var activeItems = DEFAULT_ITEMS.filter(function(item) {
            return state.dismissed.indexOf(item.id) === -1;
        });

        var unreadCount = 0;
        listEl.innerHTML = '';

        if (activeItems.length === 0) {
            listEl.innerHTML = '<div class="notif-empty"><i class="bi bi-bell-slash"></i>No notifications</div>';
        } else {
            activeItems.forEach(function(item) {
                var isUnread = state.read.indexOf(item.id) === -1;
                if (isUnread) unreadCount++;

                var row = document.createElement('div');
                row.className = 'notif-item' + (isUnread ? ' unread' : '');

                var iconWrap = document.createElement('div');
                iconWrap.className = 'notif-item-icon';
                var icon = document.createElement('i');
                icon.className = 'bi ' + item.icon;
                iconWrap.appendChild(icon);

                var body = document.createElement('div');
                body.className = 'notif-item-body';
                var titleEl = document.createElement('strong');
                titleEl.textContent = item.title;
                var msgEl = document.createElement('p');
                msgEl.textContent = item.message;
                var timeEl = document.createElement('span');
                timeEl.textContent = item.time;
                body.appendChild(titleEl);
                body.appendChild(msgEl);
                body.appendChild(timeEl);

                var closeBtn = document.createElement('button');
                closeBtn.type = 'button';
                closeBtn.className = 'notif-item-close';
                closeBtn.setAttribute('aria-label', 'Close notification');
                closeBtn.setAttribute('title', 'Close');
                closeBtn.innerHTML = '&times;';
                closeBtn.addEventListener('click', function(e) {
                    e.stopPropagation();
                    window.dismissNotificationItem(item.id);
                });

                row.appendChild(iconWrap);
                row.appendChild(body);
                row.appendChild(closeBtn);
                listEl.appendChild(row);
            });
        }

        if (badgeEl) {
            if (unreadCount > 0) {
                badgeEl.textContent = unreadCount;
                badgeEl.style.display = 'flex';
            } else {
                badgeEl.style.display = 'none';
            }
        }
        if (markReadBtn) {
            markReadBtn.style.display = unreadCount > 0 ? '' : 'none';
        }
    }

    window.toggleNotifMenu = function(e) {
        if (e) e.stopPropagation();
        if (typeof window.closeProfileMenu === 'function') window.closeProfileMenu();
        var btn = document.getElementById('notifBtn');
        var menu = document.getElementById('notifDropdown');
        if (!btn || !menu) return;
        var willOpen = !menu.classList.contains('open');
        menu.classList.toggle('open', willOpen);
        btn.setAttribute('aria-expanded', willOpen ? 'true' : 'false');
    };

    window.closeNotifMenu = function() {
        var btn = document.getElementById('notifBtn');
        var menu = document.getElementById('notifDropdown');
        if (menu) menu.classList.remove('open');
        if (btn) btn.setAttribute('aria-expanded', 'false');
    };

    window.markAllNotifsRead = function() {
        var state = loadState();
        DEFAULT_ITEMS.forEach(function(item) {
            if (state.read.indexOf(item.id) === -1) state.read.push(item.id);
        });
        saveState(state);
        renderNotifications();
    };

    window.dismissNotificationItem = function(id) {
        var state = loadState();
        if (state.dismissed.indexOf(id) === -1) state.dismissed.push(id);
        saveState(state);
        renderNotifications();
    };

    window.EOSNotifications = {
        render: renderNotifications,
        close: window.closeNotifMenu,
        markAllRead: window.markAllNotifsRead,
        dismiss: window.dismissNotificationItem
    };

    function closeAllHeaderMenus() {
        window.closeNotifMenu();
        if (typeof window.closeProfileMenu === 'function') window.closeProfileMenu();
    }

    document.addEventListener('click', function(e) {
        var notifWrap = document.getElementById('notifMenuWrap');
        if (notifWrap && !notifWrap.contains(e.target)) {
            window.closeNotifMenu();
        }
    });

    document.addEventListener('keydown', function(e) {
        if (e.key === 'Escape') {
            closeAllHeaderMenus();
        }
    });

    window.addEventListener('pageshow', function() {
        closeAllHeaderMenus();
        renderNotifications();
    });

    window.addEventListener('pagehide', function() {
        closeAllHeaderMenus();
    });

    renderNotifications();
})();
</script>
