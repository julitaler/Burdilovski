<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="ru">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Система «Больница» - Главная</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<div class="container">
    <header>
        <h1>🏥 Система «Больница»</h1>
        <p>Управление пациентами и назначениями</p>
    </header>

    <div class="nav-menu">
        <a href="${pageContext.request.contextPath}/patients">📋 Пациенты</a>
        <a href="${pageContext.request.contextPath}/discharge">🚪 Выписка</a>
    </div>

    <div class="card">
        <h2>Добро пожаловать в медицинскую систему</h2>
        <p style="margin-bottom: 20px; line-height: 1.6;">
            Эта система предназначена для управления пациентами стационара.
            Здесь вы можете регистрировать новых пациентов, создавать назначения
            (лекарства, процедуры, операции), выполнять назначения и выписывать пациентов.
        </p>

        <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(250px, 1fr)); gap: 20px; margin-top: 30px;">
            <div style="background: white; padding: 25px; border-radius: 10px; text-align: center; box-shadow: 0 2px 10px rgba(0,0,0,0.1);">
                <div style="font-size: 3em; margin-bottom: 15px;">👨‍️</div>
                <h3 style="color: #667eea; margin-bottom: 10px;">Управление пациентами</h3>
                <p style="color: #666;">Регистрация и ведение истории пациентов</p>
            </div>

            <div style="background: white; padding: 25px; border-radius: 10px; text-align: center; box-shadow: 0 2px 10px rgba(0,0,0,0.1);">
                <div style="font-size: 3em; margin-bottom: 15px;">💊</div>
                <h3 style="color: #667eea; margin-bottom: 10px;">Назначения</h3>
                <p style="color: #666;">Создание и выполнение лечебных назначений</p>
            </div>

            <div style="background: white; padding: 25px; border-radius: 10px; text-align: center; box-shadow: 0 2px 10px rgba(0,0,0,0.1);">
                <div style="font-size: 3em; margin-bottom: 15px;"></div>
                <h3 style="color: #667eea; margin-bottom: 10px;">Выписка</h3>
                <p style="color: #666;">Фиксация окончательного диагноза</p>
            </div>
        </div>
    </div>

    <footer>
        <p>&copy; 2026 Система «Больница». Все права защищены.</p>
    </footer>
</div>
</body>
</html>