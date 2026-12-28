# My Courses Notebook

Verified against the exported PostgreSQL metadata. Only the referenced key of the Supabase Auth users table is shown.

```mermaid
erDiagram
    AUTH_USERS ||--o{ COURSES : owns
    COURSES ||--o{ NOTES : contains
    AUTH_USERS {
        uuid id PK
    }
    COURSES {
        uuid id PK
        text name
        uuid user_id FK
        text code
        timestamp created_at
        text instructor
        text description
        bigint color
    }
    NOTES {
        uuid id PK
        uuid course_id FK
        text title
        text content
        text category
        timestamptz created_at
        date event_date
        boolean is_bookmarked
        text attachment_path
    }
```

Each course belongs to one user. Each note belongs to one course.
Updating a user ID cascades to courses. Deleting a course cascades to its notes.
The optional attachment_path stores a file path in the application's note-images bucket.
It is not a foreign key to Storage.
Flutter handles image deletion separately from the database cascade.
