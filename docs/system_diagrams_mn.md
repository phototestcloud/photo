# Photo Studio App-ийн диаграммууд

Энэ баримт нь төслийн одоогийн код дээр үндэслэн гаргасан ERD, Use Case, Activity, Sequence диаграммуудын тайлбар юм.

Суурь болгосон үндсэн файлууд:
- `lib/login_screen.dart`
- `lib/main_layout.dart`
- `lib/booking_page.dart`
- `lib/chat_page.dart`
- `lib/admin_chat_page.dart`
- `lib/admin.dart`
- `lib/profile.dart`
- `lib/photo_editor_page.dart`

Тайлбар:
- `GalleryPage` нь одоогоор demo/static зурагтай тул үндсэн өгөгдлийн ERD-д оруулаагүй.
- `ImageGalleryWidget` файлд `user_images` bucket ашиглах логик байгаа боловч одоогийн navigation-д залгагдаагүй.

## 1. ERD

```mermaid
erDiagram
    USERS {
        string uid PK
        string name
        string email
        string role
    }

    BOOKINGS {
        string bookingId PK
        string userId FK
        string dateTime
        string photoType
        number price
        timestamp createdAt
    }

    USER_PHOTOS {
        string photoId PK
        string userId FK
        string userName
        string imageUrl
        timestamp uploadedAt
        string uploadedBy
        string fileName
        boolean isEdited
    }

    CONVERSATIONS {
        string conversationId PK
        string participants
        string userName
        string lastMessage
        timestamp lastMessageTime
    }

    MESSAGES {
        string messageId PK
        string conversationId FK
        string senderId FK
        string type
        string text
        string imageUrl
        timestamp timestamp
    }

    USERS ||--o{ BOOKINGS : "places"
    USERS ||--o{ USER_PHOTOS : "owns"
    USERS ||--o{ MESSAGES : "sends"
    CONVERSATIONS ||--o{ MESSAGES : "contains"
```

### ERD тайлбар

- `USERS` нь Firebase Auth-аар үүссэн хэрэглэгчийн Firestore profile мэдээлэл юм.
- `BOOKINGS` нь хэрэглэгчийн цаг захиалгын бүртгэл. Нэг хэрэглэгч олон захиалга өгч чадна.
- `USER_PHOTOS` нь хэрэглэгчтэй холбоотой зургийн metadata. Энэ мэдээлэл хоёр эх үүсвэрээс орж ирж байна:
  - Админ хэрэглэгчид зураг upload хийх
  - Хэрэглэгч өөрөө photo editor-оос cloud руу хадгалах
- `CONVERSATIONS` нь чат өрөөний metadata. Кодын дагуу conversation id нь `adminId_userId` хэлбэрийн нийлмэл ID байна.
- `MESSAGES` нь тухайн conversation доторх мессежүүдийн дэд collection.

### ERD-ийн бизнес утга

- 1 хэрэглэгч -> олон захиалга
- 1 хэрэглэгч -> олон зураг
- 1 conversation -> олон message
- 1 хэрэглэгч -> олон message илгээж болно

### Нэмэлт тэмдэглэл

- `uploadedBy` талбар админы upload үед орж ирдэг.
- `isEdited` талбар photo editor-оос хадгалах үед орж ирдэг.
- `participants`, `lastMessage`, `lastMessageTime`, `userName` талбаруудыг ихэвчлэн админ чат талаас conversation document дээр хадгалж байна.

## 2. Use Case Diagram

```mermaid
flowchart LR
    Guest[Зочин]
    User[Хэрэглэгч]
    Admin[Админ]

    UC1((Бүртгүүлэх))
    UC2((Нэвтрэх))
    UC3((Портфолио харах))
    UC4((Цаг захиалах))
    UC5((Өөрийн профайл харах))
    UC6((Захиалгын түүх харах))
    UC7((Өөрийн зураг харах))
    UC8((Админтай чатлах))
    UC9((Зураг сонгох / засах / тайрах))
    UC10((Зургийг төхөөрөмжид хадгалах))
    UC11((Зургийг cloud руу хадгалах))

    UC12((Хэрэглэгчдийн жагсаалт харах))
    UC13((Захиалгуудыг харах))
    UC14((Хэрэглэгчтэй чатлах))
    UC15((Хэрэглэгчид зураг upload хийх))
    UC16((Хэрэглэгч эсвэл захиалга устгах))

    Guest --> UC1
    Guest --> UC2

    User --> UC3
    User --> UC4
    User --> UC5
    User --> UC6
    User --> UC7
    User --> UC8
    User --> UC9
    User --> UC10
    User --> UC11

    Admin --> UC12
    Admin --> UC13
    Admin --> UC14
    Admin --> UC15
    Admin --> UC16
```

