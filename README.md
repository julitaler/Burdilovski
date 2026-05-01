# Технический анализ проекта "Система Больница"

## ⚠️ ВАЖНОЕ УТОЧНЕНИЕ
Проект **НЕ использует Spring Framework и Hibernate**. Это классическое Java EE (Jakarta EE) веб-приложение на базе:
- **Jakarta Servlets 5.0**
- **JSP (JavaServer Pages)**
- **JDBC** для работы с БД
- **H2 Database** (встроенная БД)

---

## 1. ENTITY-КЛАССЫ (МОДЕЛИ ДАННЫХ)

### 1.1 Patient.java
**Пакет:** `model`  
**Описание:** Модель пациента стационара

| Поле | Тип | Описание |
|------|-----|----------|
| id | int | Уникальный идентификатор пациента |
| name | String | ФИО пациента |
| status | String | Статус (ADMITTED/DISCHARGED) |
| finalDiagnosis | String | Окончательный диагноз при выписке |

**Аннотации JPA:** Отсутствуют (класс не является JPA-entity, это простой POJO)

**Конструктор:**
```java
public Patient(int id, String name, String status, String finalDiagnosis)
```

**Геттеры:** getId(), getName(), getStatus(), getFinalDiagnosis()

---

### 1.2 Appointment.java
**Пакет:** `model`  
**Описание:** Модель медицинского назначения

| Поле | Тип | Описание |
|------|-----|----------|
| id | int | Уникальный идентификатор назначения |
| patientId | int | Ссылка на пациента (внешний ключ) |
| type | String | Тип назначения (MEDICATION/PROCEDURE/SURGERY) |
| description | String | Описание назначения |
| status | String | Статус выполнения (PENDING/COMPLETED) |

**Аннотации JPA:** Отсутствуют (класс не является JPA-entity)

**Конструктор:**
```java
public Appointment(int id, int patientId, String type, String description, String status)
```

**Геттеры:** getId(), getPatientId(), getType(), getDescription(), getStatus()

---

### 1.3 СВЯЗИ МЕЖДУ СУЩНОСТЯМИ
```
Patient (1) ──────< Appointment (N)
   │                    │
   id                   patientId
```
- **Тип связи:** One-to-Many (Один пациент → Много назначений)
- **Реализация:** Через внешний ключ `patient_id` в таблице appointments

---

## 2. СТРУКТУРА БАЗЫ ДАННЫХ

### 2.1 СУБД: H2 Database (версия 2.2.224)
- **Тип:** Встроенная in-memory БД
- **URL подключения:** `jdbc:h2:mem:hospital;DB_CLOSE_DELAY=-1`
- **Пользователь:** sa (без пароля)
- **Драйвер:** org.h2.Driver

### 2.2 Таблица: patients

| Поле | Тип данных | Ограничения | Описание |
|------|------------|-------------|----------|
| id | INT | PRIMARY KEY, AUTO_INCREMENT | Уникальный ID пациента |
| name | VARCHAR(100) | NOT NULL | ФИО пациента |
| status | VARCHAR(20) | DEFAULT 'ADMITTED' | Статус лечения |
| final_diagnosis | VARCHAR(500) | NULL | Окончательный диагноз |

**SQL создания:**
```sql
CREATE TABLE IF NOT EXISTS patients (
    id INT AUTO_INCREMENT PRIMARY KEY, 
    name VARCHAR(100) NOT NULL, 
    status VARCHAR(20) DEFAULT 'ADMITTED', 
    final_diagnosis VARCHAR(500)
)
```

### 2.3 Таблица: appointments

| Поле | Тип данных | Ограничения | Описание |
|------|------------|-------------|----------|
| id | INT | PRIMARY KEY, AUTO_INCREMENT | Уникальный ID назначения |
| patient_id | INT | NOT NULL, FOREIGN KEY → patients(id) | Ссылка на пациента |
| type | VARCHAR(50) | NOT NULL | Тип назначения |
| description | VARCHAR(500) | NOT NULL | Описание |
| status | VARCHAR(20) | DEFAULT 'PENDING' | Статус выполнения |

