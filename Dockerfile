# Build stage 
#used maven and JDK-17 to build application 
FROM maven:3.9-eclipse-temurin-17 AS build
#set the working directory to /app  
WORKDIR /app
#copy the pom.xml file to the working directory
COPY pom.xml .   
#download all dependencies to the local repository
RUN mvn dependency:go-offline
#copy the source code to the working directory 
COPY src ./src  
#build the application and skip tests
RUN mvn clean package -DskipTests 

# Runtime stage
FROM eclipse-temurin:17-jre
WORKDIR /app
COPY --from=build /app/target/*.jar app.jar
EXPOSE 8080
ENTRYPOINT ["java","-jar","app.jar"]

