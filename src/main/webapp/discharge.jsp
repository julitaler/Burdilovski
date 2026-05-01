<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="ru">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Выписка пациента - Система «Больница»</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<div class="container">
    <header>
        <h1>🚪 Выписка пациента</h1>
        <p>Завершение лечения и фиксация диагноза</p>
    </header>

    <div class="nav-menu">
        <a href="${pageContext.request.contextPath}/index.jsp">🏠 Главная</a>
        <a href="${pageContext.request.contextPath}/patients">📋 Пациенты</a>
        <a href="${pageContext.request.contextPath}/discharge">🚪 Выписка</a>
    </div>

    <div class="card">
        <h2>Оформить выписку</h2>

        <c:if test="${empty patients}">
            <div class="alert alert-info">
                <strong>Информация:</strong> В системе нет пациентов для выписки.
            </div>
        </c:if>

        <c:set var="admittedPatients" value="${patients.stream().filter(p -> p.status == 'ADMITTED').toList()}"/>

        <c:if test="${empty admittedPatients}">
            <div class="alert alert-info">
                <strong>Информация:</strong> Все пациенты уже выписаны или в системе нет активных пациентов.
            </div>
        </c:if>

        <c:if test="${not empty admittedPatients}">
            <form method="post" action="${pageContext.request.contextPath}/discharge">
                <div class="form-group">
                    <label for="patientId">Выберите пациента</label>
                    <select id="patientId" name="patientId" required>
                        <option value="">-- Выберите пациента --</option>
                        <c:forEach var="p" items="${admittedPatients}">
                            <option value="${p.id}">${p.id} - ${p.name}</option>
                        </c:forEach>
                    </select>
                </div>

                <div class="form-group">
                    <label for="finalDiagnosis">Окончательный диагноз</label>
                    <textarea id="finalDiagnosis" name="finalDiagnosis" rows="4"
                              placeholder="Введите окончательный диагноз..." required></textarea>
                </div>

                <div class="alert alert-info" style="margin-bottom: 20px;">
                    <strong>⚠️ Важно:</strong> После выписки пациент не сможет получать новые назначения.
                    Убедитесь, что все необходимые процедуры выполнены.
                </div>

                <div style="display: flex; gap: 15px;">
                    <button type="submit" class="btn btn-success">✅ Подтвердить выписку</button>
                    <a href="${pageContext.request.contextPath}/patients" class="btn btn-warning">Отмена</a>
                </div>
            </form>
        </c:if>
    </div>

    <div class="card">
        <h2>Информация о выписке</h2>
        <p style="line-height: 1.6; color: #666;">
            При выписке пациента система автоматически:
        </p>
        <ul style="margin: 15px 0 15px 30px; line-height: 1.8; color: #666;">
            <li>Изменит статус пациента на <strong>"Выписан"</strong></li>
            <li>Зафиксирует окончательный диагноз в медицинской карте</li>
            <li>Заблокирует возможность создания новых назначений</li>
            <li>Сохранит историю всех выполненных процедур</li>
        </ul>
    </div>

    <footer>
        <p>&copy; 2026 Система «Больница». Все права защищены.</p>
    </footer>
</div>
</body>
</html>