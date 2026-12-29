.pragma library

const official = [
    { name: "chromium", version: "159.0.8154.112-1", repository: "extra",
        summary: qsTr("Navegador de código aberto.") },
    { name: "fastfetch", version: "2.10.2", repository: "extra", license: "MIT",
        summary: qsTr("Exibe informações do sistema no terminal."), requires: "glibc, gcc-libs, yyjson",
        optional: "chafa, imagemagick, libpulse", architecture: "x86_64" },
    { name: "firefox", version: "132.0", repository: "extra", license: "MPL-2.0",
        summary: qsTr("Navegador para a web."), requires: "gtk3, libpulse", architecture: "x86_64" },
    { name: "neovim", version: "0.13.0-1", repository: "extra", license: "Apache-2.0", installed: "0.13.0-1",
        summary: qsTr("Editor de texto para o terminal."), requires: "libuv, tree-sitter", architecture: "x86_64" },
    { name: "ripgrep", version: "14.1.1", repository: "extra", license: "MIT",
        summary: qsTr("Busca texto em arquivos."), requires: "glibc, gcc-libs", architecture: "x86_64" },
    { name: "zed", version: "1.33.0-1", repository: "extra", summary: qsTr("Editor de código colaborativo.") },
    { name: "code", version: "1.138.0-2", repository: "extra", summary: qsTr("Compilação do Code - OSS para Arch Linux.") },
    { name: "helix", version: "25.07.1-2", repository: "extra", summary: qsTr("Editor modal para o terminal.") }
]

const aur = [
    { name: "fastfetch-git", version: "2.10.2.r14.g74c89cc0-2", repository: "aur", license: "MIT",
        summary: qsTr("Versão de desenvolvimento do Fastfetch para exibir informações do sistema."),
        architecture: "x86_64", provides: "fastfetch", requires: "glibc, gcc-libs, yyjson",
        optional: "chafa, dbus, dconf, glib2, imagemagick, libdrm, libnm, libpulse, mesa, vulkan-icd-loader",
        build: "cmake, git, ninja, opencl-headers, vulkan-headers, wayland",
        sourceUrl: "https://github.com/fastfetch-cli/fastfetch",
        packageUrl: "https://aur.archlinux.org/packages/fastfetch-git",
        alternative: "fastfetch (extra)", conflicts: "fastfetch", base: "fastfetch-git",
        groups: qsTr("Nenhum"), check: qsTr("Nenhuma"), replaces: qsTr("Nenhum"),
        maintainer: qsTr("Mantenedor de exemplo"), keywords: "fastfetch",
        submitted: "18 fev. 2021", modified: "27 abr. 2024", votes: "15" },
    { name: "fastfetch-gif-git", version: "0.3.r4", repository: "aur", license: "MIT",
        summary: qsTr("Exemplo de extensão de imagem para Fastfetch."), requires: "fastfetch, chafa",
        build: "git", base: "fastfetch-gif-git" },
    { name: "fastfetch-configs-git", version: "1.2.r7", repository: "aur", license: "MIT",
        summary: qsTr("Conjunto de arquivos de configuração para Fastfetch."), requires: "fastfetch", build: "git" },
    { name: "fastfetch-configurator", version: "0.4", repository: "aur", license: "MIT",
        summary: qsTr("Exemplo de editor de configuração para Fastfetch."), requires: "fastfetch" },
    { name: "fastfetch-theme-manager", version: "0.2", repository: "aur", license: "MIT",
        summary: qsTr("Exemplo de gerenciador de perfis do Fastfetch."), requires: "fastfetch" },
    { name: "sololinux-fastfetch", version: "1.1", repository: "aur", license: "MIT",
        summary: qsTr("Exemplo de configuração personalizada do Fastfetch."), requires: "fastfetch" },
    { name: "brave-bin", version: "1.101.68-1", repository: "aur", base: "brave-bin",
        summary: qsTr("Navegador baseado no Chromium.") },
    { name: "google-chrome", version: "159.0.8154.112-1", repository: "aur", base: "google-chrome",
        summary: qsTr("Navegador do Google.") },
    { name: "helium-browser-bin", version: "0.23.4.1-1", repository: "aur", base: "helium-browser-bin", installed: "0.23.3.1-1",
        summary: qsTr("Navegador baseado no Chromium.") },
    { name: "visual-studio-code-bin", version: "1.151.1-1", repository: "aur", base: "visual-studio-code-bin",
        summary: qsTr("Distribuição do Visual Studio Code da Microsoft.") },
    { name: "vscodium-bin", version: "1.143.17232-1", repository: "aur", base: "vscodium-bin",
        summary: qsTr("Distribuição comunitária do Code - OSS.") }
]

const flatpak = [
    { name: "Flatseal", version: "2.3.0", repository: "Flathub", license: "GPL-3.0",
        summary: qsTr("Gerencia permissões de aplicativos Flatpak."), applicationId: "com.github.tchx84.Flatseal",
        branch: "stable", runtime: "org.gnome.Platform", architecture: "x86_64" },
    { name: "GIMP", version: "3.0", repository: "Flathub", license: "GPL-3.0",
        summary: qsTr("Editor de imagens."), applicationId: "org.gimp.GIMP",
        branch: "stable", runtime: "org.gnome.Platform", architecture: "x86_64" },
    { name: "OBS Studio", version: "31.0", repository: "Flathub", license: "GPL-2.0",
        summary: qsTr("Gravação de vídeo e transmissão ao vivo."), applicationId: "com.obsproject.Studio",
        branch: "stable", runtime: "org.kde.Platform", architecture: "x86_64" },
    { name: "VLC", version: "3.0.21", repository: "Flathub", license: "GPL-2.0",
        summary: qsTr("Reprodutor de áudio e vídeo."), applicationId: "org.videolan.VLC",
        branch: "stable", runtime: "org.kde.Platform", architecture: "x86_64" }
]

const removePackages = [
    Object.assign({}, official[3], { repository: qsTr("Repositório") }),
    Object.assign({}, aur[8], { repository: qsTr("AUR / local") })
]

const removeFlatpaks = [
    Object.assign({}, flatpak[0], { repository: qsTr("Usuário"), origin: "flathub", installed: flatpak[0].version }),
    Object.assign({}, flatpak[2], { repository: qsTr("Sistema"), origin: "flathub", installed: flatpak[2].version })
]
