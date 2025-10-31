## Multi-stage Dockerfile: build WAR with Maven and run in Tomcat
FROM maven:3.9.4-eclipse-temurin-17 AS build
WORKDIR /workspace
COPY . /workspace
RUN mvn -DskipTests clean package

FROM tomcat:9.0-jdk11
# Remove default webapps
RUN rm -rf /usr/local/tomcat/webapps/*
# Copy built WAR as ROOT.war so app is served at /
COPY --from=build /workspace/target/SkillSwap.war /usr/local/tomcat/webapps/ROOT.war
EXPOSE 8080
CMD ["catalina.sh", "run"]
