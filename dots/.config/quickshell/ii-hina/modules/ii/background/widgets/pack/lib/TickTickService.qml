pragma Singleton

import Quickshell
import qs.services

/** The to-do list, where theirs asks TickTick. */
Singleton {
    readonly property var tasks: Todo.list.filter(task => !task.done).map(task => ({ title: task.content, content: task.content }))
}