**SQL создания:**
```sql
CREATE TABLE IF NOT EXISTS appointments (
    id INT AUTO_INCREMENT PRIMARY KEY, 
    patient_id INT NOT NULL, 
    type VARCHAR(50) NOT NULL, 
    description VARCHAR(500) NOT NULL, 
    status VARCHAR(20) DEFAULT 'PENDING'
)
```

### 2.4 ER-Диаграмма
```
┌─────────────────────────┐         ┌─────────────────────────────┐
│      PATIENTS           │         │        APPOINTMENTS         │
├─────────────────────────┤         ├─────────────────────────────┤
│ PK id       INT         │◄───────┤ FK patient_id   INT         │
│    name     VARCHAR(100)│    1:N  │ PK id           INT         │
│    status   VARCHAR(20) │         │    type         VARCHAR(50) │
│    final_diagnosis ...  │         │    description  VARCHAR(500)│
└─────────────────────────┘         │    status       VARCHAR(20) │
                                    └─────────────────────────────┘
```

---

## 3. АРХИТЕКТУРА ПРИЛОЖЕНИЯ

### 3.1 Структура пакетов
```
src/main/java/
├── model/           # Модели данных (POJO)
│   ├── Patient.java
│   └── Appointment.java
├── dao/             # Data Access Object (слой доступа к данным)
│   └── HospitalDAO.java
└── servlet/         # Контроллеры (Jakarta Servlets)
    ├── PatientServlet.java
    ├── AppointmentServlet.java
    └── DischargeServlet.java

src/main/webapp/
├── WEB-INF/
│   └── web.xml      # Дескриптор развертывания
├── css/
│   └── style.css    # Стили приложения
├── index.jsp        # Главная страница
├── patients.jsp     # Список пациентов
├── create-appointment.jsp  # Назначения
└── discharge.jsp    # Выписка пациентов

src/main/resources/
└── META-INF/
    └── beans.xml    # CDI конфигурация (пустая)
```

### 3.2 Контроллеры (Servlets) и REST-подобные эндпоинты

#### PatientServlet (`/patients`)
| Метод | URL | Описание |
|-------|-----|----------|
| GET | `/patients` | Отображение списка всех пациентов (forward to patients.jsp) |
| POST | `/patients` | Добавление нового пациента (параметр: name) → редирект на `/patients` |

#### AppointmentServlet (`/appointment`)
| Метод | URL | Параметры | Описание |
|-------|-----|-----------|----------|
| GET | `/appointment?patientId={id}` | patientId | Отображение назначений пациента (forward to create-appointment.jsp) |
| POST | `/appointment` | action=CREATE, patientId, type, description | Создание нового назначения |
| POST | `/appointment` | action=COMPLETE, appointmentId, role, patientId | Выполнение назначения (с проверкой прав) |

#### DischargeServlet (`/discharge`)
| Метод | URL | Описание |
|-------|-----|----------|
| GET | `/discharge` | Отображение формы выписки со списком активных пациентов |
| POST | `/discharge` | Выписка пациента (параметры: patientId, finalDiagnosis) → редирект на `/patients` |

### 3.3 DAO-класс: HospitalDAO

**Основные методы:**

| Метод | Возвращаемый тип | Описание |
|-------|------------------|----------|
| getAllPatients() | List<Patient> | Получить всех пациентов |
| addPatient(String name) | void | Добавить нового пациента |
| getAppointmentsByPatient(int patientId) | List<Appointment> | Получить назначения пациента |
| createAppointment(int patientId, String type, String description) | void | Создать назначение |
| completeAppointment(int appointmentId, String role) | boolean | Выполнить назначение (с проверкой прав) |
| dischargePatient(int patientId, String finalDiagnosis) | boolean | Выписать пациента |

---

## 4. ШАБЛОНЫ ПРОЕКТИРОВАНИЯ GoF

