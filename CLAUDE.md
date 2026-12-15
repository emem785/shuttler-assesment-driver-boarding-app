# CLAUDE.md

## Style

- Never use comments in this project. This covers `//`, `///`, and `/* */` in all hand-written code, including tests. Make code self-explanatory through clear names and structure instead. Generated files (`*.g.dart`, `*.freezed.dart`, `*.gr.dart`) are exempt.
- Prefer block method bodies over arrow (`=>`) bodies. Applies to method, function, getter, and setter declarations — write `{ return expr; }` (or `{ expr; }` for `void`) instead of `=> expr`. Anonymous lambdas passed as callback arguments (e.g. `list.map((x) => x + 1)`) may stay as arrows.

## Navigation

- Handle navigation triggered by BLoC/Cubit state changes with the navigation module in `lib/core/navigation/` (import `core/navigation/navigation.dart`). Never call `context.router`/`Navigator` from a `BlocListener` or inline in a page for state-driven navigation.
- Define a feature's events in `lib/features/<feature>/presentation/navigation/<feature>_navigation_event.dart`: a `sealed` class extending `NavigationEvent`, one `final` subclass per destination implementing `execute(BuildContext context)`, and a static `bind()` returning a `StateNavigationBinder<State, Event>` that maps navigation-request states to events with `.on<StateType>((state) => Event(...))`. Use the optional `when` predicate to guard on the previous state. See `manifest_navigation_event.dart` as the reference.
- In the page, wrap the widget tree with `NavigationListener<Cubit, State>(binder: FeatureNavigationEvent.bind(), child: ...)` instead of `BlocListener`. Use its `listenWhen` for extra widget-level guards.
- Cubits emit a dedicated navigation-request state (e.g. `ManifestBoardingRequested`) rather than navigating themselves.
