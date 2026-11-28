# Breaking the Monolith: How We Built Archivalia with Microservices & SOA Principles

*A student project journey: From a single bloated app to 5 independently deployable services*

---

## The Problem We Faced

Imagine a university library with 10,000 students. Peak exam season hits. Everyone wants to search for the same 50 textbooks simultaneously.

In a traditional monolithic library system, this is a nightmare. The search module, borrowing module, and fine calculation module all live in one giant application. When search gets overwhelmed, the entire system crashes. Students can't borrow books. Admins can't add new resources. The whole thing goes down together.

**This is exactly the problem our team set out to solve with Archivalia.**

---

## What is SOA and Why Does It Matter?

**Service-Oriented Architecture (SOA)** is a design paradigm where software is composed of discrete, interoperable services that communicate over a network. Each service:
- Has a **single, well-defined responsibility**
- Is **independently deployable**
- Communicates via **standard protocols** (HTTP/REST in our case)
- Can be **scaled independently**

Microservices is the modern evolution of SOA — smaller, more focused, with each service owning its own database.

---

## Our Architecture: Archivalia

We built an **Enterprise Academic E-Library & Digital Resource Circulation System** for KL University with the following services:

### The 5 Services

**1. 🔍 Eureka Server (Port 8761) — The Phone Book**

Every service registers itself here on startup. When Borrow Service needs to call Book Service, it doesn't need a hardcoded IP address. It just asks Eureka: *"Where is BOOK-SERVICE?"* Eureka responds with the current IP and port.

This is **Service Discovery** in action. In cloud environments where container IPs change constantly, this is non-negotiable.

**2. 🚪 API Gateway (Port 8080) — The Security Guard**

All client requests enter through one door: the API Gateway. This single entry point handles:
- **JWT Authentication**: Validates the Bearer token before forwarding any request
- **Routing**: `/api/books/**` → Book Service, `/api/borrow/**` → Borrow Service
- **Load Balancing**: If we run 3 instances of Book Service, gateway distributes traffic

**3. 📚 Book Service (Port 8081) — The Librarian**

Manages the entire book catalog. CRUD operations, search by keyword, real-time availability tracking. When a book is borrowed, this service decrements the available copies counter.

**4. 🔄 Borrow Service (Port 8082) — The Checkout Desk**

The orchestrator of our system. When a user borrows a book:
1. Calls Book Service to check availability → *"Is this book in stock?"*
2. Creates a borrow record in its own database
3. Calls Book Service to decrement copies → *"Mark one copy as borrowed"*

When returning a late book:
1. Calculates overdue days
2. Calls Fine Service to create a penalty → *"This user owes Rs. 35"*
3. Calls Book Service to increment copies → *"One copy is back"*

This inter-service communication uses **OpenFeign** — a declarative REST client that makes calling other services feel like calling local methods.

**5. 💰 Fine Service (Port 8083) — The Accountant**

Independently tracks all financial penalties. Rs. 5 per overdue day. Can be scaled independently during audit periods. Completely isolated from catalog or borrow logic.

---

## JWT Authentication: Stateless Security

Traditional session-based auth stores user state on the server. Not ideal for distributed systems — which server holds my session?

**JWT (JSON Web Token)** solves this elegantly.

```
Structure: Header.Payload.Signature
Example:   [JWT EXAMPLE REDACTED]
```

The **Payload** contains the user's identity and role — encoded but not encrypted. The **Signature** is the server's guarantee that this token hasn't been tampered with.

**Flow in Archivalia:**
1. User POSTs credentials to `/api/auth/login`
2. Server validates, creates JWT signed with secret key, returns token
3. Client attaches token to every request: `Authorization: Bearer <token>`
4. Gateway validates token signature + expiry before forwarding
5. If valid → request proceeds; if invalid → 401 Unauthorized

**No session storage needed. The token IS the identity.**

---

## Key Technical Concepts Demonstrated

### Database Per Service Pattern
Each microservice has its own isolated H2 database:
- Book Service → `bookdb` (books table)
- Borrow Service → `borrowdb` (borrow_records table)  
- Fine Service → `finedb` (fines table)

No service directly queries another service's database. This ensures **loose coupling** and allows each service to evolve its schema independently.

### Feign Client — Declarative Inter-Service Communication

Instead of writing raw HTTP client code, OpenFeign lets you define interfaces:

```java
@FeignClient(name = "BOOK-SERVICE")  // Eureka finds this!
public interface BookClient {
    @PutMapping("/api/books/{bookId}/borrow")
    Map<String, Object> decreaseAvailability(@PathVariable Long bookId);
}
```

Spring generates the HTTP client automatically. Eureka resolves `BOOK-SERVICE` to the actual IP. Clean, readable, testable.

### Spring Cloud Gateway — Filter Chain

The AuthFilter intercepts every request:
```
Request → Check Authorization Header → Extract Token → 
Validate Signature → Validate Expiry → Add X-Auth-User header → 
Forward to Microservice
```

If any step fails → 401 Unauthorized immediately.

---

## What We Learned

1. **Microservices are not free** — They add operational complexity (5 processes to start instead of 1)
2. **Service discovery is essential** — Hardcoded URLs don't work in dynamic environments
3. **Gateway pattern simplifies security** — Enforce auth in one place, not in every service
4. **Database isolation prevents tight coupling** — Your schema, your rules
5. **Feign makes inter-service calls elegant** — Declarative > Imperative

---

## Tech Stack

- **Java 17** + **Spring Boot 3.2**
- **Spring Cloud Gateway** (API Gateway)
- **Netflix Eureka** (Service Discovery)
- **Spring Cloud OpenFeign** (Inter-service communication)
- **JWT (JJWT library)** (Authentication)
- **Spring Data JPA + H2** (Persistence per service)
- **Spring Boot Actuator** (Health monitoring)

---

## Connect With Me

This project was built as part of **24SDC503R - SOA Programming and Microservices** at KL University.

Interested in microservices, distributed systems, or Spring Boot? Let's connect!

*#Microservices #SpringBoot #SOA #Java #APIGateway #JWT #Eureka #KLUniversity #SoftwareArchitecture*

---
*Project team member | B.Tech CSE | KL University | [STUDENT ID REDACTED]*
