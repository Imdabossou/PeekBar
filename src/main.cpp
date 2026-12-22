// SPDX-License-Identifier: GPL-3.0-or-later
#include <QApplication>
#include <QDBusConnection>
#include <QIcon>
#include <QQmlApplicationEngine>
#include <cstdio>

int main(int argc, char **argv)
{
    // Before anything that needs a desktop, so it also answers over SSH.
    if (argc > 1 && qstrcmp(argv[1], "--version") == 0) {
        puts("PeekBar " PEEKBAR_VERSION);
        return 0;
    }

    QApplication app(argc, argv);
    app.setOrganizationName(QStringLiteral("peekbar"));
    app.setApplicationName(QStringLiteral("peekbar"));
    app.setApplicationVersion(QStringLiteral(PEEKBAR_VERSION));
    app.setDesktopFileName(QStringLiteral("peekbar"));
    app.setQuitOnLastWindowClosed(false); // a closed menu or an unplugged monitor must not end the bar

    if (!app.platformName().startsWith(QLatin1String("wayland"))) {
        qCritical("PeekBar needs a Plasma Wayland session.");
        return 1;
    }
    if (!QDBusConnection::sessionBus().registerService(QStringLiteral("org.peekbar.PeekBar"))) {
        qInfo("PeekBar is already running.");
        return 0;
    }

    QQmlApplicationEngine engine;
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreationFailed, &app, [] { QCoreApplication::exit(1); }, Qt::QueuedConnection);
    engine.loadFromModule("PeekBar", "Main");
    return app.exec();
}
