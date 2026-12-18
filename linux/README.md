# wsm-tahoe-kit en Linux (`steelbrain/reims-vgpu`)

`HemantKArya/WSM` es solo para Windows (usa `WHPX`, *named pipes* y binarios `.exe`). En **Linux** no lo necesitas: puedes usar directamente **[steelbrain/reims-vgpu](https://github.com/steelbrain/reims-vgpu)** con **KVM/QEMU**, que además suele ofrecer **mejor fluidez y menos latencia** que WHPX en Windows.

> **Nota:** el parche de `Installer Progress` (`fix-black-screen.ps1`) es específico de `wsm-gui` en Windows; no hace falta en Linux con `reims-vgpu`.

---

## 1. Requisitos previos en Linux

- CPU **x86-64** con virtualización (`KVM`)
- GPU compatible con **Vulkan** (NVIDIA/AMD/Intel)
- Permisos de `/dev/kvm` y `/dev/udmabuf`:
  ```bash
  sudo usermod -aG kvm "$USER"
  ```
  *(cierra sesión y vuelve a entrar para que aplique)*
- Si usas **NVIDIA** con mucha RAM en la VM, conviene subir `vm.max_map_count`:
  ```bash
  sudo sysctl -w vm.max_map_count=2097152
  echo "vm.max_map_count=2097152" | sudo tee /etc/sysctl.d/90-reims-vgpu.conf
  ```

---

## 2. Arrancar `reims-vgpu` en Linux

Tienes dos formas:
1. **Con tu distro actual:** sigue la guía oficial de [steelbrain/reims-vgpu](https://github.com/steelbrain/reims-vgpu) o descarga la release **nightly** para Linux (`reims-vgpu-*-linux-x86_64.tar.gz`) desde su página de *Releases* y comprueba el entorno con:
   ```bash
   reims-ctl doctor
   ```
2. **Con Reims OS:** en las mismas *Releases* nightly publican una ISO basada en CachyOS/Arch (`reimsos-*-x86_64.iso`) ya preparada para ejecutar VMs de `reims-vgpu`.

---

## 3. Reutilizar los scripts de este kit dentro de macOS (vía SSH)

Una vez tengas macOS Tahoe arrancado y con **SSH (Inicio de sesión remoto)** activado, puedes lanzar los mismos ajustes que en Windows:

### Optimizaciones de fluidez
```bash
chmod +x linux/*.sh
./linux/optimize-macos.sh dev@127.0.0.1 2222
```

### Entorno dev (Oh My Zsh + `agnoster` + `MesloLGS NF` + VS Code smooth caret)
```bash
./linux/setup-dev-env.sh dev@127.0.0.1 2222
```

### Cambiar contraseña + `/etc/kcpassword` (autologin)
```bash
./linux/set-dev-password.sh dev@127.0.0.1 2222
```

*(Sustituye `dev@127.0.0.1` y `2222` por el usuario y puerto SSH de tu VM; si tienes clave privada añade `SSH_OPTS="-i ~/.ssh/tu_clave"` delante del comando.)*
