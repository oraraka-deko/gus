import '../models/widgets/widget_config.dart';

sealed class EditorDragData {
  const EditorDragData();
}

class NewWidgetDragData extends EditorDragData {
  const NewWidgetDragData(this.kind);

  final WidgetKind kind;
}

class ExistingWidgetDragData extends EditorDragData {
  const ExistingWidgetDragData(this.widgetId);

  final String widgetId;
}