### 4.1 DAO (Data Access Object) Pattern
**Реализация:** Класс `HospitalDAO`  
**Описание:** Инкапсулирует всю логику доступа к базе данных, предоставляя простой интерфейс для servlets.

```java
public class HospitalDAO {
    private static final String URL = "jdbc:h2:mem:hospital;DB_CLOSE_DELAY=-1";
    
    public List<Patient> getAllPatients() { ... }
    public void addPatient(String name) { ... }
    // и т.д.
}
```

### 4.2 Front Controller Pattern (частично)
**Реализация:** Servlets обрабатывают все HTTP-запросы  
**Описание:** Каждый servlet выступает в роли контроллера для своего функционального модуля.

### 4.3 MVC (Model-View-Controller)
- **Model:** Классы `Patient`, `Appointment`
- **View:** JSP-страницы (patients.jsp, create-appointment.jsp, discharge.jsp)
- **Controller:** Servlets (PatientServlet, AppointmentServlet, DischargeServlet)

### 4.4 Template Method (в HttpServlet)
**Реализация:** Наследование от `HttpServlet`  
**Описание:** Servlet container вызывает методы doGet/doPost по шаблону.

---

## 5. ТЕХНОЛОГИЧЕСКИЙ СТЕК

| Компонент | Технология | Версия |
|-----------|------------|--------|
| **Язык программирования** | Java | 11 |
| **Веб-фреймворк** | Jakarta Servlets | 5.0.0 |
| **Шаблонизатор** | JSP (JavaServer Pages) | - |
| **JSTL** | Jakarta Standard Tag Library | 3.0.0 / 3.0.1 |
| **СУБД** | H2 Database | 2.2.224 |
| **ORM** | Отсутствует (ручной JDBC) | - |
| **Пул соединений** | Отсутствует (DriverManager) | - |
| **Система сборки** | Apache Maven | - |
| **Упаковка** | WAR (Web Application Archive) | - |
| **UI технологии** | HTML5, CSS3, JSP, JSTL | - |
| **Spring Boot** | ❌ Не используется | - |
| **Hibernate/JPA** | ❌ Не используется | - |

### pom.xml зависимости:
```xml
<dependencies>
    <dependency>
        <groupId>jakarta.servlet</groupId>
        <artifactId>jakarta.servlet-api</artifactId>
        <version>5.0.0</version>
        <scope>provided</scope>
    </dependency>
    <dependency>
        <groupId>jakarta.servlet.jsp.jstl</groupId>
        <artifactId>jakarta.servlet.jsp.jstl-api</artifactId>
        <version>3.0.0</version>
    </dependency>
    <dependency>
        <groupId>org.glassfish.web</groupId>
        <artifactId>jakarta.servlet.jsp.jstl</artifactId>
        <version>3.0.1</version>
    </dependency>
    <dependency>
        <groupId>com.h2database</groupId>
        <artifactId>h2</artifactId>
        <version>2.2.224</version>
    </dependency>
</dependencies>
```

---

## 6. БИЗНЕС-ЛОГИКА

### 6.1 Основные алгоритмы

#### A. Постановка диагноза и назначение лечения
1. Врач регистрирует пациента через форму на `/patients`
2. Пациент получает статус `ADMITTED` автоматически
3. Через страницу назначений (`/appointment?patientId={id}`) врач создает назначения:
   - **MEDICATION** (💊 Лекарства)
   - **PROCEDURE** (🔬 Процедуры)
   - **SURGERY** (🔪 Операция)

#### B. Выполнение назначений
```java
public boolean completeAppointment(int appointmentId, String role) {
    // 1. Получаем текущее состояние назначения
    // 2. Проверяем, не выполнено ли уже
    if ("COMPLETED".equals(status)) return false;
    
    // 3. БИЗНЕС-ПРАВИЛО: Медсестра не может выполнять операции
    if ("NURSE".equalsIgnoreCase(role) && "SURGERY".equalsIgnoreCase(type)) {
        return false;
    }
    
    // 4. Обновляем статус на COMPLETED
    UPDATE appointments SET status = 'COMPLETED' WHERE id = ?
}
```

