# Archivalia — Wednesday Review Guide
## Written in Simple English So You Can Explain Everything Easily

---

> IMPORTANT: Services are already running. Keep-alive is pinging them every 2 minutes.
> Demo accounts: administrator and member roles are available; configure credentials locally.

---

# WHAT IS THIS PROJECT? (Say this first when you stand up)

"Sir/Ma'am, our project is called Archivalia. It is a Digital Library System for a college where students can search for books, borrow them, and return them. The system automatically calculates fines if you return late.

The special thing is — we did NOT build this as a single app. We split it into multiple small apps called Microservices, each doing one specific job. This follows the Service-Oriented Architecture (SOA) principle."

---

# REVIEW POINT 1 — Problem Analysis and Requirements
## File to open: docs/problem_analysis.md

---

## WHY DID WE USE MICROSERVICES? (Explain the problem first)

Imagine a normal library app — everything is in ONE big program:
- Search books
- Borrow books
- Calculate fines
- User login

PROBLEM with this:
- If the fine calculation part crashes → the ENTIRE app crashes
- If 1000 students search at the same time → the whole app slows down
- To fix a small bug, you have to restart the ENTIRE app

OUR SOLUTION → Split it into separate small apps (microservices):
- Book Service → ONLY handles books (search, add, availability)
- Borrow Service → ONLY handles borrowing and returning
- Fine Service → ONLY handles late return penalties

NOW if Fine Service crashes → Book and Borrow still work!
NOW if search is slow → only scale up Book Service, not everything!

---

## WHAT WE BUILT (Show this table from the doc)

| Service | What it does | Port |
|---------|-------------|------|
| Eureka Server | Keeps track of all services (like a phonebook) | 8761 |
| API Gateway | Main door — checks your token, sends you to right service | 8080 |
| Book Service | Manages all books — add, search, availability | 8081 |
| Borrow Service | Handles borrowing and returning | 8082 |
| Fine Service | Calculates and stores fines for late returns | 8083 |

---

## REQUIREMENTS WE IDENTIFIED

Functional Requirements (what the system MUST do):
1. Students can search and borrow books
2. System tracks who has which book and when it's due
3. System automatically calculates Rs. 5 per day fine for late returns
4. Only logged-in users can access the system (JWT)
5. All services register with Eureka so they can find each other
6. Administrators can add catalog books; members can view their own loans and fines

Non-Functional Requirements (quality standards):
- Security → JWT tokens on every request
- Availability → if one service crashes, others still work
- Scalability → can run multiple copies of one service if needed

---

# REVIEW POINT 2 — Microservice Identification and Service Discovery

## SHOW: Browser tab → http://localhost:8761 (Eureka Dashboard)

---

## WHAT IS EUREKA? (Explain like this)

"Sir, imagine you are new to a city and you need to find a doctor. You open Justdial (or Google Maps) — you search 'doctor near me' and it gives you the address. You don't need to know the doctor's address in advance.

Eureka is exactly like Justdial — but for our microservices.

When Book Service starts up, it goes to Eureka and says 'I am BOOK-SERVICE, I am at localhost:8081'.
When Borrow Service wants to talk to Book Service, it asks Eureka 'Where is BOOK-SERVICE?' and Eureka replies 'localhost:8081'.

Without Eureka, we would have to hardcode the IP addresses. In real cloud deployments, IPs change all the time. Eureka solves that."

---

## SHOW ON EUREKA DASHBOARD (point to screen)

On the Eureka page at http://localhost:8761, you will see:

"Instances currently registered with Eureka"
- BOOK-SERVICE → status: UP → localhost:8081
- BORROW-SERVICE → status: UP → localhost:8082
- FINE-SERVICE → status: UP → localhost:8083

Point at this and say:
"All three services have registered themselves automatically when they started.
We didn't manually add them — they self-register using @EnableDiscoveryClient annotation."

---

## SHOW IN CODE — How services register (open this file)

File: borrow-service/src/main/java/com/archivalia/borrow/BorrowServiceApplication.java

Point to these two annotations and explain:
- @EnableDiscoveryClient → "This makes the service register itself with Eureka on startup"
- @EnableFeignClients → "This allows the service to CALL other services by name"

---

## SHOW IN CODE — How one service calls another (open this file)

File: borrow-service/src/main/java/com/archivalia/borrow/client/BookClient.java

"Sir, look at this. We wrote @FeignClient(name = 'BOOK-SERVICE'). That name matches exactly what Book Service registered in Eureka.

Now in our code, when we write bookClient.checkAvailability(bookId) — it looks like a normal Java method call. But behind the scenes, Feign:
1. Asks Eureka: 'Where is BOOK-SERVICE?'
2. Gets the IP: 'localhost:8081'
3. Makes an HTTP GET request to http://localhost:8081/api/books/{id}/available
4. Returns the result to us

This is called Declarative REST Client — we just declare what we want, Feign does the HTTP work."

---

# REVIEW POINT 3 — JWT Authentication

## SHOW IN POSTMAN — Do this in order

---

## WHAT IS JWT? (Explain simply first)

