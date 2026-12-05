<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1"/>
    <title>Page Not Found | E-Sevai Portal</title>
    <link rel="preconnect" href="https://fonts.googleapis.com"/>
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin/>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&family=JetBrains+Mono:wght@500;600;700&family=Plus+Jakarta+Sans:wght@600;700;800&display=swap" rel="stylesheet"/>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css"/>
</head>
<body style="margin: 0; font-family: 'Inter', 'Segoe UI', system-ui, sans-serif; background: #f6f8fc; color: #0f172a;">

<div style="display: flex; align-items: center; justify-content: center; min-height: 100vh; padding: 24px;">
    <div style="background: #ffffff; width: 100%; max-width: 640px; padding: 44px 36px; border-radius: 22px; border: 1px solid #e2e8f0; box-shadow: 0 18px 40px -14px rgba(15, 23, 42, 0.12); text-align: center;">
        <div style="width: 72px; height: 72px; margin: 0 auto 20px; border-radius: 50%; background: #eff6ff; display: flex; align-items: center; justify-content: center; color: #2563eb; font-size: 32px;">
            <i class="bi bi-compass"></i>
        </div>

        <h2 style="font-family: 'Plus Jakarta Sans', sans-serif; font-size: 24px; font-weight: 800; color: #0f172a; margin: 0 0 10px;">Page Not Found</h2>

        <p style="font-size: 14.5px; color: #64748b; line-height: 1.6; max-width: 500px; margin: 0 auto 24px;">
            The requested page does not exist or has been removed. Use the links below to return to the portal.
        </p>

        <div style="display: flex; gap: 12px; justify-content: center; flex-wrap: wrap;">
            <a href="${createLink(uri: '/')}" style="background: #2563eb; color: #ffffff; padding: 11px 24px; border-radius: 10px; font-size: 14px; font-weight: 700; text-decoration: none; display: inline-flex; align-items: center; gap: 8px;">
                <i class="bi bi-house-door-fill"></i> Return Home
            </a>
            <a href="${createLink(controller: 'auth', action: 'login')}" style="background: #ffffff; color: #0f172a; border: 1px solid #cbd5e1; padding: 11px 22px; border-radius: 10px; font-size: 14px; font-weight: 700; text-decoration: none; display: inline-flex; align-items: center; gap: 8px;">
                <i class="bi bi-box-arrow-in-right"></i> Portal Login
            </a>
        </div>
    </div>
</div>

</body>
</html>
