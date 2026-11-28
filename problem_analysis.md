# Problem Analysis and Requirement Specification
## Project: Archivalia — Enterprise Academic E-Library & Digital Resource Circulation System
### Team: Project team member ([STUDENT ID REDACTED]) | Project team member ([STUDENT ID REDACTED]) | Project team member ([STUDENT ID REDACTED])
### Course: 24SDC503R - SOA Programming and Microservices | KL University

---

## 1. Problem Statement

Traditional library management systems are built as monolithic applications — one large codebase handling everything from catalog browsing to fine collection. This creates significant operational challenges:

- **Scalability Issues**: High demand during exam season floods the entire system; cannot scale only the search module
- **Deployment Risk**: Fixing a fine-calculation bug requires redeploying the entire application, risking downtime
- **Technology Lock-in**: Entire system must use the same programming language/framework
- **Single Point of Failure**: One crashed module brings down the entire system

Archivalia solves these problems by implementing a **Service-Oriented Architecture (SOA)** with **Microservices**.

---

## 2. Business Use Case

Archivalia Digital Libraries requires an online repository platform to enable institutional users to:
- Search, borrow, and return digital media assets, scholarly research, and e-books
- Control resource access permissions
- Track active digital loan periods
- Compute late return fine penalties automatically
- Monitor real-time copy availability

**Mandatory Technical Requirements:**
- JWT-secured user sessions
- API Gateway for request routing
- Eureka service registration for high-throughput catalog searches
- Support inter-service communication (Borrow → Book → Fine)

---

## 3. Stakeholders

| Stakeholder | Role | Needs |
|------------|------|-------|
| Students/Faculty | End Users | Search, borrow, return books; view fines |
| Library Admin | Administrator | Add/remove books, view all borrows, manage fines |
| IT Department | System Operators | Deploy, monitor, scale individual services |
| Institution | Owner | Usage statistics, audit trails, resource utilization |

---

## 4. Functional Requirements

### FR-1: Book Catalog Management
- FR-1.1: System shall allow searching books by title, author, or category
- FR-1.2: System shall display real-time copy availability for each resource
- FR-1.3: Admin shall be able to add, update, and remove books from catalog
- FR-1.4: System shall support multiple resource types: E-Book, Textbook, Research Paper, Journal

### FR-2: Borrowing Lifecycle
- FR-2.1: Authenticated users shall be able to borrow available books
- FR-2.2: System shall enforce a maximum 14-day loan period
- FR-2.3: System shall prevent borrowing a book when no copies are available
- FR-2.4: System shall prevent a user from borrowing the same book twice simultaneously
- FR-2.5: Users shall be able to return borrowed books

### FR-3: Fine Management
- FR-3.1: System shall automatically calculate fine when book is returned past due date
- FR-3.2: Fine rate shall be Rs. 5 per overdue day
- FR-3.3: Users shall be able to view their pending fines and total amount
- FR-3.4: Admin shall be able to mark fines as paid

### FR-4: Authentication & Authorization
- FR-4.1: Users shall authenticate using username/password
- FR-4.2: System shall issue JWT tokens upon successful login
- FR-4.3: All API requests shall require a valid JWT token
- FR-4.4: Token shall expire after 24 hours
- FR-4.5: Role-based access: USER (borrow/return/view) vs ADMIN (all operations)

### FR-5: Service Discovery
- FR-5.1: All microservices shall register with Eureka Server on startup
- FR-5.2: Services shall discover each other via Eureka (no hardcoded IPs)
- FR-5.3: Eureka dashboard shall display health status of all services

---

## 5. Non-Functional Requirements

| Category | Requirement |
|---------|------------|
| **Security** | All endpoints protected by JWT; tokens signed with HS256 |
| **Availability** | Each service independently deployable; failure of one doesn't affect others |
| **Scalability** | Individual services can be scaled independently |
| **Performance** | API responses within 500ms under normal load |
| **Maintainability** | Layered architecture (Controller → Service → Repository) |
| **Observability** | Health endpoints on all services via Spring Actuator |

---

## 6. System Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                        CLIENT                               │
│                (Postman / Web Browser)                      │
└──────────────────────────┬──────────────────────────────────┘
                           │ HTTP Requests
                           ▼
┌─────────────────────────────────────────────────────────────┐
│                     API GATEWAY (Port 8080)                 │
│  ┌─────────────────────────────────────────────────────┐   │
│  │  AuthFilter: Validates JWT on every request         │   │
│  │  Routing: /api/books → Book Service                 │   │
│  │           /api/borrow → Borrow Service              │   │
│  │           /api/fine → Fine Service                  │   │
│  │           /api/auth → Public (no JWT check)         │   │
│  └─────────────────────────────────────────────────────┘   │
└──────┬────────────────────────┬─────────────────┬───────────┘
       │                        │                 │
       ▼                        ▼                 ▼
