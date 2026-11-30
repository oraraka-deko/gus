# Implement a Fully Functional Widget Context Menu
**File:** `@context_menu.dart`

I have started implementing a context menu that appears when right-clicking any widget node in the widget tree. However, the current implementation is still mostly a placeholder. So far, my main concern has been getting the context menu to appear.

Now I want to implement the actual functionality.

## 1. Correctly identify the selected widget
The first priority is to ensure that right-clicking a widget correctly identifies and retrieves its unique widget ID and its position in the widget tree.

Every context menu action must operate on the actual selected widget, not just display a menu.

We need to support the following actions:

- Move widget up.
- Move widget down.
- Wrap widget with another widget.
- Delete widget.
- Copy widget.
- Cut widget.
- Paste widget.

## 2. Wrap / Refactor widget
Add an option that allows us to select a widget type and wrap the currently selected widget with it.

For example, if we have:

```
Column
└── Text
```
And choose to wrap the Text widget with a Container, the result should become:

```
Column
└── Container
    └── Text
```
The original widget and its configuration must remain intact inside the newly created wrapper.

## 3. Copy and Cut
Both operations must preserve the complete widget configuration, not just the widget type.

**Copy:**

- Copy the selected widget and its complete configuration.
- Keep the original widget in its current position.
- Store the copied widget so it can be pasted elsewhere.
**Cut:**

- Copy the selected widget and its complete configuration.
- Remove the original widget from its current position.
- Keep the widget and its configuration available for pasting.
The important distinction is that Copy keeps the original widget, whereas Cut removes it.

Neither operation should behave like creating a completely fresh widget. We must preserve and reuse the original widget configuration when pasting.

## 4. Paste behavior and insertion rules
Pasting must depend on the structure of the target widget.

The user should right-click the target widget (the intended parent) and select Paste.

There are two possible situations:

**Case A: Target widget has no children**

Simply insert the copied or cut widget as its first child.

Example:

Before:

```
ElevatedButton
└── (empty)
```
After:

```
ElevatedButton
└── PastedWidget
```
**Case B: Target widget already has one or more children**

If the target already has children, append the pasted widget at the end of its children list. Do not insert it at the beginning or replace existing children.

Example:

Before:

```
Column
└── Text
```
After:

```
Column
├── Text
└── PastedWidget
```
In both cases, the pasted widget must retain its complete original configuration and descendants.

## 5. Move widget Up / Down — Important tree manipulation rules
This part requires special attention because moving widgets is not always a simple index change.

The behavior must depend on the selected widget's position within its parent's children list.

### A. Moving a middle widget
When the selected widget is neither the first nor the last child:

- Move Up: Swap its position with the immediately preceding sibling.
- Move Down: Swap its position with the immediately following sibling.
This should be a straightforward children-list index swap.

Example:

Before:

```
Column
├── Text
├── Button  ← Selected
└── Icon
```
Move Up:

```
Column
├── Button  ← Selected
├── Text
└── Icon
```
Move Down:

```
Column
├── Text
├── Icon
└── Button  ← Selected
```

### B. Moving the first or last widget (structural movement)
**IMPORTANT: These boundary cases are different from ordinary sibling reordering. Follow the visual examples below to understand the intended behavior.**

When the selected widget is the first or last child, moving it beyond its current position must allow it to move across the parent-child hierarchy.

**Case 1: Move Down — Selected widget is the last child**

When moving the last child downward:

1. Remove the selected widget from its current parent's children.
2. Keep the remaining children inside their original parent.
3. Insert the selected widget immediately after its former parent in the grandparent's children list.
4. The selected widget becomes a sibling of its former parent, not a child of it.
Example:

Before:

```
Row
├── Column
│   ├── Text
│   └── Button  ← Selected
├── Column
│   └── Text
```
Move Down:

```
Row
├── Column
│   └── Text
├── Button  ← Selected
├── Column
│   └── Text
```
Notice that Button has moved outside its original Column and now occupies the next position in Row. The original Column and its remaining children stay intact.

**Case 2: Move Up — Selected widget is the first child**

When moving the first child upward:

1. The selected widget replaces its current parent in the tree.
2. The former parent becomes a child of the selected widget.
3. All remaining children stay inside their original parent.
4. Preserve the complete hierarchy and configuration of both widgets.
Example:

Before:

```
Column
├── Button  ← Selected
├── Text
└── Icon
```
Move Up:

```
Button  ← Selected
└── Column
    ├── Text
    └── Icon
```
Notice that Button becomes the new parent of the original Column. The original Column retains its remaining children.

This same behavior must work when the original parent is nested inside another widget. In that situation, the selected widget replaces its former parent at that parent's position in the grandparent's children list.

**Important implementation rules:**

- Do not treat these boundary operations as ordinary index swaps.
- Preserve all existing descendants and configurations.
- Update parent-child relationships and widget references correctly.
- When the former parent is the root widget, correctly update the root reference.
- Handle invalid movements safely, especially when no suitable parent or grandparent exists.
The goal is to support both ordinary sibling reordering and structural movement between hierarchy levels.

## 6. Important implementation requirements

- Preserve all existing widget configurations during every operation.
- Never accidentally lose or duplicate children during tree restructuring.
- Maintain correct parent-child relationships.
- Correctly update widget IDs, references, and tree state after each operation.
- Prevent invalid tree structures, including accidental circular references.
- Handle root widgets and widgets without parents safely.
- Update the UI immediately after successful operations.
- Disable or safely handle actions that are not valid for the selected widget.
- Ensure Undo/Redo compatibility if the project already supports it.

## 7. Development approach
Before implementing anything, inspect the existing widget tree architecture, widget models, ID management, and state-update mechanisms.

Do not assume how the tree is structured. Reuse the existing architecture and follow its conventions.

Implement the functionality in a way that is consistent with the existing project rather than introducing a separate widget management system.

Prioritize correctness of tree manipulation and configuration preservation over UI appearance.

The context menu already has a basic placeholder implementation, so focus on making its actions genuinely functional.