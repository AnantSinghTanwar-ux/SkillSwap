db.username=YOUR_DB_USER
db.password=YOUR_DB_PASSWORD
# SkillSwap

SkillSwap is a web application that helps people exchange knowledge. Members publish the skills they can teach, list the topics they want to learn, and collaborate through built-in messaging once a match is made.

---

## Core Features

- Account registration and sign-in with email and password.
- Profile management, including bio, location, portrait photo, and skill lists.
- Skill-exchange requests with notifications for pending, accepted, or rejected invitations.
- Real-time style chat between matched users with server-side message history.
- Administrative routes for browsing skills, requests, notifications, and chats from a single dashboard.

---

## Technology Overview

| Area        | Stack |
|-------------|-------|
| Backend     | Java 17, Spring MVC, Spring Transactions, Hibernate/JPA |
| Frontend    | JSP, HTML, CSS, Bootstrap, Vanilla JavaScript |
| Persistence | MySQL backed by Hibernate ORM and c3p0 connection pooling |
| Packaging   | Maven WAR deployed to Apache Tomcat |

---

## Project Layout

```
SkillSwap/
├── src/main/java/com/skillswap/
│   ├── controller/        # Spring MVC controllers
│   ├── dao/               # DAO interfaces and Hibernate implementations
│   ├── model/             # Entity classes (User, Skill, Chat, Message, etc.)
│   ├── service/           # Business services and transaction boundaries
│   └── config/            # Spring configuration helpers
├── src/main/resources/    # Database properties and static configuration
└── WebContent/
    ├── WEB-INF/
    │   ├── spring-container.xml
    │   ├── web.xml
    │   └── view/          # JSP views rendered by the controllers
    └── resources/         # Static assets (css, js)
```

---

## Getting Started

1. Clone the repository:

   ```bash
   git clone https://github.com/AnantSinghTanwar-ux/SkillSwap.git
   cd SkillSwap
   ```

2. Create a MySQL schema named `skillswap`:

   ```sql
   CREATE DATABASE skillswap CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
   ```

3. Update `src/main/resources/db.properties` with credentials that can access the schema. The default JDBC URL (`jdbc:mysql://localhost:3306/skillswap`) can be changed in `WebContent/WEB-INF/spring-container.xml` if needed.

4. Build the project:

   ```bash
   mvn clean package
   ```

5. Deploy the generated WAR to Tomcat by copying `target/SkillSwap.war` into the server `webapps/` directory and restarting the container. Visit `http://localhost:8080/SkillSwap/` to load the application.

---

## Additional Notes

- Hibernate is configured with `hbm2ddl.auto=update`, so tables are created automatically the first time the application runs.
- Static assets live under `WebContent/resources/`. JavaScript modules (including the chat experience) can be adjusted there.
- The project assumes Java 17; adjust your IDE or build toolchain accordingly.

---

## License

Distributed under the MIT License. See the LICENSE file for details.

