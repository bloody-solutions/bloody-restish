# Bloody Restish

## C1 · System context

```mermaid
flowchart TD
  D["Developer"] -->|runs commands| C["Bloody Restish"]
  C -->|requests tokens| O["OAuth provider"]
  C -->|sends HTTP requests| A["Target API"]
  A -->|returns data or events| C
```

## C2 · Containers

```mermaid
flowchart TD
  C["Blood CLI"] -->|reads profiles| S[("Restish config")]
  C -->|stores definitions| O[("Local OpenAPI store")]
  C -->|invokes selected hooks| P["Plugin processes"]
  P -->|returns results| C
  C -->|HTTP requests| A["API endpoint"]
```
