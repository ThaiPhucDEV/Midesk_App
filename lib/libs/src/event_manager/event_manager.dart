// ignore_for_file: unnecessary_null_comparison

import '../logger.dart';
import 'events.dart';

export 'call_events.dart';
export 'events.dart';
export 'message_events.dart';
export 'options_events.dart';
export 'refer_events.dart';
export 'register_events.dart';
export 'transport_events.dart';

/// This class serves as a Typed event bus.
class EventManager {
  Map<Type, List<dynamic>> listeners = <Type, List<dynamic>>{};

  /// returns true if there are any listeners associated with the EventType for this instance of EventManager
  bool hasListeners(EventType event) {
    List<dynamic>? targets = listeners[event.runtimeType];
    if (targets != null) {
      return targets.isNotEmpty;
    }
    return false;
  }

  /// call "on" to subscribe to events of a particular type
  void on<T extends EventType>(T eventType, void Function(T event) listener) {
    assert(listener != null, 'Null listener');
    assert(eventType != null, 'Null eventType');
    _addListener(eventType.runtimeType, listener);
  }

  /// It isn't possible to have type constraints here on the listener,
  /// BUT very importantly this method is private and
  /// all the methods that call it enforce the types!!!!
  void _addListener(Type runtimeType, dynamic listener) {
    assert(listener != null, 'Null listener');
    assert(runtimeType != null, 'Null runtimeType');
    try {
      List<dynamic>? targets = listeners[runtimeType];
      if (targets == null) {
        targets = <dynamic>[];
        listeners[runtimeType] = targets;
      }
      targets.remove(listener);
      targets.add(listener);
    } catch (e, s) {
      logger.error(e.toString(), null, s);
    }
  }

  /// add all event handlers from an other instance of EventManager to this one.
  void addAllEventHandlers(EventManager other) {
    other.listeners.forEach((Type runtimeType, List<dynamic> otherListeners) {
      for (dynamic otherListener in otherListeners) {
        _addListener(runtimeType, otherListener);
      }
    });
  }

  void remove<T extends EventType>(
      T eventType, void Function(T event)? listener) {
    List<dynamic>? targets = listeners[eventType.runtimeType];
    if (targets == null) {
      return;
    }
    //    logger.warn("removing $eventType on $listener");
    if (!targets.remove(listener)) {
      logger.warn('Failed to remove any listeners for EventType $eventType');
    }
  }

  /// send the supplied event to all of the listeners that are subscribed to that EventType
  void emit<T extends EventType>(T event) {
    event.sanityCheck();
    List<dynamic>? targets = listeners[event.runtimeType];

    if (targets != null) {
      // avoid concurrent modification
      List<dynamic> copy = List<dynamic>.from(targets);

      for (dynamic target in copy) {
        try {
          //   logger.warn("invoking $event on $target");
          target(event);
        } catch (e, s) {
          logger.error(e.toString(), null, s);
        }
      }
    }
  }
}