### Use Case тайлбар

#### Зочин
- Бүртгүүлэх
- Нэвтрэх

#### Хэрэглэгч
- Портфолио/галерей харах
- Өдөр, цаг, зураг авалтын төрлөө сонгон захиалга өгөх
- Админтай чатлах
- Профайл хэсгээс өөрийн зураг болон захиалгын түүхээ харах
- Зураг сонгох, засах, тайрах, дараа нь төхөөрөмжид эсвэл cloud руу хадгалах

#### Админ
- Бүх хэрэглэгчийн жагсаалт харах
- Захиалгуудыг хэрэглэгчээр нь бүлэглэж харах
- Хэрэглэгчтэй чатлах
- Хэрэглэгчид зураг upload хийж өгөх
- Зарим өгөгдлийг устгах

### Role-based урсгал

- Нэвтрэх үед систем `users.role` талбарыг шалгана.
- `role = admin` бол admin dashboard руу орно.
- Бусад тохиолдолд хэрэглэгчийн `MainLayout` руу орно.

## 3. Activity Diagram

```mermaid
flowchart TD
    A([Эхлэх]) --> B[Home дэлгэц]
    B --> C[Login/Register дэлгэц]
    C --> D{Хэрэглэгч бүртгэлтэй юу?}

    D -- Үгүй --> E[Бүртгүүлэх]
    E --> F[Firestore users collection-д profile үүсгэх]
    F --> C

    D -- Тийм --> G[Firebase Auth нэвтрэлт]
    G --> H[Firestore-оос role унших]
    H --> I{Role ямар вэ?}

    I -- user --> J[MainLayout]
    J --> K{Ямар үйлдэл хийх вэ?}
    K --> K1[Цаг захиалах]
    K1 --> K2[Өдөр сонгох]
    K2 --> K3[Firestore-оос сул цаг шалгах]
    K3 --> K4[Цаг, төрөл, үнэ сонгох]
    K4 --> K5[bookings collection-д хадгалах]

    K --> L1[Чатлах]
    L1 --> L2[Текст эсвэл зураг илгээх]
    L2 --> L3[Firestore/Firebase Storage-д хадгалах]

    K --> M1[Профайл харах]
    M1 --> M2[user_photos болон bookings түүх унших]

    K --> N1[Зураг засах]
    N1 --> N2[Gallery эсвэл Camera-аас зураг авах]
    N2 --> N3[Crop/Edit хийх]
    N3 --> N4{Хаана хадгалах вэ?}
    N4 -- Device --> N5[Төхөөрөмжид хадгалах]
    N4 -- Cloud --> N6[Supabase user_uploads + Firestore user_photos]

    I -- admin --> O[AdminPage]
    O --> P{Админы үйлдэл}
    P --> P1[Хэрэглэгчдийн жагсаалт харах]
    P --> P2[Захиалгын жагсаалт харах]
    P --> P3[Хэрэглэгчтэй чатлах]
    P --> P4[Хэрэглэгчид зураг upload хийх]
    P4 --> P5[Supabase user_photos bucket]
    P5 --> P6[Firestore user_photos metadata хадгалах]
    P --> P7[Хэрэглэгч эсвэл захиалга устгах]
```

### Activity тайлбар

- Системийн хамгийн эхний decision point нь бүртгэлтэй эсэх.
- Дараагийн гол салаалалт нь хэрэглэгчийн `role`.
- User урсгалд booking, chat, profile, photo editor гэсэн 4 үндсэн процесс байна.
- Admin урсгалд хэрэглэгч удирдах, захиалга харах, чатлах, зураг upload хийх гэсэн үйлдлүүд байна.

