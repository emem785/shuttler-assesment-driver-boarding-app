import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'navigation_event.dart';
import 'state_navigation_binder.dart';

class NavigationListener<B extends StateStreamable<S>, S>
    extends StatefulWidget {
  const NavigationListener({
    required this.binder,
    required this.child,
    this.bloc,
    this.listenWhen,
    super.key,
  });

  final NavigationBinder<S> binder;

  final B? bloc;

  final BlocListenerCondition<S>? listenWhen;

  final Widget child;

  @override
  State<NavigationListener<B, S>> createState() =>
      _NavigationListenerState<B, S>();
}

class _NavigationListenerState<B extends StateStreamable<S>, S>
    extends State<NavigationListener<B, S>> {
  NavigationEvent? _pendingEvent;

  @override
  Widget build(BuildContext context) {
    return BlocListener<B, S>(
      bloc: widget.bloc,
      listenWhen: (previous, current) {
        if (widget.listenWhen != null &&
            !widget.listenWhen!(previous, current)) {
          _pendingEvent = null;
          return false;
        }
        final event = widget.binder.resolve(current, previous: previous);
        _pendingEvent = event;
        return event != null;
      },
      listener: (context, state) {
        final event = _pendingEvent;
        _pendingEvent = null;
        event?.execute(context);
      },
      child: widget.child,
    );
  }
}