#### C. Выписка пациента
1. На странице `/discharge` выбирается активный пациент
2. Вводится окончательный диагноз
3. Статус меняется на `DISCHARGED`
4. Фиксируется final_diagnosis
5. **Валидация:** Выписать можно только пациента со статусом `ADMITTED`

```java
public boolean dischargePatient(int patientId, String finalDiagnosis) {
    String sql = "UPDATE patients SET status = 'DISCHARGED', " +
                 "final_diagnosis = ? WHERE id = ? AND status = 'ADMITTED'";
    // Возвращает true только если пациент был активен
}
```

### 6.2 Разграничение прав доступа

| Роль | Может создавать назначения | Может выполнять MEDICATION | Может выполнять PROCEDURE | Может выполнять SURGERY | Может выписывать |
|------|---------------------------|---------------------------|--------------------------|------------------------|------------------|
| **DOCTOR** (👨‍⚕️) | ✅ Да | ✅ Да | ✅ Да | ✅ Да | ✅ Да |
| **NURSE** (👩‍⚕️) | ❌ Нет (в UI) | ✅ Да | ✅ Да | ❌ **Нет** (блокировка в DAO) | ❌ Нет |

**Бизнес-правило в коде:**
```java
// Медсестра не может выполнять операции
if ("NURSE".equalsIgnoreCase(role) && "SURGERY".equalsIgnoreCase(type)) {
    return false;
}
```

### 6.3 Валидация медицинских данных

1. **При создании пациента:**
   - Имя обязательно (`required` в форме)
   - Проверка на пустую строку: `!name.trim().isEmpty()`

2. **При создании назначения:**
   - Тип назначения обязателен (select)
   - Описание обязательно (`required`)

3. **При выполнении назначения:**
   - Проверка статуса (нельзя выполнить уже выполненное)
   - Проверка прав роли для типа SURGERY

4. **При выписке:**
   - Окончательный диагноз обязателен
   - Пациент должен быть в статусе ADMITTED
   - Проверка через SQL: `WHERE status = 'ADMITTED'`

---

## 7. ПРИМЕРЫ КОДА

### 7.1 Entity-класс Patient.java
```java
package model;

public class Patient {
    private int id;
    private String name;
    private String status;
    private String finalDiagnosis;

    public Patient(int id, String name, String status, String finalDiagnosis) {
        this.id = id;
        this.name = name;
        this.status = status;
        this.finalDiagnosis = finalDiagnosis;
    }
    
    public int getId() { return id; }
    public String getName() { return name; }
    public String getStatus() { return status; }
    public String getFinalDiagnosis() { return finalDiagnosis; }
}
```

### 7.2 Entity-класс Appointment.java
```java
package model;

public class Appointment {
    private int id;
    private int patientId;
    private String type;
    private String description;
    private String status;

    public Appointment(int id, int patientId, String type, 
                       String description, String status) {
        this.id = id;
        this.patientId = patientId;
        this.type = type;
        this.description = description;
        this.status = status;
    }
    
    public int getId() { return id; }
    public int getPatientId() { return patientId; }
    public String getType() { return type; }
    public String getDescription() { return description; }
    public String getStatus() { return status; }
}
```

### 7.3 Контроллер AppointmentServlet.java
```java
package servlet;

import dao.HospitalDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

public class AppointmentServlet extends HttpServlet {
    private final HospitalDAO dao = new HospitalDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        String pid = req.getParameter("patientId");
        if (pid != null) {
            req.setAttribute("appointments", 
                dao.getAppointmentsByPatient(Integer.parseInt(pid)));
            req.setAttribute("patientId", pid);
        }
        req.getRequestDispatcher("/create-appointment.jsp")
            .forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        String action = req.getParameter("action");
        String pid = req.getParameter("patientId");

        if ("CREATE".equals(action) && pid != null) {
            String type = req.getParameter("type");
            String description = req.getParameter("description");
            dao.createAppointment(Integer.parseInt(pid), type, description);
        } else if ("COMPLETE".equals(action)) {
            int appointmentId = Integer.parseInt(req.getParameter("appointmentId"));
            String role = req.getParameter("role"); // DOCTOR или NURSE
            dao.completeAppointment(appointmentId, role);
        }

        resp.sendRedirect(req.getContextPath() + "/appointment?patientId=" + pid);
    }
}
```