## 4. Sequence Diagram

### 4.1 Цаг захиалах sequence

```mermaid
sequenceDiagram
    actor U as Хэрэглэгч
    participant App as Flutter App
    participant Auth as Firebase Auth
    participant DB as Firestore bookings

    U->>App: Өдөр сонгох
    App->>DB: Сонгосон өдөрт байгаа booking-уудыг query хийх
    DB-->>App: Захиалгатай цагууд
    App-->>U: Сул цагуудыг харуулах

    U->>App: Цаг, зураг авалтын төрөл сонгоод "Захиалах"
    App->>Auth: currentUser авах
    Auth-->>App: user.uid
    App->>DB: bookings.add(userId, dateTime, photoType, price, createdAt)
    DB-->>App: Амжилттай хадгаллаа
    App-->>U: Амжилтын мэдэгдэл харуулах
```

#### Тайлбар

- Эхлээд систем тухайн өдөрт бүртгэлтэй цагуудыг `bookings` collection-оос уншиж, сул цагийг тооцоолдог.
- Дараа нь хэрэглэгч цаг болон үйлчилгээний төрлөө баталгаажуулж Firestore-д шинэ booking үүсгэнэ.

### 4.2 Чат мессеж илгээх sequence

```mermaid
sequenceDiagram
    actor U as Хэрэглэгч эсвэл Админ
    participant App as Chat UI
    participant Storage as Firebase Storage
    participant DB as Firestore messages
    participant Conv as Firestore conversations

    U->>App: Мессеж бичих эсвэл зураг сонгох

    alt Текст мессеж
        App->>DB: conversations/{id}/messages.add(senderId, type=text, text, timestamp)
        DB-->>App: OK
    else Зураг мессеж
        App->>Storage: chat_images руу upload
        Storage-->>App: downloadURL
        App->>DB: messages.add(senderId, type=image, imageUrl, timestamp)
        DB-->>App: OK
    end

    opt Админ талаас metadata шинэчлэх
        App->>Conv: conversations/{id}.set(lastMessage, lastMessageTime, participants, userName)
        Conv-->>App: OK
    end

    App->>DB: messages stream subscribe хийх
    DB-->>App: Realtime шинэ мессежүүд
    App-->>U: Чат шинэчлэгдэж харагдана
```

#### Тайлбар

- Текст мессеж бол шууд Firestore руу ордог.
- Зураг мессеж бол эхлээд Firebase Storage руу upload хийгээд, дараа нь download URL-аа Firestore message болгож хадгалдаг.
- Админ чат талаас conversation document дээр сүүлийн мессежийн metadata хадгалж байна.

### 4.3 Админ хэрэглэгчид зураг upload хийх sequence

```mermaid
sequenceDiagram
    actor A as Админ
    participant App as AdminPage
    participant Picker as Image Picker
    participant SB as Supabase Storage
    participant DB as Firestore user_photos

    A->>App: Хэрэглэгч дээр "Add Photo" дарах
    App->>Picker: Зураг сонгох
    Picker-->>App: Зургийн bytes
    App->>SB: user_photos bucket руу uploadBinary(fileName, bytes)
    SB-->>App: Public URL
    App->>DB: user_photos.add(userId, userName, imageUrl, uploadedAt, uploadedBy, fileName)
    DB-->>App: OK
    App-->>A: Амжилтын мэдэгдэл
```

#### Тайлбар

- Энэ урсгалд бодит файл нь Supabase Storage дээр хадгалагдана.
- Firestore дээр зөвхөн тухайн зургийн metadata хадгалагдаж, дараа нь хэрэглэгч Profile хэсэгтээ харах боломжтой болдог.

## 5. Дүгнэлт

Энэ аппын үндсэн логик нь 2 гол role дээр төвлөрч байна:

- Хэрэглэгч: захиалга өгөх, чатлах, зургаа харах, зураг засах
- Админ: хэрэглэгч болон захиалгыг хянах, чатлах, зураг upload хийх

Өгөгдлийн хувьд Firestore нь үндсэн metadata болон бизнесийн өгөгдлийг хадгалж, Firebase Storage болон Supabase Storage нь зургийн файлуудыг хадгалж байна.
