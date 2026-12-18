// SPDX-License-Identifier: GPL-3.0-or-later
#pragma once
#include <QJSValue>
#include <QObject>
#include <QQuickItem>
#include <QQuickWindow>
#include <QtQml/qqmlregistration.h>

// The few things QML can't do by itself.
class Shell : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(QList<QObject *> screens READ screens NOTIFY screensChanged)
public:
    explicit Shell(QObject *parent = nullptr);
    QList<QObject *> screens() const;

    // Moves the window to this monitor and shows it there.
    Q_INVOKABLE void showOn(QQuickWindow *window, QObject *screen);
    // Only this part of the window takes the mouse; clicks elsewhere go to whatever is behind it.
    Q_INVOKABLE void setInputArea(QQuickWindow *window, const QRectF &area);
    // Shows a menu above the item. Entries: {text, icon, checked, enabled, run}, or {} for a separator.
    Q_INVOKABLE void popup(QQuickItem *item, const QJSValue &entries, const QJSValue &closed);

Q_SIGNALS:
    void screensChanged();
    // Something is being dragged over the window. x is -1 once it has left.
    void dragMoved(QQuickWindow *window, qreal x);

protected:
    bool eventFilter(QObject *object, QEvent *event) override;
};
