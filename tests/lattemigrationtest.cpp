/*
    SPDX-FileCopyrightText: 2026 João V. Waldrich <contact@waldrich.lu>
    SPDX-License-Identifier: GPL-2.0-or-later
*/

#include <QtTest>

#include "tools/lattemigration.h"

using namespace Latte;

class LatteMigrationTest : public QObject
{
    Q_OBJECT

private:
    static void write(const QString &path, const QByteArray &contents)
    {
        QVERIFY(QDir().mkpath(QFileInfo(path).path()));
        QFile file(path);
        QVERIFY(file.open(QIODevice::WriteOnly));
        file.write(contents);
    }

    static QByteArray read(const QString &path)
    {
        QFile file(path);
        return file.open(QIODevice::ReadOnly) ? file.readAll() : QByteArray();
    }

private Q_SLOTS:
    void adoptIds_data()
    {
        QTest::addColumn<QByteArray>("before");
        QTest::addColumn<QByteArray>("after");

        QTest::newRow("containment") << QByteArray("plugin=org.kde.latte.containment\n") << QByteArray("plugin=lu.waldrich.betterdock.containment\n");
        QTest::newRow("tasks") << QByteArray("plugin=org.kde.latte.plasmoid") << QByteArray("plugin=lu.waldrich.betterdock.plasmoid");
        QTest::newRow("menu") << QByteArray("RightButton;NoModifier=org.kde.latte.contextmenu") << QByteArray("RightButton;NoModifier=lu.waldrich.betterdock.contextmenu");
        QTest::newRow("indicators") << QByteArray("[org.kde.latte.default][org.kde.latte.plasma][org.kde.latte.plasmatabstyle]")
                                    << QByteArray("[lu.waldrich.betterdock.default][lu.waldrich.betterdock.plasma][lu.waldrich.betterdock.plasmatabstyle]");
        QTest::newRow("third party applet") << QByteArray("plugin=org.kde.latte.separator") << QByteArray("plugin=org.kde.latte.separator");
        QTest::newRow("longer id") << QByteArray("type=org.kde.latte.plasma-extra org.kde.latte.default.mine") << QByteArray("type=org.kde.latte.plasma-extra org.kde.latte.default.mine");
        QTest::newRow("plasma ids and utf8") << QByteArray("plugin=org.kde.plasma.digitalclock\nname=Pain\xc3\xa9l") << QByteArray("plugin=org.kde.plasma.digitalclock\nname=Pain\xc3\xa9l");
    }

    void adoptIds()
    {
        QFETCH(QByteArray, before);
        QFETCH(QByteArray, after);
        QCOMPARE(Migration::adoptIds(before), after);
        QCOMPARE(Migration::adoptIds(after), after);
    }

    void adoptConfiguration_copiesAndKeepsTheOriginal()
    {
        QTemporaryDir dir;
        const QString path = dir.path();
        const QByteArray layout("[Containments][1]\nplugin=org.kde.latte.containment\n");
        write(path + QStringLiteral("/lattedockrc"), "[UniversalSettings]\nversion=2\n");
        write(path + QStringLiteral("/latte/My Layout.layout.latte"), layout);
        write(path + QStringLiteral("/latte/.multiple-layouts_hidden.layout.latte"), "[LayoutSettings]\nversion=2\n");
        write(path + QStringLiteral("/latte/templates/Mine.view.latte"), layout);
        QFile::setPermissions(path + QStringLiteral("/latte/templates/Mine.view.latte"), QFileDevice::ReadOwner);

        QVERIFY(Migration::adoptConfiguration(path, path));

        const QByteArray adopted("[Containments][1]\nplugin=lu.waldrich.betterdock.containment\n");
        QCOMPARE(read(path + QStringLiteral("/betterdockrc")), QByteArray("[UniversalSettings]\nversion=2\n"));
        QCOMPARE(read(path + QStringLiteral("/betterdock/My Layout.layout.latte")), adopted);
        QCOMPARE(read(path + QStringLiteral("/betterdock/templates/Mine.view.latte")), adopted);
        QVERIFY(QFile::exists(path + QStringLiteral("/betterdock/.multiple-layouts_hidden.layout.latte")));
        QCOMPARE(read(path + QStringLiteral("/latte/My Layout.layout.latte")), layout);
        QVERIFY(QFile::exists(path + QStringLiteral("/lattedockrc")));
    }

    void adoptConfiguration_neverOverwrites()
    {
        QTemporaryDir dir;
        const QString path = dir.path();
        QVERIFY(!Migration::adoptConfiguration(path, path));

        write(path + QStringLiteral("/lattedockrc"), "[UniversalSettings]\nversion=2\n");
        write(path + QStringLiteral("/latte/A.layout.latte"), "a");
        write(path + QStringLiteral("/betterdockrc"), "mine");

        QVERIFY(!Migration::adoptConfiguration(path, path));
        QCOMPARE(read(path + QStringLiteral("/betterdockrc")), QByteArray("mine"));
        QVERIFY(!QFile::exists(path + QStringLiteral("/betterdock")));
    }
};

QTEST_GUILESS_MAIN(LatteMigrationTest)

#include "lattemigrationtest.moc"
