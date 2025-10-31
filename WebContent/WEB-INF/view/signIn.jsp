<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
    
     <%@ taglib prefix="f" uri="http://www.springframework.org/tags/form" %>
    <%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
    
<!DOCTYPE html>
<html lang="en" data-theme="light">
<head>
    <meta charset="UTF-8">
    <title>SkillSwap · Sign in</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@4.6.2/dist/css/bootstrap.min.css"
          integrity="sha384-xOolHFLEh07PJGoPkLv1IbcEPTNtaed2xpHsD9ESMhqIYd0nLMwNLD69Npy4HI+N" crossorigin="anonymous">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/main.css">
</head>
<body class="auth-layout">

<div class="auth-shell">
    <header class="auth-header">
        <a href="${pageContext.request.contextPath}/user/home">SkillSwap</a>
        <button type="button" class="theme-toggle" data-theme-toggle aria-label="Toggle color theme"></button>
    </header>

    <section class="auth-card">
        <h1>Welcome back</h1>
        <p>Sign in to continue exchanging skills with the community.</p>

        <f:form action="login" method="post" modelAttribute="user" cssClass="auth-form">
            <div class="form-group">
                <label for="signin-email">Email address</label>
                <f:input path="email" id="signin-email" cssClass="form-control" type="email" autocomplete="email" />
            </div>

            <div class="form-group">
                <label for="signin-password">Password</label>
                <f:password path="password" id="signin-password" cssClass="form-control" autocomplete="current-password" />
            </div>

			<c:if test="${not empty loginError}">
				<div class="alert alert-danger mt-3" role="alert">${loginError}</div>
			</c:if>

            <button type="submit" class="btn btn-primary-modern mt-4">Sign in</button>
        </f:form>
    </section>

    <p class="auth-footer">New to SkillSwap? <a href="${pageContext.request.contextPath}/user/register">Create an account</a></p>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@4.6.2/dist/js/bootstrap.bundle.min.js"
        integrity="sha384-Fy6S3B9q64WdZWQUiU+q4/2Lc9npb8tCaSX9FK7E8HnRr0Jz8D6OP9dO5Vg3Q9ct"
        crossorigin="anonymous"></script>
<script src="${pageContext.request.contextPath}/resources/js/app.js"></script>

</body>
</html>