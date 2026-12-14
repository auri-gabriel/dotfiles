#!/bin/bash

IDEA_FLATPAK_PATH="$HOME/.var/app/com.jetbrains.IntelliJ-IDEA-Community"

echo "Limpando locks e sockets antigos do IntelliJ..."

# Mata processos travados manualmente, se necessário
echo "Verifique processos em execução:"
ps aux | grep idea

# Remove locks
find "$IDEA_FLATPAK_PATH" -name "*.lock" -delete

# Remove sockets travados
find "$IDEA_FLATPAK_PATH" -type s -delete

echo "Finalizado ✅"

