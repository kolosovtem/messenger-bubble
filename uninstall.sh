#!/bin/bash
# Полное удаление «Мессенджеры в кнопке» вместе с настройками и входом в аккаунты.
pkill -x MessengerBubble 2>/dev/null || true
rm -rf "/Applications/Мессенджеры.app" "$HOME/Applications/Мессенджеры.app"
defaults delete kg.produmano.messengerbubble 2>/dev/null || true
rm -rf "$HOME/Library/WebKit/kg.produmano.messengerbubble" \
       "$HOME/Library/Caches/kg.produmano.messengerbubble" \
       "$HOME/Library/HTTPStorages/kg.produmano.messengerbubble"
echo "Удалено."
