<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1"/>
    <title>Service Notice | E-Sevai Portal</title>
    <link rel="preconnect" href="https://fonts.googleapis.com"/>
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin/>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&family=JetBrains+Mono:wght@500;600;700&family=Plus+Jakarta+Sans:wght@600;700;800&display=swap" rel="stylesheet"/>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css"/>
</head>
<body style="margin: 0; font-family: 'Inter', 'Segoe UI', system-ui, sans-serif; background: #f6f8fc; color: #0f172a;">

<div style="display: flex; align-items: center; justify-content: center; min-height: 100vh; padding: 24px;">
    <div style="background: #ffffff; width: 100%; max-width: 680px; padding: 44px 36px; border-radius: 22px; border: 1px solid #e2e8f0; box-shadow: 0 18px 40px -14px rgba(15, 23, 42, 0.12); text-align: center;">
        <div style="width: 72px; height: 72px; margin: 0 auto 20px; border-radius: 50%; background: #fef3c7; display: flex; align-items: center; justify-content: center; color: #d97706; font-size: 32px;">
            <i class="bi bi-tools"></i>
        </div>

        <h2 style="font-family: 'Plus Jakarta Sans', sans-serif; font-size: 24px; font-weight: 800; color: #0f172a; margin: 0 0 10px;">Something Went Wrong</h2>

        <p style="font-size: 14.5px; color: #64748b; line-height: 1.6; max-width: 520px; margin: 0 auto 24px;">
            An unexpected error occurred while processing your request. Please return to the home page or try again.
        </p>

        <div style="background: #f8fafc; border: 1px dashed #cbd5e1; border-radius: 12px; padding: 10px 18px; display: inline-flex; align-items: center; gap: 12px; margin-bottom: 24px; font-size: 13px;">
            <span style="color: #64748b;">Reference:</span>
            <code style="background: #e2e8f0; color: #1e293b; padding: 4px 10px; border-radius: 6px; font-weight: 700; font-family: 'JetBrains Mono', monospace;">INC-SRV-${new java.text.SimpleDateFormat('yyMMdd').format(new Date())}-${String.format('%04d', new Random().nextInt(10000))}</code>
        </div>

        <div style="display: flex; gap: 12px; justify-content: center; flex-wrap: wrap;">
            <a href="${createLink(uri: '/')}" style="background: #2563eb; color: #ffffff; padding: 11px 24px; border-radius: 10px; font-size: 14px; font-weight: 700; text-decoration: none; display: inline-flex; align-items: center; gap: 8px;">
                <i class="bi bi-house-door-fill"></i> Return Home
            </a>
            <button type="button" onclick="window.location.reload()" style="background: #ffffff; color: #0f172a; border: 1px solid #cbd5e1; padding: 11px 20px; border-radius: 10px; font-size: 14px; font-weight: 700; cursor: pointer; display: inline-flex; align-items: center; gap: 8px;">
                <i class="bi bi-arrow-clockwise"></i> Try Again
            </button>
        </div>

        <g:if env="development">
            <details style="margin-top: 24px; text-align: left; background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 10px; padding: 12px 16px;">
                <summary style="font-size: 12px; font-weight: 700; color: #64748b; cursor: pointer;">Technical Diagnostics</summary>
                <div style="margin-top: 10px; font-size: 12px; color: #334155;">
                    <div><strong>Path:</strong> <code>${request.forwardURI ?: request.requestURI}</code></div>
                    <div style="margin-top: 4px;"><strong>Exception:</strong> <code>${exception?.message ?: 'Unspecified runtime exception'}</code></div>
                </div>
            </details>
        </g:if>
    </div>
</div>

</body>
</html>
