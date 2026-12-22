#!/bin/sh
set -e
cd "$(dirname "$0")/.."
: "${JAVA_HOME:?Set JAVA_HOME to a JDK 11 or newer}"
: "${R8_JAR:?Set R8_JAR to the path of r8.jar from Google Maven (com.android.tools:r8)}"
out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT
"$JAVA_HOME/bin/javac" --release 8 -d "$out/classes" src/stevenblock/Fetch.java
"$JAVA_HOME/bin/java" -cp "$out/classes" stevenblock.Fetch selftest
"$JAVA_HOME/bin/java" -cp "$R8_JAR" com.android.tools.r8.D8 --release --min-api 21 --lib "$JAVA_HOME" --output "$out" "$out"/classes/stevenblock/*.class
mkdir -p bin
cp "$out/classes.dex" bin/fetch.dex
echo "bin/fetch.dex is ready"