### 7.4 Сервис с бизнес-логикой HospitalDAO.java (ключевой метод)
```java
/**
 * Выполняет назначение с проверкой бизнес-правил.
 * Правило: Медсестра не может выполнять операции (SURGERY).
 */
public boolean completeAppointment(int appointmentId, String role) {
    String selectSql = "SELECT type, status FROM appointments WHERE id = ?";
    String updateSql = "UPDATE appointments SET status = 'COMPLETED' WHERE id = ?";

    try (Connection conn = getConnection()) {
        // 1. Проверяем текущее состояние назначения
        String type, status;
        try (PreparedStatement ps = conn.prepareStatement(selectSql)) {
            ps.setInt(1, appointmentId);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) return false; // Не найдено
                type = rs.getString("type");
                status = rs.getString("status");
            }
        }

        // 2. Если уже выполнено
        if ("COMPLETED".equals(status)) return false;

        // 3. ПРОВЕРКА БИЗНЕС-ПРАВИЛА
        if ("NURSE".equalsIgnoreCase(role) && "SURGERY".equalsIgnoreCase(type)) {
            return false; // Медсестра не выполняет операции
        }

        // 4. Обновляем статус
        try (PreparedStatement ps = conn.prepareStatement(updateSql)) {
            ps.setInt(1, appointmentId);
            return ps.executeUpdate() > 0;
        }
    } catch (SQLException e) {
        e.printStackTrace();
        return false;
    }
}
```

### 7.5 Конфигурация подключения к БД (в HospitalDAO.java)
```java
public class HospitalDAO {
    private static final String URL = "jdbc:h2:mem:hospital;DB_CLOSE_DELAY=-1";
    
    static {
        try {
            Class.forName("org.h2.Driver");
            initDatabase();
        } catch (ClassNotFoundException e) {
            throw new RuntimeException("H2 Driver not found", e);
        }
    }
    
    private Connection getConnection() throws SQLException {
        return DriverManager.getConnection(URL, "sa", "");
    }
}
```

### 7.6 web.xml (конфигурация servlets)
```xml
<?xml version="1.0" encoding="UTF-8"?>
<web-app xmlns="https://jakarta.ee/xml/ns/jakartaee"
         version="5.0">

    <servlet>
        <servlet-name>PatientServlet</servlet-name>
        <servlet-class>servlet.PatientServlet</servlet-class>
    </servlet>
    <servlet-mapping>
        <servlet-name>PatientServlet</servlet-name>
        <url-pattern>/patients</url-pattern>
    </servlet-mapping>

    <servlet>
        <servlet-name>AppointmentServlet</servlet-name>
        <servlet-class>servlet.AppointmentServlet</servlet-class>
    </servlet>
    <servlet-mapping>
        <servlet-name>AppointmentServlet</servlet-name>
        <url-pattern>/appointment</url-pattern>
    </servlet-mapping>

    <servlet>
        <servlet-name>DischargeServlet</servlet-name>
        <servlet-class>servlet.DischargeServlet</servlet-class>
    </servlet>
    <servlet-mapping>
        <servlet-name>DischargeServlet</servlet-name>
        <url-pattern>/discharge</url-pattern>
    </servlet-mapping>
</web-app>
```

---

## 8. ДИАГРАММЫ

