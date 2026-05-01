<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="ru">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Назначения - Система «Больница»</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<div class="container">
    <header>
        <h1>💊 Назначения пациента</h1>
        <p>Управление лечебными назначениями</p>
    </header>

    <div class="nav-menu">
        <a href="${pageContext.request.contextPath}/index.jsp">🏠 Главная</a>
        <a href="${pageContext.request.contextPath}/patients">📋 Пациенты</a>
        <a href="${pageContext.request.contextPath}/discharge">🚪 Выписка</a>
    </div>

    <div class="card">
        <h2>Создать новое назначение</h2>
        <form method="post" action="${pageContext.request.contextPath}/appointment">
            <input type="hidden" name="action" value="CREATE">
            <input type="hidden" name="patientId" value="${patientId}">

            <div style="display: grid; grid-template-columns: 1fr 2fr auto; gap: 15px; align-items: end;">
                <div class="form-group" style="margin-bottom: 0;">
                    <label for="type">Тип назначения</label>
                    <select id="type" name="type" required>
                        <option value="MEDICATION">💊 Лекарства</option>
                        <option value="PROCEDURE">🔬 Процедуры</option>
                        <option value="SURGERY">🔪 Операция</option>
                    </select>
                </div>

                <div class="form-group" style="margin-bottom: 0;">
                    <label for="description">Описание</label>
                    <input type="text" id="description" name="description"
                           placeholder="Укажите детали назначения" required>
                </div>

                <button type="submit" class="btn btn-success">➕ Создать</button>
            </div>
        </form>
    </div>

    <div class="card">
        <h2>Список назначений (ID пациента: ${patientId})</h2>

        <c:if test="${empty appointments}">
            <div class="empty-state">
                <div class="empty-state-icon">📋</div>
                <h3>Назначений нет</h3>
                <p>Создайте первое назначение используя форму выше</p>
            </div>
        </c:if>

        <c:if test="${not empty appointments}">
            <c:forEach var="a" items="${appointments}">
                <div class="appointment-item">
                    <div class="appointment-header">
                        <div>
                                <span class="appointment-type">
                                    <c:choose>
                                        <c:when test="${a.type == 'MEDICATION'}">💊 Лекарства</c:when>
                                        <c:when test="${a.type == 'PROCEDURE'}">🔬 Процедуры</c:when>
                                        <c:when test="${a.type == 'SURGERY'}">🔪 Операция</c:when>
                                    </c:choose>
                                </span>
                            <span style="margin-left: 15px; color: #666;">${a.description}</span>
                        </div>
                        <div>
                            <c:choose>
                                <c:when test="${a.status == 'PENDING'}">
                                    <span class="badge badge-warning">⏳ Ожидает</span>
                                </c:when>
                                <c:when test="${a.status == 'COMPLETED'}">
                                    <span class="badge badge-success">✅ Выполнено</span>
                                </c:when>
                                <c:otherwise>
                                    <span class="badge">${a.status}</span>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </div>

                    <form method="post" action="${pageContext.request.contextPath}/appointment"
                          class="appointment-actions">
                        <input type="hidden" name="action" value="COMPLETE">
                        <input type="hidden" name="appointmentId" value="${a.id}">
                        <input type="hidden" name="patientId" value="${patientId}">

                        <c:if test="${a.status != 'COMPLETED'}">
                            <label style="color: #555; font-weight: 600;">Выполнить как:</label>
                            <select name="role" required>
                                <option value="DOCTOR">👨‍⚕️ Врач</option>
                                <option value="NURSE">👩‍⚕️ Медсестра</option>
                            </select>

                            <c:if test="${a.type == 'SURGERY'}">
                                <div class="alert alert-info" style="margin: 10px 0; padding: 10px; font-size: 0.9em;">
                                    ⚠️ <strong>Внимание:</strong> Операции может выполнять только врач
                                </div>
                            </c:if>

                            <button type="submit" class="btn">✔️ Выполнить</button>
                        </c:if>

                        <c:if test="${a.status == 'COMPLETED'}">
                            <span style="color: #28a745; font-weight: 600;">✓ Назначение выполнено</span>
                        </c:if>
                    </form>
                </div>
            </c:forEach>
        </c:if>
    </div>

    <div style="text-align: center; margin-top: 20px;">
        <a href="${pageContext.request.contextPath}/patients" class="btn btn-warning">← Назад к пациентам</a>
    </div>

    <footer>
        <p>&copy; 2026 Система «Больница». Все права защищены.</p>
    </footer>
</div>
</body>
</html>