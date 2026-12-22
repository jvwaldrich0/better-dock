/*
    SPDX-FileCopyrightText: 2026 João V. Waldrich <contact@waldrich.lu>
    SPDX-License-Identifier: GPL-3.0-or-later
*/

#include "lattemigration.h"

// Qt
#include <QDebug>
#include <QDir>
#include <QDirIterator>
#include <QFile>
#include <QFileInfo>
#include <QRegularExpression>
#include <QSaveFile>

namespace Latte {
namespace Migration {

QByteArray adoptIds(const QByteArray &contents)
{
    static const QRegularExpression ownIds(
                QStringLiteral("org\\.kde\\.latte\\.(containment|plasmoid|contextmenu|shell|default|plasmatabstyle|plasma)(?![\\w.-])"));

    //! Latin1 maps every byte to one character and back, so the rest of the file is kept as it is
    QString text = QString::fromLatin1(contents);
    text.replace(ownIds, QStringLiteral("lu.waldrich.betterdock.\\1"));
    return text.toLatin1();
}

bool adoptFile(const QString &path)
{
    QFile file(path);

    if (!file.open(QIODevice::ReadOnly)) {
        return false;
    }

    const QByteArray contents = file.readAll();
    file.close();

    const QByteArray adopted = adoptIds(contents);

    if (adopted == contents) {
        return true;
    }

    QSaveFile destination(path);

    if (!destination.open(QIODevice::WriteOnly)) {
        return false;
    }

    destination.write(adopted);
    return destination.commit();
}

static bool copyAdopted(const QString &source, const QString &destination)
{
    if (!QFile::copy(source, destination)) {
        return false;
    }

    QFile::setPermissions(destination, QFile::permissions(destination) | QFileDevice::WriteOwner);
    return adoptFile(destination);
}

bool adoptConfiguration(const QString &sourceDir, const QString &destinationDir)
{
    const QString sourceRc = sourceDir + QStringLiteral("/lattedockrc");
    const QString sourceLayouts = sourceDir + QStringLiteral("/latte");
    const QString destinationRc = destinationDir + QStringLiteral("/betterdockrc");
    const QString destinationLayouts = destinationDir + QStringLiteral("/betterdock");

    if (!QFile::exists(sourceRc) || !QFileInfo(sourceLayouts).isDir()
            || QFile::exists(destinationRc) || QFile::exists(destinationLayouts)) {
        return false;
    }

    //! the layouts are gathered aside and renamed at the end, so an interrupted copy is not
    //! taken for a configuration the next time
    const QString partialLayouts = destinationLayouts + QStringLiteral(".partial");
    QDir(partialLayouts).removeRecursively();

    bool copied = QDir().mkpath(partialLayouts);
    const QDir layouts(sourceLayouts);
    QDirIterator it(sourceLayouts, QDir::Files | QDir::Hidden | QDir::NoDotAndDotDot, QDirIterator::Subdirectories);

    while (copied && it.hasNext()) {
        const QString source = it.next();
        const QString destination = partialLayouts + QLatin1Char('/') + layouts.relativeFilePath(source);
        copied = QDir().mkpath(QFileInfo(destination).path()) && copyAdopted(source, destination);
    }

    copied = copied && copyAdopted(sourceRc, destinationRc);
    copied = copied && QDir().rename(partialLayouts, destinationLayouts);

    if (!copied) {
        qWarning() << "the Latte Dock configuration could not be copied from" << sourceDir;
        QDir(partialLayouts).removeRecursively();
        QFile::remove(destinationRc);
    }

    return copied;
}

}
}
