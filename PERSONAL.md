# Личная конфигурация zsh

Репозиторий публичный: токены и пароли сюда не попадают.

- `zshrc`, `zshenv` - личные файлы. `~/.zshrc` и `~/.zshenv` - симлинки на них.
- `~/.zsh_secrets` (права 600) - локальные секреты, подключается из `zshrc`,
  в git не отправляется (есть в `.gitignore`). `~/.mds-claude-rc` генерируется
  под mds и тоже не отслеживается.
- Правки `zshrc`, `zshenv` и `lib/` коммитить и пушить, иначе они пропадут
  вместе с ноутбуком.

## Перенос на новый ноутбук

    git clone https://github.com/Kanst/oh-my-zsh.git ~/.oh-my-zsh
    ln -sf ~/.oh-my-zsh/zshrc ~/.zshrc
    ln -sf ~/.oh-my-zsh/zshenv ~/.zshenv
    install -m 600 /dev/null ~/.zsh_secrets   # и восстановить секреты вручную

Дальше поставить atuin, nvm, rust (cargo), Yandex Cloud CLI и ycp: в `zshrc` они
подключаются условно, без них оболочка просто пропустит эти строки.
