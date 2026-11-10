# Craft catalog

Vocabulary follows the classic refactoring literature (Fowler, GoF) as taught on refactoring.guru. Wording and Laravel mappings are our own. Deep dive on any item: `https://refactoring.guru/refactoring/smells`, `https://refactoring.guru/design-patterns/catalog`.

Contents: Smells · Patterns (creational, structural, behavioral) · Laravel quick map

## Smells

| Family | Smell | Laravel tell | First refactoring |
|---|---|---|---|
| Bloaters | Long Method | controller action > 25 lines | Extract Method → Action class |
| | Large Class | model with 40 methods, "God service" | Extract Class (Action, Query object, Concern only if reused) |
| | Primitive Obsession | `string $status` everywhere, money as float | Replace with Enum / Value Object / cast |
| | Long Parameter List | 6 args to an Action | Introduce Parameter Object (DTO) / pass the model |
| | Data Clumps | `$street, $city, $zip` travel together | Extract Class (value object + custom cast) |
| OO abusers | Switch Statements | `match($type)` repeated in 3+ places | Replace Conditional with Polymorphism (enum methods first) |
| | Temporary Field | property set only in one code path | Extract Class / pass as argument |
| | Refused Bequest | child overrides parent to throw | Replace Inheritance with Delegation |
| | Alternative Classes, Different Interfaces | two notifiers with different method names | Rename / Extract Interface |
| Change preventers | Divergent Change | one class edited for unrelated reasons | Extract Class per actor |
| | Shotgun Surgery | one change touches 8 files | Move Method / Inline Class to co-locate |
| | Parallel Inheritance | every new X needs a new XPresenter | Move Method, collapse hierarchy |
| Dispensables | Duplicate Code | same query in 3 controllers | Extract Method / local scope |
| | Lazy Class / Speculative Generality | interface with one impl, unused hook | Inline Class, delete |
| | Data Class | DTO with no behavior used once | Inline it, or move behavior in |
| | Dead Code | unreferenced route, job, listener | Delete |
| | Comments explaining what | block comment over unclear code | Extract Method with an intent name |
| Couplers | Feature Envy | method mostly reads another object | Move Method |
| | Inappropriate Intimacy | reaching into `$order->customer->account->plan` | Hide Delegate / Law of Demeter accessor |
| | Message Chains | long `->a()->b()->c()` across models | Hide Delegate |
| | Middle Man | service only forwards to a model | Remove Middle Man |

## Patterns

Read "Laravel form" first. "Don't when" is the over-engineering guard.

### Creational

| Pattern | Intent | Laravel form | Use when | Don't when |
|---|---|---|---|---|
| Factory Method | subclass decides which product | `Manager::createXDriver()` | drivers chosen by config | one product |
| Abstract Factory | families of related products | contextual bindings (`when()->needs()->give()`) | multi-tenant / multi-provider families | one family |
| Builder | step-by-step construction | query builder, `Http::withX()`, fluent mail | many optional parts, readable chains | 3 fields: use named args |
| Prototype | clone a configured object | `$model->replicate()` | copying configured aggregates | plain `new` is clear |
| Singleton | one shared instance | `$this->app->singleton()` / `scoped()` | stateful shared service | never a static `getInstance()` |

### Structural

| Pattern | Intent | Laravel form | Use when | Don't when |
|---|---|---|---|---|
| Adapter | make an interface fit | wrap SDK behind a contract bound in a provider | third-party API you may swap or must fake | SDK used in one place, faked via `Http::fake()` |
| Bridge | split abstraction / implementation | driver-based managers (Storage, Cache) | two axes vary independently | one axis |
| Composite | treat tree and leaf alike | nested menus, rule sets, permission trees | real recursive structures | flat lists |
| Decorator | add behavior by wrapping | `$this->app->extend()`, caching repository | cross-cutting (cache, log, retry) on one contract | single call site: inline it |
| Facade (GoF) | simple entry to a subsystem | an Action orchestrating several services | callers repeat the same 4-call sequence | (≠ Laravel Facades, which are static proxies to the container) |
| Flyweight | share intrinsic state | rarely needed in PHP request lifecycle | huge in-memory sets (imports) | almost always |
| Proxy | stand-in controlling access | lazy collections, deferred providers, `Model::preventLazyLoading()` | expensive or guarded resources | — |

### Behavioral

| Pattern | Intent | Laravel form | Use when | Don't when |
|---|---|---|---|---|
| Chain of Responsibility | pass along handlers | `Pipeline`, middleware | ordered, skippable steps | fixed 2-step sequence |
| Command | request as object | Jobs, Actions, console commands | queue, retry, audit, undo | synchronous one-off call |
| Iterator | traverse without exposing | `LazyCollection`, `cursor()`, `chunkById()` | large datasets | small arrays |
| Mediator | central coordination | event bus, an orchestrating Action | many-to-many component chatter | 2 collaborators |
| Memento | snapshot / restore state | model versioning, `getOriginal()`, audit tables | undo / history requirements | — |
| Observer | notify subscribers | Events + Listeners, Model Observers, broadcasting | decoupled side effects (mail, sync, cache bust) | the side effect must be transactional with the write: call it inline |
| State | behavior depends on state | backed enum with methods, state-machine package | ≥3 states with distinct transitions/rules | 2 states: a boolean + guard |
| Strategy | interchangeable algorithms | contract + binding, enum → class map, closures | ≥2 real algorithms selected at runtime | one algorithm "for later" |
| Template Method | skeleton with overridable steps | base Job/Command/Notification, abstract test case | shared flow, varying steps across ≥3 classes | prefer composition if <3 |
| Visitor | ops over a fixed structure | AST/rule tree processing | many ops over stable node types | node types change often |
| Interpreter | grammar evaluation | query/filter DSL parsers | user-defined filter languages | config arrays suffice |

## Laravel quick map

| You feel the urge to… | Reach for first |
|---|---|
| add an interface | a concrete class injected by the container; extract the interface when the 2nd implementation or a test seam appears |
| write a Repository | Eloquent scopes, a Query object (`final class OverdueInvoices { __invoke(): Builder }`) |
| write a Service | an invokable Action with one public method |
| add a config flag to switch behavior | a binding in a provider, or an enum with methods |
| add a big `switch` on type | enum methods; then Strategy map when logic grows |
| fire side effects after save | an Event if ≥2 listeners or queued; inline call otherwise |
| validate | Form Request; value objects / casts for invariants |