┌──────────────┐  ┌────────────────────┐  ┌────────────────┐
│ BOOK SERVICE │  │  BORROW SERVICE    │  │  FINE SERVICE  │
│  (Port 8081) │  │   (Port 8082)      │  │  (Port 8083)   │
│              │  │                    │  │                │
│ - Book CRUD  │◄─┤- Borrow logic      ├─►│- Fine creation │
│ - Search     │  │- Return logic      │  │- Fine payment  │
│ - Availability│ │- Feign → Book Svc  │  │- Fine tracking │
│ - H2 Database│  │- Feign → Fine Svc  │  │- H2 Database   │
│              │  │- H2 Database       │  │                │
└──────────────┘  └────────────────────┘  └────────────────┘
       │                   │                      │
       └───────────────────┴──────────────────────┘
                           │ All services register here
                           ▼
┌─────────────────────────────────────────────────────────────┐
│                   EUREKA SERVER (Port 8761)                 │
│           Service Registry & Discovery Dashboard            │
└─────────────────────────────────────────────────────────────┘
```

---

## 7. Microservice Identification

### How were microservices identified?

We used the **Domain-Driven Design (DDD)** principle to identify bounded contexts:

| Microservice | Domain | Responsibility | Port |
|------------|--------|----------------|------|
| **Book Service** | Catalog Management | Manage book inventory, availability, search | 8081 |
| **Borrow Service** | Borrowing Lifecycle | Handle borrow/return transactions, orchestrate flow | 8082 |
| **Fine Service** | Financial Management | Calculate, track, and manage late return penalties | 8083 |
| **API Gateway** | Cross-Cutting | Authentication, routing, load balancing | 8080 |
| **Eureka Server** | Infrastructure | Service discovery and health monitoring | 8761 |

### Why these boundaries?

- **Book Service** owns all book data — single source of truth for catalog
- **Borrow Service** owns transaction history — knows who has what book
- **Fine Service** owns financial records — independently auditable
- These services have different scaling needs, change rates, and data ownership

---

## 8. Data Design

### Book Service (bookdb)
```
Table: books
  id              BIGINT PRIMARY KEY
  title           VARCHAR
  author          VARCHAR
  isbn            VARCHAR UNIQUE
  category        VARCHAR
  type            VARCHAR
  description     VARCHAR
  total_copies    INTEGER
  available_copies INTEGER
  status          ENUM (AVAILABLE, PARTIALLY_AVAILABLE, OUT_OF_STOCK)
```

### Borrow Service (borrowdb)
```
Table: borrow_records
  id              BIGINT PRIMARY KEY
  user_id         VARCHAR
  book_id         BIGINT
  book_title      VARCHAR
  borrow_date     DATE
  due_date        DATE
  return_date     DATE
  status          ENUM (BORROWED, RETURNED)
  fine_created    BOOLEAN
```

### Fine Service (finedb)
```
Table: fines
  id              BIGINT PRIMARY KEY
  user_id         VARCHAR
  book_id         BIGINT
  book_title      VARCHAR
  borrow_record_id BIGINT
  overdue_days    BIGINT
  amount          DOUBLE
  rate_per_day    DOUBLE
  fine_date       DATE
  status          ENUM (PENDING, PAID)
  paid_date       DATE
```

---

## 9. API Design Summary

### Authentication APIs (Public)
| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | /api/auth/login | Login and get JWT token |
| POST | /api/auth/register | Register new user |

### Book Service APIs (JWT Required)
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | /api/books | Get all books |
| GET | /api/books/{id} | Get book by ID |
| POST | /api/books | Add new book |
| PUT | /api/books/{id} | Update book |
| DELETE | /api/books/{id} | Delete book |
| GET | /api/books/search?keyword= | Search books |
| GET | /api/books/available | Get available books |

### Borrow Service APIs (JWT Required)
| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | /api/borrow | Borrow a book |
| PUT | /api/borrow/return/{id} | Return a book |
| GET | /api/borrow/user/{userId} | Get user borrow history |
| GET | /api/borrow/user/{userId}/active | Get active borrows |
| GET | /api/borrow/overdue | Get all overdue records |

### Fine Service APIs (JWT Required)
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | /api/fine/user/{userId} | Get user fines |
| GET | /api/fine/user/{userId}/total | Get total pending amount |
| PUT | /api/fine/pay/{id} | Pay a fine |
| GET | /api/fine/calculate?days= | Preview fine amount |

---

## 10. SOA/Microservices Concepts Applied

| Concept | Implementation in Archivalia |
|---------|------------------------------|
| **Service Decomposition** | 3 business + 2 infrastructure services |
| **Service Registry** | Netflix Eureka for service discovery |
| **API Gateway** | Spring Cloud Gateway for routing + auth |
| **JWT Authentication** | Stateless token-based security |
| **Inter-service Communication** | OpenFeign declarative REST clients |
| **Database per Service** | Each service has its own H2 database |
| **Load Balancing** | Eureka + Spring Cloud LoadBalancer |
| **Health Monitoring** | Spring Boot Actuator on all services |
| **Loose Coupling** | Services communicate via REST, not shared code |

---

*Document prepared for SOA Programming and Microservices (24SDC503R) - P5038*
*KL University | September 2026*
