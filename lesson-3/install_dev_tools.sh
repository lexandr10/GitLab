---
# === Docker Compose (плагін) ===
if docker compose version >/dev/null 2>&1; then
info "Docker Compose доступний: $(docker compose version)"
else
warn "Docker Compose (plugin) не знайдено. Спробуйте перевстановити Docker Desktop або пакет docker-compose-plugin."
fi


# === Python & pip ===
if has python3; then
pyv=$(python3 -c 'import sys; print("%d.%d"%sys.version_info[:2])')
info "Python знайдено: $pyv"
if ! version_ge "$pyv" "$need_py"; then
warn "Python <$need_py. Рекомендовано оновити (pyenv або apt)."
fi
else
if has apt-get; then
info "Встановлюю python3 і pip..."
sudo apt-get update -y
sudo apt-get install -y python3 python3-pip
else
warn "Python3 не знайдено. Встановіть його (наприклад, через pyenv або пакетний менеджер вашої ОС)."
fi
fi


if has pip3; then
info "pip знайдено: $(pip3 --version)"
else
if has apt-get; then
info "Встановлюю pip3..."
sudo apt-get install -y python3-pip
else
warn "pip3 не встановлено. Встановіть вручну."
fi
fi


# === Python-бібліотеки ===
PYREQ=(torch torchvision pillow django)
for pkg in "${PYREQ[@]}"; do
if python3 -c "import $pkg" >/dev/null 2>&1; then
info "$pkg вже встановлено"
else
info "Встановлюю $pkg..."
pip3 install --upgrade --no-cache-dir "$pkg"
fi
done


info "Готово. Перезапустіть shell або перелогіньтесь, щоб група docker застосувалась."