"Sir, normally websites use sessions. When you login, the server saves that the user is logged in in its memory. Every request checks that memory.

Problem: If the server restarts, memory is gone. If you have 10 servers, which one has my session?

JWT (JSON Web Token) solves this differently.

When you login, the server creates a small TOKEN — like a digital ID card — and gives it to you. This token contains your name and role inside it. It is digitally SIGNED by the server.

Now for every request, you show this token. The server just VERIFIES the signature — no memory lookup needed. Even if 10 servers are running, any of them can verify the token.

This is called STATELESS authentication — server stores nothing."

---

## JWT TOKEN STRUCTURE (explain this part)

A JWT looks like this: xxxxx.yyyyy.zzzzz

It has 3 parts separated by dots:
- Part 1 (Header): Says what algorithm was used to sign it (HS256)
- Part 2 (Payload): Contains the actual data — username, role, expiry time
- Part 3 (Signature): Server's digital seal — proves it hasn't been tampered

The payload is just BASE64 encoded — not encrypted. So anyone can read it.
But the SIGNATURE is created using a secret key only our server knows.
If someone changes the payload, the signature breaks → we reject it.

---

## DEMO IN POSTMAN — Step by Step

### STEP 1: Show what happens WITHOUT token
- Open Postman
- Find Request #3: "Try WITHOUT Token"
- It is: GET http://localhost:8080/api/books
- No Authorization header
- Click Send
- RESULT: 401 Unauthorized — with message "Missing Authorization header"
- Say: "The Gateway rejected this immediately. The request never reached Book Service."

---

### STEP 2: Login and get the token
- Find Request #1: "Login as Admin"
- POST http://localhost:8080/api/auth/login
- Body: { "username": "admin", "password": "[REDACTED]" }
- Click Send
- RESULT: You get a long token string in the response
- Say: "This is our JWT token. It contains my username 'admin' and role 'ADMIN', and it expires in 24 hours."

---

### OPTIONAL BONUS — Decode the token live at jwt.io
- Open new browser tab → go to https://jwt.io
- Paste the token in the "Encoded" box on the left
- The right side will show the decoded payload:
  { "sub": "admin", "role": "ADMIN", "exp": ... }
- Say: "See — the data is right there inside the token. No database lookup needed."

---

### STEP 3: Use the token to access books
- Find Request #4: "Get All Books"
- GET http://localhost:8080/api/books
- Header: Authorization: Bearer [your token]
- Click Send
- RESULT: 200 OK — 6 books in JSON format
- Say: "Now with the valid token, Gateway lets the request through to Book Service."

---

## SHOW IN CODE — How the Gateway checks the token

File: api-gateway/src/main/java/com/archivalia/gateway/filter/AuthFilter.java

Point to the code and explain step by step:
1. "First it checks — does the request have an Authorization header? No → reject with 401"
2. "Then it checks — does it start with 'Bearer '? No → reject with 401"
3. "Then it extracts the token (removes the 'Bearer ' prefix)"
4. "Then it calls JwtUtil.isTokenValid() — checks the signature and expiry"
5. "If everything is fine → it adds the username to a header and forwards to the microservice"
6. "If anything fails → return 401 immediately, microservice never sees this request"

---

# REVIEW POINT 4 — API Gateway Configuration

## SHOW: application.yml file of the gateway

File: api-gateway/src/main/resources/application.yml

---

## WHAT IS AN API GATEWAY? (Explain simply)

"Sir, imagine a big office building. There is ONE main reception desk at the entrance.

Every visitor (request) comes to that reception:
1. Reception checks your ID (JWT token)
2. If valid → reception tells you which floor to go to (routing)
3. If invalid → you are turned away at the door

Our API Gateway at port 8080 is that reception desk.

Without a gateway, the client would need to know:
- Book Service is at port 8081
- Borrow Service is at port 8082
- Fine Service is at port 8083
- And check the token in EVERY service separately

With a gateway:
- Client only knows ONE address: port 8080
- Gateway checks token ONCE
- Gateway forwards to the right service
- Simple and secure"

---

## EXPLAIN THE ROUTING CONFIG (point to the yml file)

Show this part of the config and explain each line:

