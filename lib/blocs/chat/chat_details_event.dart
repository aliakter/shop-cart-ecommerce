abstract class ChatDetailsEvent {}

class IncrementQuantity extends ChatDetailsEvent {
  final int index;
  IncrementQuantity(this.index);
}

class DecrementQuantity extends ChatDetailsEvent {
  final int index;
  DecrementQuantity(this.index);
}
