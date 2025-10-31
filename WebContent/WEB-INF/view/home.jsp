<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en" data-theme="light">
<head>
    <meta charset="UTF-8">
    <title>SkillSwap · Trade skills with peers</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@4.6.2/dist/css/bootstrap.min.css"
          integrity="sha384-xOolHFLEh07PJGoPkLv1IbcEPTNtaed2xpHsD9ESMhqIYd0nLMwNLD69Npy4HI+N" crossorigin="anonymous">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/main.css">
</head>
<body class="landing-layout">

<div class="landing-shell">
    <header class="landing-header">
        <a href="${pageContext.request.contextPath}/user/home" class="navbar-brand">SkillSwap</a>
        <div class="landing-nav">
            <a href="${pageContext.request.contextPath}/user/login" class="btn btn-outline-modern">Sign in</a>
            <button type="button" class="theme-toggle" data-theme-toggle aria-label="Toggle color theme"></button>
        </div>
    </header>

    <section class="landing-hero">
        <div class="landing-copy">
            <h1>Swap knowledge. Grow faster together.</h1>
            <p>Join a curated community of learners and mentors trading real-world skills through focused, one-on-one sessions.</p>
            <div class="landing-actions">
                <a href="${pageContext.request.contextPath}/user/register" class="btn btn-primary-modern">Get started for free</a>
                <a href="${pageContext.request.contextPath}/user/sendRequests" class="btn btn-outline-modern">Explore skills</a>
            </div>
        </div>

        <div class="landing-card">
            <h2>Why SkillSwap?</h2>
            <p>Build your network, earn mentorship credit, and learn the practical skills you need—without subscriptions or paywalls.</p>
            <ul style="margin:1.25rem 0 0;padding-left:1.2rem;color:var(--text-muted);line-height:1.6;">
                <li>Discover peers who match your goals.</li>
                <li>Trade time fairly with skill credits.</li>
                <li>Chat, schedule, and track progress seamlessly.</li>
            </ul>
        </div>
    </section>

    <figure style="margin:0;display:flex;justify-content:center;">
        <img src="${pageContext.request.contextPath}/resources/images/Screenshot_1.png" alt="SkillSwap preview" style="max-width:420px;width:100%;border-radius:18px;box-shadow:var(--shadow-soft);border:1px solid var(--border-color);background:var(--surface-color);padding:1rem;">
    </figure>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@4.6.2/dist/js/bootstrap.bundle.min.js"
        integrity="sha384-Fy6S3B9q64WdZWQUiU+q4/2Lc9npb8tCaSX9FK7E8HnRr0Jz8D6OP9dO5Vg3Q9ct"
        crossorigin="anonymous"></script>
<script src="${pageContext.request.contextPath}/resources/js/app.js"></script>

</body>
</html>