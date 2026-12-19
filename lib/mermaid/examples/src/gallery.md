# Mermaid in 64 columns

Each example pairs Mermaid source with the plain text produced by [the sample program](main.rt). The gallery test renders each diagram again and compares every line.

[Routes and handoffs](#routes-and-handoffs) · [Systems and models](#systems-and-models) · [Charts and maps](#charts-and-maps) · [Planning and outlines](#planning-and-outlines) · [Records and grammars](#records-and-grammars)

Run one diagram from standard input.

```sh
bazelisk build //lib/mermaid/examples:mmd
echo 'graph LR; Write --> Print' | bazel-bin/lib/mermaid/examples/mmd --width 64 --color
```

## Routes and handoffs

### Flowchart

```mmd
flowchart LR
  Draft --> Review{Ready?}
  Review -- Yes --> Publish
  Review -- No --> Edit
  Edit --> Review
```

```text
                                   ┌─────────┐
                          ┌─ Yes ─▸│ Publish │
                          │        └─────────┘
┌───────┐     ╱────────╲  │
│ Draft │────▸◇ Ready? ◇──┤
└───────┘     ╲────────╱  │         ┌──────┐
                  ▲       └─── No ─▸│ Edit │
                  │                 └──────┘
                  │                    │
                  └────────────────────┘
```

### Agentflow

```mmd
agentflow LR
  flow editor[Editorial]
    brief[Brief]@{ shape: input }
    draft[Draft]@{ shape: task }
    styleguide[Style guide]@{ shape: refdoc }
    brief --> draft
    draft -.- styleguide
  end
```

```text
┌────────────────────────────────────────────┐
│ Editorial                                  │
├────────────────────────────────────────────┤
│ ╱───────╱     ╭───────╮    ┌─────────────╲ │
│ ╱ Brief ╱────▸│ Draft │┄┄┄┄│ Style guide │ │
│ ╱───────╱     ╰───────╯    ╰∿∿∿∿∿∿∿∿∿∿∿∿∿╯ │
└────────────────────────────────────────────┘
```

### Embedded diagram

```mmd
flowchart LR
  Submit --> check --> Print
  mermaid check["Access check"] {
    sequenceDiagram
      App->>Desk: Pass
      Desk-->>App: OK
  }
```

```text
               ┌───────────────────────┐
               │ Access check          │
               ├───────────────────────┤
               │ ┌─────┐     ┌───────┐ │
               │ │ App │     │ Desk  │ │
               │ └─────┘     └───────┘ │
┌────────┐     │    ┆    Pass    ┆     │     ┌───────┐
│ Submit │────▸│    ┆───────────▶┆     │────▸│ Print │
└────────┘     │    ┆     OK     ┆     │     └───────┘
               │    ┆◀┄┄┄┄┄┄┄┄┄┄┄┆     │
               │    ┆            ┆     │
               │ ┌─────┐     ┌───────┐ │
               │ │ App │     │ Desk  │ │
               │ └─────┘     └───────┘ │
               └───────────────────────┘
```

### Swimlanes

```mmd
swimlane TD
  subgraph Desk
    ask[Request proof]
  end
  subgraph Press
    check[Verify colors]
  end
  ask -->|proof| check
```

```text
┌───────────────────┬───────────────────┐
│       Desk        │       Press       │
├───────────────────┼───────────────────┤
│ ┌───────────────┐ ┆                   │
│ │ Request proof │ ┆                   │
│ └───────────────┘ ┆                   │
│         │         ┆                   │
│         └─────────┼─────────┐         │
│                   ┆         │ proof   │
│                   ┆         ▼         │
│                   ┆ ┌───────────────┐ │
│                   ┆ │ Verify colors │ │
│                   ┆ └───────────────┘ │
└───────────────────┴───────────────────┘
```

### Sequence

```mmd
sequenceDiagram
  autonumber
  Reader->>+Library: Find title
  Library->>Shelf: Locate copy
  Shelf-->>Library: B-17
  Library-->>-Reader: Available
```

```text
┌─────────┐        ┌─────────┐          ┌───────┐
│ Reader  │        │ Library │          │ Shelf │
└─────────┘        └─────────┘          └───────┘
     ┆  [1] Find title  █                   ┆
     ┆─────────────────▶█                   ┆
     ┆                  █  [2] Locate copy  ┆
     ┆                  █──────────────────▶┆
     ┆                  █     [3] B-17      ┆
     ┆                  █◀┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┆
     ┆  [4] Available   █                   ┆
     ┆◀┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄█                   ┆
     ┆                  ┆                   ┆
┌─────────┐        ┌─────────┐          ┌───────┐
│ Reader  │        │ Library │          │ Shelf │
└─────────┘        └─────────┘          └───────┘
```

### ZenUML

```mmd
zenuml
  @Starter(Desk)
  Print.queue {
    return accepted
  }
```

```text
┌───────┐    ┌───────┐
│ Desk  │    │ Print │
└───────┘    └───────┘
    ┆   queue    █
    ┆───────────▶█
    ┆  accepted  █
    ┆◀┄┄┄┄┄┄┄┄┄┄┄█
    ┆            ┆
┌───────┐    ┌───────┐
│ Desk  │    │ Print │
└───────┘    └───────┘
```

### Event modeling

```mmd
eventmodeling
  tf 01 ui Search
  tf 02 cmd Reserve
  tf 03 evt Reserved
  tf 04 rmo ReadingList
```

```text
┌───────────────┬────────────────────┬────────────────┐
│ UI/Automation │ Command/Read Model │     Events     │
├───────────────┼────────────────────┼────────────────┤
│  ┌─────────┐  ┆                    ┆                │
│  │ 01 · UI │  ┆                    ┆                │
│  │ Search  │  ┆                    ┆                │
│  └─────────┘  ┆                    ┆                │
│       │       ┆                    ┆                │
│       └───────┼──────────┐         ┆                │
│               ┆          ▼         ┆                │
│               ┆  ┌──────────────┐  ┆                │
│               ┆  │ 02 · Command │  ┆                │
│               ┆  │   Reserve    │  ┆                │
│               ┆  └──────────────┘  ┆                │
│               ┆          │         ┆                │
│               ┆          └─────────┼────────┐       │
│               ┆                    ┆        ▼       │
│               ┆                    ┆ ┌────────────┐ │
│               ┆                    ┆ │ 03 · Event │ │
│               ┆                    ┆ │  Reserved  │ │
│               ┆                    ┆ └────────────┘ │
│               ┆                    ┆        │       │
│               ┆          ┌─────────┼────────┘       │
│               ┆          ▼         ┆                │
│               ┆   ┌─────────────┐  ┆                │
│               ┆   │  04 · Read  │  ┆                │
│               ┆   │    model    │  ┆                │
│               ┆   │ ReadingList │  ┆                │
│               ┆   └─────────────┘  ┆                │
└───────────────┴────────────────────┴────────────────┘
```

## Systems and models

### Classes

```mmd
classDiagram
  direction LR
  class Book {
    +String title
    +checkout()
  }
  class Copy {
    +int shelf
  }
  Book "1" *-- "*" Copy : owns
```

```text
┌───────────────┐
│     Book      │             ┌────────────┐
├───────────────┤             │    Copy    │
│ +String title │1◆── owns ──*├────────────┤
├───────────────┤             │ +int shelf │
│ +checkout()   │             └────────────┘
└───────────────┘
```

### States

```mmd
stateDiagram-v2
  direction LR
  [*] --> Draft
  Draft --> Proof
  Proof --> Ready : approve
  Ready --> [*]
```

```text
      ╭───────╮     ╭───────╮              ╭───────╮
●────▸│ Draft │────▸│ Proof │── approve ──▸│ Ready │────▸◉
      ╰───────╯     ╰───────╯              ╰───────╯
```

### Entities

```mmd
erDiagram
  direction LR
  BOOK {
    int id PK
    string title
  }
  COPY {
    int bookId FK
    string barcode
  }
  BOOK ||--o{ COPY : has
```

```text
┌──────────────────┐              ┌────────────────────┐
│       BOOK       │              │        COPY        │
├──────────────────┤              ├────────────────────┤
│ int    id     PK │1── has ──0..*│ int    bookId   FK │
│ string title     │              │ string barcode     │
└──────────────────┘              └────────────────────┘
```

### Requirements

```mmd
requirementDiagram
  requirement Readable {
    id: 7
    text: Clear type
    risk: low
    verifyMethod: inspection
  }
  element Proof {
    type: print
  }
  Proof - verifies -> Readable
```

```text
       ┌─────────────┐
       │  «element»  │
       │    Proof    │
       ├─────────────┤
       │ Type: print │
       └─────────────┘
              ┆
              ┆ «verifies»
              ▼
┌───────────────────────────┐
│       «requirement»       │
│         Readable          │
├───────────────────────────┤
│ ID: 7                     │
│ Text: Clear type          │
│ Risk: low                 │
│ Verify method: inspection │
└───────────────────────────┘
```

### Use cases

```mmd
usecase
  actor Editor
  Approve("Approve proof")
  Editor --> Approve
```

```text
  ○
 ╱│╲       ╭───────────────╮
 ╱ ╲  ────▸( Approve proof )
Editor     ╰───────────────╯
```

### C4

```mmd
C4Context
  Person(member, "Reader")
  System(desk, "Library")
  Rel(member, desk, "Borrows")
```

```text
╭──────────╮            ┌──────────┐
│  Reader  │            │ Library  │
│ [Person] │──Borrows──▶│ [System] │
╰──────────╯            └──────────┘
```

### Architecture

```mmd
architecture-beta
  group app(cloud)[Library]
  service web(server)[Catalog] in app
  service db(database)[Books] in app
  web:R --> L:db
```

```text
┌─────────────────────────────┐
│ Library                     │
├─────────────────────────────┤
│                  ╭───────╮  │
│ ┌─────────┐      ├───────┤  │
│ │ Catalog │─────▶│ Books │  │
│ └─────────┘      ╰───────╯  │
└─────────────────────────────┘
```

### Blocks

```mmd
block
  columns 2
  ingest["Read"] store[("Shelf")]
  ingest --> store
```

```text
              ╭───────╮
┌───────┐     ├───────┤
│ Read  │────▶│ Shelf │
└───────┘     ╰───────╯
```

### Packet

```mmd
packet
  0-3: "Type"
  4-7: "Flags"
  8-15: "Length"
  16-31: "Book ID"
```

```text
 0     3 4    7 8            15 16                           31
┌───────┬──────┬───────────────┬───────────────────────────────┐
│ Type  │Flags │    Length     │            Book ID            │
└───────┴──────┴───────────────┴───────────────────────────────┘
```

## Charts and maps

### Pie

```mmd
pie showData title Loans
  "Fiction" : 42
  "History" : 27
  "Poetry" : 11
```

```text
Loans
           ░░░████
      ░░░░░░░░█████████
    ░░░░░░░░░░███████████
  ▒▒▒░░░░░░░░░█████████████
 ▒▒▒▒▒▒░░░░░░░██████████████
 ▒▒▒▒▒▒▒▒▒░░░░██████████████
▒▒▒▒▒▒▒▒▒▒▒▒░░███████████████   ██  52.5%  Fiction [42]
▒▒▒▒▒▒▒▒▒▒▒▒▒▒███████████████   ▒▒  33.8%  History [27]
▒▒▒▒▒▒▒▒▒▒▒▒▒▒███████████████   ░░  13.8%  Poetry [11]
 ▒▒▒▒▒▒▒▒▒▒▒▒▒██████████████
 ▒▒▒▒▒▒▒▒▒▒▒▒▒██████████████
  ▒▒▒▒▒▒▒▒▒▒▒██████████████
    ▒▒▒▒▒▒▒▒▒████████████
      ▒▒▒▒▒▒▒██████████
           ▒██████
```

### XY

```mmd
xychart
  title "Books checked out"
  x-axis [Mon, Tue, Wed, Thu, Fri]
  y-axis "Loans" 0 --> 40
  bar [12, 20, 30, 21, 34]
  line [15, 18, 24, 25, 30]
```

```text
Books checked out
Loans
40 ┌─ ·  ·  ·  ·  ·  ·  ·  ·  ·  ·  ·  ·  ·  ·  ·  ·  ·  ·  ·  ·
   │
   │                                                   █████
30 ├─ ·  ·  ·  ·  ·  ·  ·  ·  ·█████·  ·  ·  ·  ·  ·  ·⣀⣀⠤●█·  ·
   │                           █████          ●⣀⣀⠤⠤⠒⠒⠉⠉█████
   │                          ⣀⣀⠤⠔●⠒⠒⠉⠉⠉⠉⠉⠉⠉⠉⠉⠉        █████
20 ├─ ·  ·  ·  ·  ·████⢀⣀⠤⠤⠒⠊⠉·█████·  ·  ·█████·  ·  ·█████·  ·
   │      ●⣀⣀⣀⠤⠤⠤⠔⠒⠒⠒⠉●⠁       █████       █████       █████
   │   ███⠈█       █████       █████       █████       █████
10 ├─ ·█████·  ·  ·█████·  ·  ·█████·  ·  ·█████·  ·  ·█████·  ·
   │   █████       █████       █████       █████       █████
   │   █████       █████       █████       █████       █████
 0 └────────────────────────────────────────────────────────────
        Mon         Tue         Wed         Thu         Fri
```

### Quadrants

```mmd
quadrantChart
  x-axis Low effort --> High effort
  y-axis Low value --> High value
  quadrant-1 Plan
  quadrant-2 Start
  quadrant-3 Park
  quadrant-4 Skip
  Index: [0.20, 0.78]
  Portal: [0.69, 0.66]
```

```text
           ┌─────────────────────────┬─────────────────────────┐
           │          Start          │          Plan           │
           │                         │                         │
           │                         │                         │
           │                         │                         │
High value │          ● Index        │                         │
           │                         │         ● Portal        │
           │                         │                         │
           │                         │                         │
           ├─────────────────────────┼─────────────────────────┤
           │          Park           │          Skip           │
           │                         │                         │
           │                         │                         │
           │                         │                         │
Low value  │                         │                         │
           │                         │                         │
           │                         │                         │
           │                         │                         │
           └─────────────────────────┴─────────────────────────┘
                   Low effort                High effort
```

### Radar

```mmd
radar
  axis p["Print"], e["Digital"], a["Audio"]
  curve north["North"]{7, 5, 3}
  curve south["South"]{4, 8, 6}
  max 10
```

```text
                          Print
                      ⡀⡀⠄⠄⠄⠄⠄⠄⠄⠄⠄⡀⡀
                  ⠠⠄⠂⠁⠁     ⠈     ⠈⠁⠂⠄⠄
               ⠠⠄⠁     ⡀⠠⠄⠄⠄⠄⠄⠄⠄⠄⡀     ⠁⠂⠄
             ⠠⠂    ⢀⠄⠂⠁    ⣠●⡄    ⠁⠁⠂⡀    ⠁⠄
           ⢀⠄⠁   ⠐⠂⠁   ⢀⡀⠄⣰⠁⠄⠈⢆⠄⡀⡀   ⠈⠁⠂   ⠈⠁⡀
          ⠠⠂   ⠠⠁   ⢀⠄⠂⠁ ⢠⠃ ⠈  ⢣ ⠁⠁⠄⡀   ⠁⠄   ⠁⠄
         ⢀⠂   ⠄⠁  ⢀⠄⠁   ⢀⠏⣀⠤◆⢤⡀⠄⢣   ⠈⠂⡀  ⠈⠂   ⠁⡀
         ⠂   ⠈   ⠠⠂   ⠠⠂⡠⠊⠁ ⠈ ⠈⠒⢄⢣⠄   ⠁⠄   ⠁   ⠁
        ⠐⠁  ⠠⠁  ⢀⠁   ⠄⡠⠊⠃⢀⠠⠄⠄⠄⠄⡀ ⠑⢄⠂   ⠁⡀  ⠈⠄  ⠈⠂
        ⠈   ⠈   ⠈   ⢀⠜ ⡸⠠⠁  ⠈  ⠁⠄ ⠈⠱⢄   ⠁   ⠁   ⠁
        ⠈   ⠈   ⠈  ⣠⠃  ⡇⠈  ⡀⠄⡀  ⠁  ⠘⡄⠑⡄ ⠁   ⠁   ⠁
        ⠈   ⠈   ⠈ ⡠⠃⠈  ⡇⠈⠄⠁   ⠁⠠⠁⡀  ⢱ ⠈⢆⠁   ⠁   ⠁
        ⠈⡀  ⠈⠄  ⠈⢠⠃ ⡀⠁⡀●⠢⣄⡀⠂⠂⠂⠂⠁ ⠈⢀⠄⠈⡆ ⠈⠱⡀ ⠠⠁  ⢀⠁
         ⠁   ⠁  ⢀⠘◆⣀⡀ ⠁⠄⡀ ⠈⠉⠑⠒⠒⠢⠤⠤⠤⠒⠚●⠠⠁⡀⠘⡄⠂   ⠄
         ⠈⠂  ⡀⠁⡀⠁ ⠈⠂⠉⠉⠑⠒⠒⠢⠤⠤⠤⢄⣀⣀⣀⣀⣀⣀⣀⣀⣀⣀⣀⠤◆⡀  ⠐⠁
     Audio⠈⠄⠁  ⠈⠄   ⠈⠂⠄⡀         ⡀⠠⠂⠁   ⠠⠁  ⠁⠠⠁Digital
           ⠈⠁⡀   ⠁⠄⡀   ⠈⠁⠁⠂⠂⠂⠂⠂⠂⠁⠁   ⢀⠠⠂   ⢀⠄⠁
             ⠁⠄    ⠈⠂⠄⡀           ⡀⠠⠄⠁    ⠠⠂
               ⠁⠂⠄     ⠁⠁⠂⠂⠂⠂⠂⠂⠂⠂⠁     ⠠⠄⠁
                  ⠁⠂⠄⡀⡀           ⢀⡀⠄⠂⠂
                      ⠁⠁⠂⠂⠂⠂⠂⠂⠂⠂⠂⠁⠁
0 → 10
          Print  Digital  Audio
● North       7        5      3
◆ South       4        8      6
```

### Sankey

```mmd
sankey
  Orders,Print,40
  Orders,Digital,20
  Print,Pickup,28
  Print,Delivery,12
```

```text
       ┃██████████████████████████████████████┃
       ┃██████████████████████████████████████▶ 40 Print
Orders ┃██████████████████████████████████████┃
       ┃██████████████████████████████████████┃
       ┃▒▒▒▒▒▒▒▒▒▒▒▒▒▄▄▄▄▄▄▄▄▄▄▄▄
       ┃▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▶ 20 Digital
                     ▀▀▀▀▀▀▀▀▀▀▀▀▒▒▒▒▒▒▒▒▒▒▒▒▒┃

      ┃██████████████████████████████████████┃
Print ┃██████████████████████████████████████▶ 28 Pickup
      ┃██████████████████████████████████████┃
      ┃▒▒▒▒▒▒▒▒▒▒▒▒▒▄▄▄▄▄▄▄▄▄▄▄▄
                    ▀▀▀▀▀▀▀▀▀▀▀▀▒▒▒▒▒▒▒▒▒▒▒▒▒▶ 12 Delivery
```

### Treemap

```mmd
treemap
  "Library"
    "Print": 50
    "Digital": 30
    "Audio": 20
```

```text
┌──────────────────────────────────────────────────────────────┐
│                         Library  100                         │
├───────────────────────────────┬──────────────────┬───────────┤
│                               │                  │           │
│                               │                  │           │
│                               │                  │           │
│             Print             │     Digital      │   Audio   │
│              50               │        30        │    20     │
│                               │                  │           │
│                               │                  │           │
│                               │                  │           │
└───────────────────────────────┴──────────────────┴───────────┘
```

### Venn

```mmd
venn
  set Print
  set Digital
  union Print,Digital["Both"]
```

```text
             ⢀⣀⡠⠤⠤⠤⠤⠤⠤⠤⠤⠤⠤⠤⣀⣀      ⣀⣀⠤⠤⠤⠤⠤⠤⠤⠤⠤⠤⠤⢄⣀⡀
        ⢀⡠⠴⠒⠉⠁               ⠉⣀⠤⠒⠊⠉               ⠈⠉⠒⠦⢄⡀
     ⢀⠤⠊⠁                  ⡠⠔⠉    ⠉⠢⢄                  ⠈⠑⠤⡀
   ⢀⠎⠁                   ⡔⠉          ⠉⢢⡀                  ⠈⠱⣀
  ⡜⠁                   ⢠⠋              ⠘⡄                    ⢣
 ⡎                    ⡰⠁      Both      ⠈⢆                    ⢱
⢸        Print        ⡇                  ⢸       Digital       ⡇
⢸                    ⢸                    ⡇                    ⡷
⢸                     ⡇                  ⢸                     ⡇
 ⢇                    ⠱⡀                ⢀⠎                    ⡸
  ⢣                    ⠘⡄              ⢠⠃                    ⡜
   ⠉⢆⡀                  ⠈⠣⣀          ⣀⠜⠁                  ⢀⡰⠉
     ⠈⠒⢄⡀                  ⠑⠢⣀    ⣀⠔⠊                  ⢀⡠⠒⠁
        ⠈⠑⠲⠤⣀⡀               ⣀⠉⠒⠤⢄⣀               ⢀⣀⠤⠖⠊⠁
             ⠈⠉⠑⠒⠒⠒⠒⠒⠔⠒⠒⠒⠒⠒⠉⠉      ⠉⠉⠒⠒⠒⠒⠒⠢⠒⠒⠒⠒⠒⠊⠉⠁
```

### Cynefin

```mmd
cynefin
  complex
    "Pilot"
  complicated
    "Catalog"
  clear
    "Return"
  chaotic
    "Outage"
  confusion
    "Review"
```

```text
┌──────────────────────────────┬──────────────────────────────┐
│ Complex                      │ Complicated                  │
│ Probe → sense → respond      │ Sense → analyze → respond    │
│ Emergent practice            │ Good practice                │
│ • Pilot                      │ • Catalog                    │
│                              │                              │
│                        ┌─────┴─────┐                        │
├────────────────────────┤ Confusion ├────────────────────────┤
│                        │ • Review  │                        │
│                        └─────┬─────┘                        │
│ Chaotic                      ┃ Clear                        │
│ Act → sense → respond        ┃ Sense → categorize → respond │
│ Novel practice               ┃ Best practice                │
│ • Outage                     ┃ • Return                     │
│                              ┃                              │
└──────────────────────────────┻──────────────────────────────┘
```

### Wardley

```mmd
wardley
  anchor Reader [0.95, 0.3]
  component Search [0.62, 0.45]
  component Index [0.25, 0.8]
  Reader -> Search
  Search -> Index
```

```text
   ↑ Visibility
   │               ┊              ┊             ┊
1  │               ┊              ┊             ┊
   │               ┊  ◆ Reader    ┊             ┊
   │               ┊  │           ┊             ┊
   │               ┊  └───────▼   ┊             ┊
   │               ┊          ● Search          ┊
   │               ┊          │   ┊             ┊
.5 │               ┊          └──────────────────┐
   │               ┊              ┊             ┊▼
   │               ┊              ┊              ● Index
   │               ┊              ┊             ┊
   │               ┊              ┊             ┊
0  │               ┊              ┊             ┊
   │               ┊              ┊             ┊
   └───────────────┴──────────────┴─────────────┴─────────────▶
        Genesis        Custom        Product      Commodity
                                                   Evolution →
```

## Planning and outlines

### Gantt

```mmd
gantt
  title Print run
  dateFormat YYYY-MM-DD
  section Press
  Proof :done, p, 2026-03-02, 2d
  Print :active, after p, 3d
  Ship :2026-03-05, 2d
```

```text
Print run

◆ Press
✓ Proof  ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓┆                               ┆
▶ Print  ┆                     ████████████████████████████████┆
Ship     ┆                     ┆         ██████████████████████┆
         ┬─────────────────────┬───────────────────────────────┬
         2026-03-02       2026-03-04                  2026-03-07
```

### Timeline

```mmd
timeline
  2024 : Draft
  2025 : Preview : Pilot
  2026 : Release
```

```text
  2024      2025      2026
────●─────────●─────────●────▶
  Draft    Preview   Release
            Pilot
```

### Git history

```mmd
gitGraph
  commit id: "Draft"
  branch proof
  commit id: "Edit"
  checkout main
  merge proof id: "Publish"
```

```text
main   ┄┄┄┄●───┬──────┬────◆┄┄┄┄
         Draft │      │ Publish
               │      │
proof  ┄┄┄┄┄┄┄┄└──●───┘┄┄┄┄┄┄┄┄┄
                 Edit
```

### User journey

```mmd
journey
  title Library visit
  section Reading room
    Browse: 5: Sam
    Request a copy: 3: Sam, Mia
    Read: 5: Sam
```

```text
Library visit

◆ Reading room
Browse          ■■■■■ 5/5  Sam
Request a copy  ■■■·· 3/5  Sam, Mia
Read            ■■■■■ 5/5  Sam
```

### Kanban

```mmd
kanban
  todo[Queue]
    a[Cover art]
  doing[In progress]
    b[Proof]
  done[Complete]
    c[Outline]
```

```text
┌─────────────┐ ┌─────────────┐ ┌─────────────┐
│    Queue    │ │ In progress │ │  Complete   │
├─────────────┤ ├─────────────┤ ├─────────────┤
│ Cover art   │ │ Proof       │ │ Outline     │
└─────────────┘ └─────────────┘ └─────────────┘
```

### Mind map

```mmd
mindmap
  root((Books))
    Fiction
      Mysteries
      Classics
    Reference
      Atlases
```

```text
                                                 ┌──Mysteries
Atlases─────Reference─────((Books))─────Fiction──┤
                                                 └──Classics
```

### File tree

```mmd
treeView
  library/
    books/
      index.json
      catalog.yaml
    shelves/
      guide.md
```

```text
library/
├── books/
│   ├── index.json
│   └── catalog.yaml
└── shelves/
    └── guide.md
```

### Ishikawa

```mmd
ishikawa
  Late books
    Pickup
      Long queue
    Returns
      Short hours
```

```text
Pickup
└─Long queue
       ╲
        ╲           ┌────────────┐
─────────●─────────▶│ Late books │
        ╱           └────────────┘
       ╱
Returns
└─Short hours
```

## Records and grammars

### JSON

```mmd
json
  {
    "title": "Summer",
    "edition": 2,
    "stock": {"copies": 8, "reserved": 3}
  }
```

```text
┌───────────────────┐     ┌─────────────┐
│         $         │     │    stock    │
├───────────────────┤     ├─────────────┤
│ title    "Summer" │────▸│ copies    8 │
│ edition  2        │     │ reserved  3 │
│ stock    {2}      │     └─────────────┘
└───────────────────┘
```

### YAML

```mmd
yaml
  name: library
  hours:
    open: "09:00"
    close: "18:00"
  openDays: [Mon, Tue, Wed]
```

```text
                          ┌────────────────┐
                          │     hours      │
                          ├────────────────┤
                       ┌─▸│ open   "09:00" │
┌───────────────────┐  │  │ close  "18:00" │
│         $         │  │  └────────────────┘
├───────────────────┤  │
│ name      library │──┤
│ hours     {2}     │  │     ┌──────────┐
│ openDays  [3]     │  │     │ openDays │
└───────────────────┘  │     ├──────────┤
                       └────▸│ [0]  Mon │
                             │ [1]  Tue │
                             │ [2]  Wed │
                             └──────────┘
```

### Railroad constructors

```mmd
railroad
  tag = sequence(terminal("#"), nonterminal("name"));
```

```text
tag
╟──( # )──▸[name]──╢
```

### Extended Backus–Naur form

```mmd
railroad-ebnf
  word = letter { letter | digit } ;
```

```text
word
              ┌─────────▸────────┐
              │                  │
╟──[letter]──▸┼──┬──[letter]──┬──┼──╢
              │  │            │  │
              │  └──[digit]───┘  │
              │                  │
              └────────◂─────────┘
```

### Augmented Backus–Naur form

```mmd
railroad-abnf
  page = 1*4DIGIT ;
```

```text
page
╟──┬──[DIGIT]──┬──╢
   │           │
   └───◂ 1*4───┘
```

### Parsing expression grammar

```mmd
railroad-peg
  name <- !Keyword Letter Letter* ;
```

```text
name
                           ┌──────▸─────┐
                           │            │
╟──⟨!Keyword⟩──▸[Letter]──▸┼──[Letter]──┼──╢
                           │            │
                           └─────◂──────┘
```

### Renderer information

```mmd
info showInfo
```

```text
rattle_mermaid · Mermaid 13 syntax
```
