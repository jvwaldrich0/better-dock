#! /usr/bin/env bash

$XGETTEXT `find default -name \*.js -o -name \*.qml -o -name \*.cpp` -o $podir/betterdock_indicator_lu.waldrich.betterdock.default.pot
$XGETTEXT `find lu.waldrich.betterdock.plasma -name \*.js -o -name \*.qml -o -name \*.cpp` -o $podir/betterdock_indicator_lu.waldrich.betterdock.plasma.pot
