<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="ru">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Пациенты - Система «Больница»</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<div class="container">
    <header>
        <h1>📋 Управление пациентами</h1>
        <p>Список всех пациентов стационара</p>
    </header>

    <div class="nav-menu">
        <a href="${pageContext.request.contextPath}/index.jsp">🏠 Главная</a>
        <a href="${pageContext.request.contextPath}/patients">📋 Пациенты</a>
        <a href="${pageContext.request.contextPath}/discharge">🚪 Выписка</a>
    </div>

    <div class="card">
        <h2>Добавить нового пациента</h2>
        <form method="post" action="${pageContext.request.contextPath}/patients" style="display: flex; gap: 15px; align-items: flex-end; flex-wrap: wrap;">
            <div class="form-group" style="flex: 1; min-width: 250px; margin-bottom: 0;">
                <label for="name">ФИО пациента</label>
                <input type="text" id="name" name="name" placeholder="Введите полное имя" required>
            </div>
            <button type="submit" class="btn btn-success">➕ Добавить пациента</button>
        </form>
    </div>

    <div class="card">
        <h2>Список пациентов</h2>

        <c:if test="${empty patients}">
            <div class="empty-state">
                <div class="empty-state-icon">📭</div>
                <h3>Пациентов пока нет</h3>
                <p>Добавьте первого пациента используя форму выше</p>
            </div>
        </c:if>

        <c:if test="${not empty patients}">
            <table>
                <thead>
                <tr>
                    <th>ID</th>
                    <th>ФИО</th>
                    <th>Статус</th>
                    <th>Окончательный диагноз</th>
                    <th>Действия</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach var="p" items="${patients}">
                    <tr>
                        <td>${p.id}</td>
                        <td><strong>${p.name}</strong></td>
                        <td>
                            <c:choose>
                                <c:when test="${p.status == 'ADMITTED'}">
                                    <span class="badge badge-info">🏥 На лечении</span>
                                </c:when>
                                <c:when test="${p.status == 'DISCHARGED'}">
                                    <span class="badge badge-success">✅ Выписан</span>
                                </c:when>
                                <c:otherwise>
                                    <span class="badge">${p.status}</span>
                                </c:otherwise>
                            </c:choose>
                        </td>
                        <td>${empty p.finalDiagnosis ? '-' : p.finalDiagnosis}</td>
                        <td>
                            <a href="${pageContext.request.contextPath}/appointment?patientId=${p.id}"
                               class="btn ${p.status == 'DISCHARGED' ? 'btn-warning' : ''}"
                                ${p.status == 'DISCHARGED' ? 'style="opacity: 0.6;"' : ''}>
                                    ${p.status == 'DISCHARGED' ? '📄 История' : '📝 Назначения'}
                            </a>
                        </td>
                    </tr>
                </c:forEach>
                </tbody>
            </table>
        </c:if>
    </div>

    <footer>
        <p>&copy; 2026 Система «Больница». Все права защищены.</p>
    </footer>
</div>
</body>
</html>