### 8.1 Диаграмма классов
```
┌─────────────────────────────────────────────────────────────┐
│                      MODEL LAYER                            │
├─────────────────────┐           ┌───────────────────────────┤
│      Patient        │           │       Appointment         │
├─────────────────────┤           ├───────────────────────────┤
│ - id: int           │           │ - id: int                 │
│ - name: String      │◄────────┐ │ - patientId: int          │
│ - status: String    │         │ │ - type: String            │
│ - finalDiagnosis:.. │         │ │ - description: String     │
├─────────────────────┤         │ │ - status: String          │
│ +getId(): int       │         │ ├───────────────────────────┤
│ +getName(): String  │         │ │ +getId(): int             │
│ +getStatus(): String│         │ │ +getPatientId(): int      │
│ +getFinalDiagnosis()│         │ │ +getType(): String        │
└─────────────────────┘         │ │ +getDescription(): String │
                                │ │ +getStatus(): String      │
                                └─────────────────────────────┘
                                        ▲
                                        │ uses
┌───────────────────────────────────────┴─────────────────────┐
│                      DAO LAYER                              │
│                     HospitalDAO                             │
├─────────────────────────────────────────────────────────────┤
│ - URL: String                                               │
│ +getAllPatients(): List<Patient>                            │
│ +addPatient(name: String): void                             │
│ +getAppointmentsByPatient(id: int): List<Appointment>       │
│ +createAppointment(...): void                               │
│ +completeAppointment(id: int, role: String): boolean        │
│ +dischargePatient(id: int, diagnosis: String): boolean      │
└─────────────────────────────────────────────────────────────┘
                                        ▲
                                        │ uses
┌───────────────────────────────────────┴─────────────────────┐
│                   CONTROLLER LAYER                          │
├──────────────────┐  ├──────────────────┐  ├─────────────────┤
│ PatientServlet   │  │ AppointmentServ. │  │ DischargeServlet│
├──────────────────┤  ├──────────────────┤  ├─────────────────┤
│ +doGet()         │  │ +doGet()         │  │ +doGet()        │
│ +doPost()        │  │ +doPost()        │  │ +doPost()       │
└──────────────────┘  └──────────────────┘  └─────────────────┘
        │                    │                     │
        └────────────────────┴─────────────────────┘
                             │
                    ┌────────▼────────┐
                    │      VIEW       │
                    │   (JSP Pages)   │
                    └─────────────────┘
```

### 8.2 ER-диаграмма базы данных
```
┌──────────────────────────────────────────┐
│              PATIENTS                    │
├──────────────────────────────────────────┤
│ PK │ id              │ INT AUTO_INCREMENT│
│    │ name            │ VARCHAR(100)      │
│    │ status          │ VARCHAR(20)       │
│    │ final_diagnosis │ VARCHAR(500)      │
└──────────────────────────────────────────┘
                    │
                    │ 1:N
                    │
                    ▼
┌──────────────────────────────────────────┐
│            APPOINTMENTS                  │
├──────────────────────────────────────────┤
│ PK │ id              │ INT AUTO_INCREMENT│
│ FK │ patient_id      │ INT               │──────► references PATIENTS(id)
│    │ type            │ VARCHAR(50)       │
│    │ description     │ VARCHAR(500)      │
│    │ status          │ VARCHAR(20)       │
└──────────────────────────────────────────┘
```

---

## 📋 РЕЗЮМЕ

| Характеристика | Значение |
|----------------|----------|
| **Архитектура** | MVC (Model-View-Controller) |
| **Стиль** | Классическое Java EE (Jakarta EE) |
| **Spring Boot** | ❌ Не используется |
| **Hibernate** | ❌ Не используется (ручной JDBC) |
| **База данных** | H2 in-memory (для разработки/тестирования) |
| **Сборка** | Maven (WAR-упаковка) |
| **Паттерны** | DAO, MVC, Front Controller, Template Method |
| **Бизнес-правила** | Разграничение Doctor/Nurse, валидация статусов |

Проект представляет собой учебное/демонстрационное приложение для управления больничными пациентами с базовым CRUD и простыми бизнес-правилами.
