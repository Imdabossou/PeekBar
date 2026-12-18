// SPDX-License-Identifier: GPL-3.0-or-later
#include "shell.h"
#include <QDropEvent>
#include <QGuiApplication>
#include <QIcon>
#include <QJSEngine>
#include <QMenu>
#include <QScreen>

Shell::Shell(QObject *parent)
    : QObject(parent)
{
    connect(qGuiApp, &QGuiApplication::screenAdded, this, &Shell::screensChanged);
    connect(qGuiApp, &QGuiApplication::screenRemoved, this, &Shell::screensChanged);
}

QList<QObject *> Shell::screens() const
{
    QList<QObject *> list;
    const auto screens = QGuiApplication::screens();
    for (QScreen *screen : screens) {
        // Without this the QML garbage collector may delete Qt's own screen objects.
        QJSEngine::setObjectOwnership(screen, QJSEngine::CppOwnership);
        if (!screen->name().isEmpty()) // Qt makes up a nameless one while no monitor is connected
            list.append(screen);
    }
    return list;
}

void Shell::showOn(QQuickWindow *window, QObject *screen)
{
    window->installEventFilter(this);
    window->setScreen(qobject_cast<QScreen *>(screen));
    window->show();
}

// Follows drags but always refuses them. A DropArea can't: it has to accept a drag to follow it, and the sender would
// then believe that something dropped on the bar was moved, and delete its own copy.
bool Shell::eventFilter(QObject *object, QEvent *event)
{
    const bool over = event->type() == QEvent::DragEnter || event->type() == QEvent::DragMove;
    if (!over && event->type() != QEvent::DragLeave && event->type() != QEvent::Drop)
        return QObject::eventFilter(object, event);
    Q_EMIT dragMoved(qobject_cast<QQuickWindow *>(object), over ? static_cast<QDropEvent *>(event)->position().x() : -1);
    event->ignore();
    return true;
}

void Shell::setInputArea(QQuickWindow *window, const QRectF &area)
{
    if (window)
        window->setMask(area.toAlignedRect());
}

void Shell::popup(QQuickItem *item, const QJSValue &entries, const QJSValue &closed)
{
    auto *menu = new QMenu;
    const int count = entries.property(QStringLiteral("length")).toInt();
    for (int i = 0; i < count; ++i) {
        const QJSValue entry = entries.property(i);
        if (!entry.hasProperty(QStringLiteral("text"))) {
            menu->addSeparator();
            continue;
        }
        // Window titles are shown as they are: a lone & would turn into an underline, a tab into a shortcut column.
        QString text = entry.property(QStringLiteral("text")).toString().simplified();
        text = menu->fontMetrics().elidedText(text, Qt::ElideRight, 480).replace(u'&', QLatin1String("&&"));
        auto *action = menu->addAction(text);
        const QVariant icon = entry.property(QStringLiteral("icon")).toVariant();
        action->setIcon(icon.typeId() == QMetaType::QString ? QIcon::fromTheme(icon.toString()) : icon.value<QIcon>());
        if (entry.hasProperty(QStringLiteral("checked"))) {
            action->setCheckable(true);
            action->setChecked(entry.property(QStringLiteral("checked")).toBool());
        }
        if (entry.hasProperty(QStringLiteral("enabled")))
            action->setEnabled(entry.property(QStringLiteral("enabled")).toBool());
        connect(action, &QAction::triggered, menu, [run = entry.property(QStringLiteral("run"))] { run.call(); });
    }
    connect(menu, &QMenu::aboutToHide, menu, [menu, closed] {
        closed.call();
        menu->deleteLater();
    });
    menu->winId();
    menu->windowHandle()->setTransientParent(item->window());
    // A Wayland window doesn't know where it is on the screen, so let the compositor place the menu on top of the item.
    const QRect anchor = item->mapRectToScene(item->boundingRect()).toAlignedRect();
    QWindow *handle = menu->windowHandle();
    handle->setProperty("_q_waylandPopupAnchorRect", anchor);
    handle->setProperty("_q_waylandPopupAnchor", QVariant::fromValue(Qt::Edges(Qt::TopEdge | Qt::LeftEdge)));
    handle->setProperty("_q_waylandPopupGravity", QVariant::fromValue(Qt::Edges(Qt::TopEdge | Qt::RightEdge)));
    menu->popup(item->window()->position() + anchor.topLeft());
}
