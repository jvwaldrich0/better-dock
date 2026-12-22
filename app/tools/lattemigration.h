/*
    SPDX-FileCopyrightText: 2026 João V. Waldrich <contact@waldrich.lu>
    SPDX-License-Identifier: GPL-3.0-or-later
*/

#ifndef LATTEMIGRATION_H
#define LATTEMIGRATION_H

// Qt
#include <QByteArray>
#include <QString>

namespace Latte {
//! Better Dock keeps the file formats of Latte Dock but not its plugin ids nor its
//! file names, so everything that was written by Latte Dock goes through here first.
namespace Migration {

//! contents with the plugin ids that Latte Dock shipped replaced by ours. Ids of third
//! party plugins such as org.kde.latte.separator are left alone.
QByteArray adoptIds(const QByteArray &contents);

//! runs adoptIds() over a file in place, false when it could not be read or written
bool adoptFile(const QString &path);

//! copies the Latte Dock configuration found in sourceDir (lattedockrc and latte/) to
//! destinationDir under our names. The originals are never changed. It does nothing and
//! returns false when there is nothing to copy or when destinationDir already has a
//! Better Dock configuration.
bool adoptConfiguration(const QString &sourceDir, const QString &destinationDir);

}
}

#endif