routes:
  - id: book-service             ← Give this route a name
    uri: lb://BOOK-SERVICE       ← Send to BOOK-SERVICE (lb = load balanced via Eureka)
    predicates:
      - Path=/api/books/**       ← If URL starts with /api/books → use this route
    filters:
      - AuthFilter               ← Run JWT check before forwarding

Explain:
- "lb:// means Load Balanced. The gateway asks Eureka for BOOK-SERVICE's address. If we run 3 copies of Book Service, it automatically distributes traffic between them."
- "The predicate is like a condition — IF the URL matches /api/books/**, THEN forward to Book Service."
- "AuthFilter is our custom JWT filter — it runs before every forwarded request."

---

## SHOW THE COMPLETE FLOW (draw this or explain verbally)

Student opens Postman → sends GET http://localhost:8080/api/books

1. Request hits API Gateway at port 8080
2. AuthFilter runs → checks Authorization header → validates JWT token
3. Token is valid → route matching: /api/books/** matches book-service route
4. Gateway asks Eureka: "Where is BOOK-SERVICE?" → Eureka says "localhost:8081"
5. Gateway forwards request to http://localhost:8081/api/books
6. Book Service processes and returns 6 books
7. Gateway sends the response back to Postman

The student sees 6 books. They never directly talked to port 8081.

---

# BONUS DEMO — Inter-Service Communication (The BEST part to show!)

## This shows all 3 services working TOGETHER

---

### STEP 1: Check book availability before borrowing
- Postman → GET http://localhost:8080/api/books/1/available
- Result: { "available": true, "message": "Book is available" }
- Show the availableCopies count (should be 5)

---

### STEP 2: Borrow the book
- Postman → POST http://localhost:8080/api/borrow
- Body: { "bookId": 1, "bookTitle": "Introduction to Algorithms" }
- The authenticated user's JWT determines the borrower; a body-supplied userId is ignored.
- Click Send

Explain what happened behind the scenes:
"When Borrow Service received this request, it did NOT just save a record. It did THREE things automatically:

1. Called Book Service: 'Is book 1 available?' → Book Service said 'Yes, 5 copies'
2. Saved the borrow record in its own database (14-day loan period set automatically)
3. Called Book Service again: 'Decrease available copies by 1' → Book Service updated to 4 copies

All of this happened from ONE user request. The Borrow Service orchestrated everything using Feign Clients."

The standard loan is limited to 14 days. The due date is shown under Borrowing Records.
In the frontend, administrators can add books from the catalog; members can borrow
available books, return their own loans, and review/pay their own fines.

---

### STEP 3: Check availability again — copies dropped!
- Postman → GET http://localhost:8080/api/books/1/available
- Result: availableCopies is now 4 (was 5 before)
- Say: "See — the Book Service was automatically updated by the Borrow Service. This is inter-service communication in action."

---

### STEP 4: Return the book (triggers Fine Service)
- Postman → PUT http://localhost:8080/api/borrow/return/1
- If returned on time: book copies go back to 5
- If returned late: Borrow Service automatically calls Fine Service to create a fine

Explain:
"When a book is returned late, Borrow Service calculates how many days overdue. Then it calls Fine Service via Feign and says 'Create a fine for this user for X days'. Fine Service stores the fine record. Rate is Rs. 5 per day."

---

### STEP 5: Show the H2 Database (browser tab)
- Switch to browser tab: http://localhost:8081/h2-console
- JDBC URL: jdbc:h2:file:./data/bookdb | Username: sa | Password: (blank)
- Click Connect
- Type: SELECT * FROM BOOKS
- Click Run

Explain:
"This is the Book Service's own private database. Borrow Service has its own database at port 8082. Fine Service has its own at port 8083. They NEVER share or directly access each other's database. This is the Database Per Service pattern — one of the most important microservices principles."

---

# REVIEW POINT 5 — LinkedIn Article

## File: docs/linkedin_article.md

"Sir, as part of the DTI requirement, we wrote a LinkedIn article documenting our technical learnings. The article covers:
- Why we chose microservices over monolith
- How JWT authentication works with code examples
- How Feign Client enables inter-service communication
- Key lessons learned during the project"

Open the file and show it. If already published on LinkedIn, show that too.

---

# QUICK ANSWERS FOR TOUGH QUESTIONS

Q: Why separate databases? Why not one big database?
A: "If services share a database, changing one table breaks other services. With separate databases, each service owns its data completely. Book Service can change its schema without telling Borrow Service."

Q: What if Book Service goes down?
A: "Borrow Service can't borrow new books since it needs to check availability. But Fine Service still works — students can still pay fines. That's partial failure vs total failure — the key benefit of microservices."

Q: What if the JWT token is stolen?
A: "The token expires in 24 hours. We can also implement token blacklisting. But even if stolen, the attacker can only do what that user can do — they can't escalate to admin since the role is inside the token."

Q: What is the difference between SOA and Microservices?
A: "SOA is the broader concept — services communicating over a network. Microservices is a more specific, modern style of SOA where services are very small, independently deployable, and have their own database. Our project implements both."

Q: Why Spring Boot?
A: "Spring Boot makes it very easy to create standalone microservices. Spring Cloud adds Eureka, Gateway, and Feign on top. It's the industry standard for Java microservices."

---

# PORTS CHEATSHEET

| What | URL | 
|------|-----|
| Eureka Dashboard | http://localhost:8761 |
| API Gateway (use this in Postman) | http://localhost:8080 |
| Book Service direct | http://localhost:8081/api/books |
| Book Database (H2) | http://localhost:8081/h2-console |
| Borrow Service direct | http://localhost:8082/api/borrow/all |
| Borrow Database (H2) | http://localhost:8082/h2-console |
| Fine Service direct | http://localhost:8083/api/fine/all |
| Fine Database (H2) | http://localhost:8083/h2-console |

For H2 console: use the JDBC URL for the service:
- Book: jdbc:h2:file:./data/bookdb
- Borrow: jdbc:h2:file:./data/borrowdb
- Fine: jdbc:h2:file:./data/finedb
Username = sa | Password = leave blank | Click Connect

---
