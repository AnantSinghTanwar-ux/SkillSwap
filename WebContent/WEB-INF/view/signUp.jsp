<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
    
    <%@ taglib prefix="f" uri="http://www.springframework.org/tags/form" %>
    <%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
    
<!DOCTYPE html>
<html lang="en" data-theme="light">
<head>
    <meta charset="UTF-8">
    <title>SkillSwap · Create account</title>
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
        <h1>Create your account</h1>
        <p>Let us know how to reach you so you can start swapping skills.</p>

        <f:form action="register" method="post" modelAttribute="user" cssClass="auth-form">
            <div class="form-row">
                <div class="form-group col-sm-6">
                    <label for="signup-firstname">First name</label>
                    <f:input path="firstName" id="signup-firstname" cssClass="form-control" placeholder="Jane" />
                </div>
                <div class="form-group col-sm-6">
                    <label for="signup-lastname">Last name</label>
                    <f:input path="lastName" id="signup-lastname" cssClass="form-control" placeholder="Doe" />
                </div>
            </div>

            <div class="form-group">
                <label for="signup-email">Email address</label>
                <f:input path="email" id="signup-email" cssClass="form-control" type="email" autocomplete="email" placeholder="you@example.com" />
            </div>

            <div class="form-group">
                <label for="signup-password">Password</label>
                <f:password path="password" id="signup-password" cssClass="form-control" autocomplete="new-password" placeholder="Pick a strong password" />
            </div>

		<c:if test="${not empty errorFN}">
			<div class="alert alert-danger mt-3" role="alert">${errorFN}</div>
		</c:if>

		<c:if test="${not empty errorLN}">
			<div class="alert alert-danger mt-3" role="alert">${errorLN}</div>
		</c:if>

		<c:if test="${not empty errorE}">
			<div class="alert alert-danger mt-3" role="alert">${errorE}</div>
		</c:if>

		<c:if test="${not empty errorP}">
			<div class="alert alert-danger mt-3" role="alert">${errorP}</div>
		</c:if>

		<c:if test="${not empty errorEE}">
			<div class="alert alert-danger mt-3" role="alert">${errorEE}</div>
		</c:if>

            <button type="submit" class="btn btn-primary-modern mt-4">Create account</button>
        </f:form>
    </section>

    <p class="auth-footer">Already have an account? <a href="${pageContext.request.contextPath}/user/login">Sign in</a></p>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@4.6.2/dist/js/bootstrap.bundle.min.js"
        integrity="sha384-Fy6S3B9q64WdZWQUiU+q4/2Lc9npb8tCaSX9FK7E8HnRr0Jz8D6OP9dO5Vg3Q9ct"
        crossorigin="anonymous"></script>
<script src="${pageContext.request.contextPath}/resources/js/app.js"></script>

</body>
</html>