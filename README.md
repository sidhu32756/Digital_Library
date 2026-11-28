# Archivalia — Academic Digital Library

Archivalia is a digital library application for managing a book catalog and the circulation process around it. Members can find books, borrow and return copies, and review fines. Administrators can maintain the catalog. The system uses a web frontend and Spring Boot services behind an API Gateway.

> **Repository note:** This repository contains sanitized project documentation and a Postman collection. It does not contain the application source code.

## Problem statement

Libraries need a dependable way to keep catalog availability, loans, due dates, returns, and fines in sync. When these activities are handled separately or manually, staff and members can have difficulty knowing whether a copy is available, which loans are active or overdue, and whether a fine is outstanding. Updating the same information in multiple places can also lead to inconsistent records.

Archivalia addresses this by providing a shared catalog and an API-backed circulation workflow. Book inventory, borrowing records, and fines are managed by separate services, so each service owns its data and responsibility. The API Gateway provides a single entry point for frontend requests and validates JWTs for protected operations.

## What the application does

- **Catalog:** Browse and search books, filter by category, view copy availability, and add books as an administrator.
- **Borrowing:** Borrow an available copy, see loan and due-date details, and return a loan. The standard loan period is 14 days.
- **Fines:** Create a fine for an overdue return at ₹5 per overdue day, view outstanding fees, and record payment status.
- **Authentication:** Log in and use a JWT for protected API requests. The authenticated identity is used for member-specific operations.
- **Service discovery:** Eureka lets services discover one another without hard-coding service instances.
- **API documentation:** Use the included Postman collection to explore the API. Swagger UI is available when the application is running.

## Architecture

The frontend sends API requests through the Gateway. The Gateway validates JWTs for protected requests and routes them to the appropriate service. Eureka provides service discovery. Each domain service owns its database; the Borrow Service calls the Book Service to check and update inventory, and calls the Fine Service when a return is overdue.

```mermaid
flowchart LR
    member[Member] --> frontend[Web frontend]
    admin[Administrator] --> frontend
    frontend --> gateway[API Gateway]
    gateway --> login[Authentication endpoint]
    login -. returns JWT .-> frontend
    frontend -. JWT on protected requests .-> gateway

    gateway <--> eureka[Eureka discovery]
    gateway --> books[Book Service]
    gateway --> borrows[Borrow Service]
    gateway --> fines[Fine Service]

    books --> bookdb[(Book H2 database)]
    borrows --> borrowdb[(Borrow H2 database)]
    fines --> finedb[(Fine H2 database)]

    borrows -- check availability / update copies --> books
    borrows -- overdue return: create fine --> fines

    books -. service registration .-> eureka
    borrows -. service registration .-> eureka
    fines -. service registration .-> eureka
```

### End-to-end borrowing and return flow

```mermaid
sequenceDiagram
    actor Member
    participant UI as Web frontend
    participant GW as API Gateway
    participant Eureka
    participant Borrow as Borrow Service
    participant Book as Book Service
    participant Fine as Fine Service
    participant BDB as Borrow database
    participant BookDB as Book database
    participant FineDB as Fine database

    Member->>UI: Sign in
    UI->>GW: POST /api/auth/login
    GW-->>UI: JWT

    Member->>UI: Borrow an available book
    UI->>GW: Borrow request + JWT
    GW->>GW: Validate JWT
    GW->>Eureka: Resolve BORROW-SERVICE
    Eureka-->>GW: Borrow Service instance
    GW->>Borrow: Forward authenticated request
    Borrow->>Eureka: Resolve BOOK-SERVICE
    Eureka-->>Borrow: Book Service instance
    Borrow->>Book: Check availability
    Book->>BookDB: Read available copies
    BookDB-->>Book: Availability
    Book-->>Borrow: Available
    Borrow->>BDB: Save borrowing record and due date
    Borrow->>Book: Decrease available copies
    Book->>BookDB: Update inventory
    Borrow-->>GW: Borrowing result
    GW-->>UI: Borrowing result
    UI-->>Member: Show loan details

    Member->>UI: Return the book
    UI->>GW: Return request + JWT
    GW->>GW: Validate JWT
    GW->>Borrow: Forward return request
    Borrow->>BDB: Mark loan returned
    Borrow->>Book: Restore available copy
    Book->>BookDB: Update inventory
    opt Return is overdue
        Borrow->>Fine: Create fine for the overdue loan
        Fine->>FineDB: Save fine
        Fine-->>Borrow: Fine result
    end
    Borrow-->>GW: Return result
    GW-->>UI: Return result and fine status if applicable
    UI-->>Member: Show updated loan and fees
```

## Services and local URLs

| Component | Responsibility | Local URL |
|---|---|---|
| Web frontend | Catalog, borrowing, and fees user interface | `http://localhost:5500` |
| Eureka Server | Service registry and discovery | `http://localhost:8761` |
| API Gateway | Client entry point, JWT validation, and routing | `http://localhost:8080` |
| Book Service | Catalog and copy availability | `http://localhost:8081` |
| Borrow Service | Loans, due dates, and returns | `http://localhost:8082` |
| Fine Service | Fine records and payment status | `http://localhost:8083` |

These are local development addresses and work only while the corresponding application components are running.

## Technology overview

- Java and Spring Boot for the backend services
- Spring Cloud Gateway for API routing and JWT filtering
- Eureka for service discovery
- OpenFeign for service-to-service HTTP calls
- H2 for service-owned local databases
- HTML, CSS, and JavaScript for the web frontend
- Swagger UI and Postman for API exploration

## Repository contents

- [`Archivalia_Postman_Collection.json`](./Archivalia_Postman_Collection.json) — API request collection with blank credential placeholders.
- [`ARCHIVALIA_REVIEW_SHOWCASE_GUIDE.txt`](./ARCHIVALIA_REVIEW_SHOWCASE_GUIDE.txt) — project demonstration guide.
- [`REVIEW_GUIDE.md`](./REVIEW_GUIDE.md) — review and walkthrough notes.
- [`linkedin_article.md`](./linkedin_article.md) — project architecture article.
- [`problem_analysis.md`](./problem_analysis.md) — problem analysis and requirements.

Set credentials locally; do not commit passwords, JWTs, or other secrets. The H2 consoles and local service URLs are intended for development demonstrations, not direct public exposure.

## Connect

[Sidheswar Gouda | LinkedIn](https://www.linkedin.com/in/sidheswar-gouda-06b238317/)
